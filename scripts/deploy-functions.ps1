# Deploy Firebase Cloud Functions only.
# Prerequisites: firebase login, and run from repo root or have function/ folder here.
# Run from repo root: .\scripts\deploy-functions.ps1

$ErrorActionPreference = "Stop"
$root = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$functionDir = Join-Path $root "function"

if (-not (Test-Path $functionDir)) {
    Write-Error "function folder not found at: $functionDir"
}

Write-Host "Deploying Cloud Functions from: $functionDir" -ForegroundColor Cyan
Set-Location $functionDir
firebase deploy --only functions
$code = $LASTEXITCODE
Set-Location $root
if ($code -ne 0) { exit $code }
Write-Host "Done. If you see errors, run 'firebase login' first." -ForegroundColor Green
