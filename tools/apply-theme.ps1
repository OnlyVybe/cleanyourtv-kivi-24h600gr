# Apply a theme: copy its config.xml (and wallpapers, if present) into launcher/, then build.
#   powershell -File tools\apply-theme.ps1 -Theme dark-classic
# ASCII only, so the file works under any Windows PowerShell host encoding.
param([Parameter(Mandatory = $true)][string]$Theme)
$ErrorActionPreference = 'Stop'
$here = $PSScriptRoot
$repo = Split-Path -Parent $here
$themeDir = Join-Path $repo "themes\$Theme"
if (-not (Test-Path $themeDir)) { throw "no theme: themes\$Theme (available: themes\dark-classic)" }

$cfg = Join-Path $themeDir 'config.xml'
if (-not (Test-Path $cfg)) { throw "theme has no config.xml: $cfg" }

# 1. Config.
Copy-Item $cfg (Join-Path $repo 'launcher\res\values\config.xml') -Force
Write-Output "config.xml <- themes/$Theme/config.xml"

# 2. Wallpapers, only if the theme ships its own.
$walls = Join-Path $themeDir 'wallpapers'
if (Test-Path $walls) {
    $dest = Join-Path $repo 'launcher\assets\wallpapers'
    Remove-Item "$dest\*.jpg" -Force -ErrorAction SilentlyContinue
    Get-ChildItem $walls -Filter '*.jpg' | Copy-Item -Destination $dest -Force
    Write-Output "wallpapers <- themes\$Theme\wallpapers"
} else {
    Write-Output "wallpapers: keeping launcher\assets\wallpapers"
}

# 3. Build only. Installation stays a separate, explicit step.
$build = Join-Path $repo 'launcher\build.ps1'
if (-not (Test-Path $build)) { throw "no launcher\build.ps1" }
Write-Output "building..."
& powershell -NoProfile -File $build -Build
if ($LASTEXITCODE -ne 0) { throw "build failed" }
Write-Output "done. install with: powershell -File launcher\build.ps1  (or use the release APK and tools\tv.py)"