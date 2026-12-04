<#
  一键发版：构建 → 整理 dist → 建 GitHub Release → 上传 APK → 只保留最近 2 个版本

  用法（在仓库根目录）：
    powershell -ExecutionPolicy Bypass -File scripts/release.ps1 -Version 0.3.0 -Notes "更新说明"

  前提：
    1. flutter 已在 PATH（或在脚本里改 $flutterPath）
    2. Windows 凭据管理器里已有 GitHub 令牌（git push 用过一次即可）
#>
param(
  [Parameter(Mandatory = $true)][string]$Version,
  [string]$Repo = 'liangjie798/xaiu-class',
  [string]$Notes = ''
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$appDir = Join-Path $root 'xaiu_class_app\app'
$dist = Join-Path $root 'xaiu_class_app\dist'
$flutterPath = 'flutter'

Write-Host ('==> 构建 v' + $Version)
Push-Location $appDir
try {
  & $flutterPath build apk --release --split-per-abi
  if ($LASTEXITCODE -ne 0) { throw 'flutter build 失败' }
} finally {
  Pop-Location
}

Write-Host '==> 整理 dist（只保留当前版本）'
if (Test-Path $dist) { Get-ChildItem $dist -Filter *.apk -ErrorAction SilentlyContinue | Remove-Item -Force }
New-Item -ItemType Directory -Force -Path $dist | Out-Null

$map = @{
  'app-arm64-v8a-release.apk'   = 'arm64-v8a'
  'app-armeabi-v7a-release.apk' = 'armeabi-v7a'
  'app-x86_64-release.apk'      = 'x86_64'
}
$assets = @()
foreach ($key in $map.Keys) {
  $src = Join-Path $appDir ('build\app\outputs\flutter-apk\' + $key)
  if (Test-Path $src) {
    $name = 'xaiu_class-v' + $Version + '-' + $map[$key] + '-release.apk'
    $dst = Join-Path $dist $name
    Copy-Item $src $dst -Force
    $assets += $dst
    Write-Host ('    ' + $name)
  }
}

Write-Host '==> 读取 GitHub 凭据'
$credInput = @"
protocol=https
host=github.com

"@
$credOut = $credInput | git credential fill 2>$null
$token = ($credOut | Where-Object { $_ -like 'password=*' }) -replace '^password=', ''
if ([string]::IsNullOrEmpty($token)) { throw '没有找到 GitHub 凭据，请先执行一次 git push' }

$headers = @{
  Authorization = 'token ' + $token
  'User-Agent'  = 'xaiu-release-script'
  'Accept'      = 'application/vnd.github+json'
}

Write-Host ('==> 创建 Release v' + $Version)
$body = @{
  tag_name   = 'v' + $Version
  name       = 'v' + $Version
  body       = $Notes
  draft      = $false
  prerelease = $false
} | ConvertTo-Json
$bodyBytes = [System.Text.Encoding]::UTF8.GetBytes($body)
$release = Invoke-RestMethod -Method Post -Uri ('https://api.github.com/repos/' + $Repo + '/releases') -Headers $headers -Body $bodyBytes -ContentType 'application/json; charset=utf-8'

foreach ($asset in $assets) {
  $fileName = Split-Path $asset -Leaf
  $uploadUrl = 'https://uploads.github.com/repos/' + $Repo + '/releases/' + $release.id + '/assets?name=' + $fileName
  Invoke-RestMethod -Method Post -Uri $uploadUrl -Headers $headers -InFile $asset -ContentType 'application/vnd.android.package-archive' | Out-Null
  Write-Host ('    已上传 ' + $fileName)
}

Write-Host '==> 只保留最近 2 个 Release'
$releases = Invoke-RestMethod -Uri ('https://api.github.com/repos/' + $Repo + '/releases?per_page=100') -Headers $headers
$sorted = $releases | Sort-Object -Property published_at -Descending
$index = 0
foreach ($item in $sorted) {
  $index = $index + 1
  if ($index -gt 2) {
    Invoke-RestMethod -Method Delete -Uri ('https://api.github.com/repos/' + $Repo + '/releases/' + $item.id) -Headers $headers | Out-Null
    Write-Host ('    已删除旧版本 ' + $item.tag_name)
  }
}

Write-Host '==> 完成'
Write-Host ('    Release: https://github.com/' + $Repo + '/releases/tag/v' + $Version)
Write-Host ('    dist   : ' + $dist)
