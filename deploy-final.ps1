$BackendUrl = if ($env:BACKEND_URL) { $env:BACKEND_URL } else { "https://document-system-production.up.railway.app" }
$FrontendUrl = if ($env:FRONTEND_URL) { $env:FRONTEND_URL } else { "https://document-system-theta.vercel.app" }

$ErrorActionPreference = "Stop"

Write-Host "=== Finalizing Production Deployment ===" -ForegroundColor Cyan

if (Test-Path "frontend\.env.production") {
    Write-Host "1. Updating .env.production..." -ForegroundColor Yellow
    $content = Get-Content "frontend\.env.production" -Raw
    $content = $content -replace "https://document-system-production.up.railway.app", $BackendUrl
    $content = $content -replace "https://document-system-theta.vercel.app", $FrontendUrl
    Set-Content -Path "frontend\.env.production" -Value $content
}

Write-Host "2. Running smoke tests..." -ForegroundColor Yellow
& .\smoke-test.ps1 -BackendUrl $BackendUrl -FrontendUrl $FrontendUrl

Write-Host "3. Initializing git (if needed)..." -ForegroundColor Yellow
if (-not (Test-Path ".git")) {
    git init
    git branch -M main
}

Write-Host "4. Staging changes..." -ForegroundColor Yellow
git add -A

Write-Host "5. Commit & Tag..." -ForegroundColor Yellow
$commitMsg = @"
Production release v1.0.0

- Migrated to Sepolia testnet
- Railway backend deployment ready
- Vercel frontend deployment ready
- Production hardening complete
- Security headers enabled
- Health check endpoints added
- Build optimizations applied
"@

git commit -m $commitMsg 2>&1 | Out-Null
if ($LASTEXITCODE -ne 0) { Write-Host "No changes to commit" -ForegroundColor Yellow }

git tag -a v1.0.0 -m "Production release v1.0.0" 2>&1 | Out-Null
if ($LASTEXITCODE -ne 0) { Write-Host "Tag exists" -ForegroundColor Yellow }

Write-Host "`n=== Ready to push ===" -ForegroundColor Green
Write-Host "Run: git remote add origin <your-repo-url> (if needed)"
Write-Host "Run: git push -u origin main"
Write-Host "Run: git push origin v1.0.0"
