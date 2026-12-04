# 西外课表 · 前端概念图渲染脚本
# 依赖：本机安装 Google Chrome（或 Edge），无需 Node / npm。
# 用法：powershell -ExecutionPolicy Bypass -File .\render.ps1

[CmdletBinding()]
param(
  [int]$ScreenScale = 3,
  [double]$BoardScale = 1.5
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$output = Join-Path $root 'output'
New-Item -ItemType Directory -Force -Path $output | Out-Null

$programFilesX86 = [Environment]::GetFolderPath('ProgramFilesX86')
$chromeCandidates = @(
  (Join-Path $env:ProgramFiles 'Google\Chrome\Application\chrome.exe'),
  (Join-Path $programFilesX86 'Google\Chrome\Application\chrome.exe'),
  (Join-Path $env:LOCALAPPDATA 'Google\Chrome\Application\chrome.exe'),
  (Join-Path $env:ProgramFiles 'Microsoft\Edge\Application\msedge.exe'),
  (Join-Path $programFilesX86 'Microsoft\Edge\Application\msedge.exe')
)
$chrome = $chromeCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $chrome) {
  throw '未找到 Chrome / Edge。请先安装浏览器，或修改 $chromeCandidates。'
}

$profile = Join-Path $env:TEMP 'xaiu-design-chrome'

function Get-FileUrl([string]$relativePath) {
  $full = Join-Path $root $relativePath
  return 'file:///' + ($full -replace '\\', '/')
}

function Capture-Screen {
  param(
    [string]$relativePath,
    [string]$outputName,
    [int]$width,
    [int]$height,
    [double]$scale
  )

  $url = Get-FileUrl $relativePath
  $target = Join-Path $output $outputName

  $chromeArgs = @(
    '--headless=new',
    '--disable-gpu',
    '--hide-scrollbars',
    '--no-first-run',
    '--no-default-browser-check',
    '--allow-file-access-from-files',
    "--force-device-scale-factor=$scale",
    "--window-size=$width,$height",
    "--user-data-dir=$profile",
    "--screenshot=$target",
    $url
  )

  & $chrome @chromeArgs 2>$null

  if (-not (Test-Path $target)) {
    throw "截图失败：$outputName"
  }

  $bytes = (Get-Item $target).Length
  Write-Host ("OK  {0,-24} {1,9:N0} bytes" -f $outputName, $bytes)
}

Write-Host "使用浏览器：$chrome"
Write-Host '开始渲染 390 × 844 页面图…'

Capture-Screen 'screens/today.html'          '01-today.png'         390 844 $ScreenScale
Capture-Screen 'screens/timetable.html'      '02-timetable.png'     390 844 $ScreenScale
Capture-Screen 'screens/add-course.html'     '03-add-course.png'    390 844 $ScreenScale
Capture-Screen 'screens/course-detail.html'  '04-course-detail.png' 390 844 $ScreenScale

Write-Host '开始渲染 2400 × 1500 总览图…'
Capture-Screen 'overview.html' '00-overview.png' 2400 1500 $BoardScale

Write-Host ''
Write-Host "全部完成：$output"
