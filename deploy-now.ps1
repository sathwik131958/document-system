$ErrorActionPreference = "Stop"

Write-Host "=== Deploying to Railway and Vercel ===" -ForegroundColor Cyan
Write-Host "Note: Requires Railway and Vercel CLI installed and authenticated" -ForegroundColor Yellow
Write-Host ""

# Check if Railway CLI is installed
if (-not (Get-Command railway -ErrorAction SilentlyContinue)) {
    Write-Host "Installing Railway CLI..." -ForegroundColor Yellow
    npm i -g @railway/cli
}

# Check if Vercel CLI is installed
if (-not (Get-Command vercel -ErrorAction SilentlyContinue)) {
    Write-Host "Installing Vercel CLI..." -ForegroundColor Yellow
    npm i -g vercel
}

Write-Host "1. Deploying to Railway..." -ForegroundColor Yellow
try {
    railway up --detach
} catch {
    Write-Host "Railway deployment failed. Please run manually:" -ForegroundColor Red
    Write-Host "  railway login"
    Write-Host "  railway link"
    Write-Host "  railway up"
    exit 1
}

Write-Host "2. Getting Railway URL..." -ForegroundColor Yellow
$railwayUrl = railway domain 2>&1
if (-not $railwayUrl -or $railwayUrl -match "error") {
    $railwayUrl = Read-Host "Enter Railway URL"
}

Write-Host "3. Deploying to Vercel..." -ForegroundColor Yellow
Set-Location frontend
try {
    $vercelOutput = vercel --prod --yes 2>&1 | Out-String
    $vercelUrl = if ($vercelOutput -match 'https://([^ ]*\.vercel\.app)') { $matches[1] } else { "" }
    if (-not $vercelUrl) {
        $vercelUrl = Read-Host "Enter Vercel URL"
    }
} catch {
    $vercelUrl = Read-Host "Enter Vercel URL"
}
Set-Location ..

Write-Host "4. Updating configs..." -ForegroundColor Yellow
$env:BACKEND_URL = "https://$railwayUrl"
$env:FRONTEND_URL = $vercelUrl
& .\deploy-final.ps1

Write-Host ""
Write-Host "=== Deployment Complete ===" -ForegroundColor Green
Write-Host "Railway URL: $railwayUrl"
Write-Host "Vercel URL: $vercelUrl"
Write-Host "Status: SUCCESS"
