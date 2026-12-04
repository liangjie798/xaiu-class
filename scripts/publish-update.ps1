param(
  [Parameter(Mandatory = $true)][string]$Version,
  [string]$Bucket = 'xaiu-class-release',
  [string]$Endpoint = 'oss-cn-chengdu.aliyuncs.com',
  [string]$Notes = '',
  [string]$PageUrl = 'https://lht574.cn/Xaiuclass/'
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$dist = Join-Path $root 'xaiu_class_app\dist'
$base = 'https://' + $Bucket + '.' + $Endpoint

if (-not (Get-Command ossutil -ErrorAction SilentlyContinue)) {
  throw '未找到 ossutil，请先安装并执行 ossutil config'
}

$files = @(
  @{ Local = ('xaiu_class-v' + $Version + '-arm64-v8a-release.apk'); Remote = ('app/xaiu-class-v' + $Version + '-arm64-v8a-release.apk') },
  @{ Local = ('xaiu_class-v' + $Version + '-armeabi-v7a-release.apk'); Remote = ('app/xaiu-class-v' + $Version + '-armeabi-v7a-release.apk') },
  @{ Local = ('xaiu_class-v' + $Version + '-x86_64-release.apk'); Remote = ('app/xaiu-class-v' + $Version + '-x86_64-release.apk') }
)

foreach ($file in $files) {
  $localPath = Join-Path $dist $file.Local
  if (-not (Test-Path $localPath)) {
    throw ('缺少安装包：' + $localPath)
  }
  Write-Host ('上传 ' + $file.Local)
  ossutil cp $localPath ('oss://' + $Bucket + '/' + $file.Remote) -f | Out-Null
}

$latest = [ordered]@{
  version = $Version
  notes   = $Notes
  url     = ($base + '/app/xaiu-class-v' + $Version + '-arm64-v8a-release.apk')
  page_url = $PageUrl
}
$jsonPath = Join-Path $dist 'latest.json'
$latest | ConvertTo-Json | Set-Content -Path $jsonPath -Encoding UTF8
ossutil cp $jsonPath ('oss://' + $Bucket + '/latest.json') -f | Out-Null

Write-Host ''
Write-Host ('清单地址：' + $base + '/latest.json')
Write-Host ('安装包  ：' + $base + '/app/xaiu-class-v' + $Version + '-arm64-v8a-release.apk')
Write-Host '把清单地址填到 AppConfig.updateManifestUrl 即可。'
