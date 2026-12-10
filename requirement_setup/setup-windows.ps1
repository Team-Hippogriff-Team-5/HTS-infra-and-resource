$ErrorActionPreference = "Stop"

# ==============================================================================
# HTS-infra — Windows PowerShell Requirement Setup (.ps1)
# ==============================================================================

$RootDir = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$BackendDir = Join-Path $RootDir "Patient-Logistics-Backend"
$DashboardDir = Join-Path $RootDir "RTT-Dashboard"
$MobileDir = Join-Path $RootDir "HTS-Mobile"

Write-Host "====================================================" -ForegroundColor Cyan
Write-Host "  HTS Requirement Setup (Windows PowerShell)        " -ForegroundColor Cyan
Write-Host "====================================================" -ForegroundColor Cyan

if (-not (Get-Command node -ErrorAction SilentlyContinue)) {
    Write-Error "Node.js 20+ is required. Install from https://nodejs.org"
    exit 1
}
Write-Host "✓ Node $(node -v) & npm $(npm -v)" -ForegroundColor Green

if (Test-Path $BackendDir) {
    if (-not (Test-Path "$BackendDir\.env") -and (Test-Path "$BackendDir\.env.example")) {
        Copy-Item "$BackendDir\.env.example" "$BackendDir\.env"
    }
    Push-Location $BackendDir
    npm install
    npx prisma generate
    npm run build
    Pop-Location
    Write-Host "✓ Backend ready" -ForegroundColor Green
}

if (Test-Path $DashboardDir) {
    if (-not (Test-Path "$DashboardDir\.env")) {
        "VITE_PUBLIC_BASE_API=http://localhost:3000/api" | Out-File -Encoding utf8 "$DashboardDir\.env"
    }
    Push-Location $DashboardDir
    npm install
    npm run build
    Pop-Location
    Write-Host "✓ Dashboard ready" -ForegroundColor Green
}

if (Test-Path $MobileDir) {
    Push-Location $MobileDir
    npm install
    Pop-Location
    Write-Host "✓ Mobile ready" -ForegroundColor Green
}

Write-Host "`nAll requirements installed! Next: .\HTS-infra\docker_setup\start-db-windows.bat" -ForegroundColor Green
