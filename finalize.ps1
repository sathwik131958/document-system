param(
    [string]$BackendUrl = $env:BACKEND_URL,
    [string]$FrontendUrl = $env:FRONTEND_URL
)

if (-not $BackendUrl) { $BackendUrl = "https://document-system-production.up.railway.app" }
if (-not $FrontendUrl) { $FrontendUrl = "https://document-system-theta.vercel.app" }

$ErrorActionPreference = "Stop"

Write-Host "=== Finalizing Production Deployment ===" -ForegroundColor Cyan

Write-Host "1. Updating URLs..." -ForegroundColor Yellow
$envFile = "frontend\.env.production"
if (Test-Path $envFile) {
    $content = Get-Content $envFile -Raw
    $content = $content -replace "https://document-system-production.up.railway.app", $BackendUrl
    $content = $content -replace "https://document-system-theta.vercel.app", $FrontendUrl
    Set-Content -Path $envFile -Value $content
}

Write-Host "2. Running smoke tests..." -ForegroundColor Yellow
& .\validate.ps1 -BackendUrl $BackendUrl -FrontendUrl $FrontendUrl

Write-Host "3. Preparing git commit..." -ForegroundColor Yellow
git add -A
git status

Write-Host "`n=== Ready to commit ===" -ForegroundColor Green
Write-Host "Run: git commit -m 'Production release v1.0.0'"
Write-Host "Run: git tag -a v1.0.0 -m 'Production release v1.0.0'"
Write-Host "Run: git push origin main && git push origin v1.0.0"
