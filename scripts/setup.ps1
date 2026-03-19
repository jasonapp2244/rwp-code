# MyTaxi setup script – installs dependencies and gets Flutter packages.
# Run from repo root: .\scripts\setup.ps1
# You still need to: Firebase login, flutterfire configure, add API keys, deploy.

$ErrorActionPreference = "Stop"
$root = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path

Write-Host "MyTaxi setup (root: $root)" -ForegroundColor Cyan

# Database import deps
$dbPath = Join-Path $root "Database\Database"
if (Test-Path $dbPath) {
    Write-Host "`n[1/4] Database: npm install..." -ForegroundColor Yellow
    Set-Location $dbPath
    npm install
    if ($LASTEXITCODE -ne 0) { throw "Database npm install failed." }
} else {
    Write-Host "`n[1/4] Database folder not found, skipping." -ForegroundColor Gray
}

# Cloud Functions deps
$fnPath = Join-Path $root "function\functions"
if (Test-Path $fnPath) {
    Write-Host "`n[2/4] Cloud Functions: npm install..." -ForegroundColor Yellow
    Set-Location $fnPath
    npm install
    if ($LASTEXITCODE -ne 0) { throw "Functions npm install failed." }
} else {
    Write-Host "`n[2/4] function\functions not found, skipping." -ForegroundColor Gray
}

# Flutter: admin, customer, driver
foreach ($app in @("admin","customer","driver")) {
    $appPath = Join-Path $root $app
    if (Test-Path $appPath) {
        Write-Host "`n[3/4] $app : flutter pub get..." -ForegroundColor Yellow
        Set-Location $appPath
        flutter pub get
        if ($LASTEXITCODE -ne 0) { Write-Warning "$app flutter pub get had issues." }
    }
}

Set-Location $root
Write-Host "`n[4/4] Done. See SETUP.md for Firebase login, API keys, and deploy steps." -ForegroundColor Green
