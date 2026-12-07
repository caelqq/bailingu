# Builds the RELEASE web app and serves it locally for demos (fast, like the real thing).
# Usage (from the project folder):   powershell -ExecutionPolicy Bypass -File tools\run_demo.ps1
#   -Port 8080     choose another port
#   -NoBuild       skip the build and just serve what is already in build\web
param([int]$Port = 8080, [switch]$NoBuild)
$root = Split-Path $PSScriptRoot -Parent
Set-Location $root
if (-not $NoBuild) {
  Write-Host "Building release web app (about 1-2 minutes)..."
  flutter build web --release
  if ($LASTEXITCODE -ne 0) { Write-Host "Build failed."; exit 1 }
}
$dir = Join-Path $root 'build\web'
Write-Host ""
Write-Host "Bailingu demo is running at  http://localhost:$Port   (press Ctrl+C to stop)"
Start-Process "http://localhost:$Port"
python -m http.server $Port --directory $dir
