$ErrorActionPreference = "Stop"

Write-Host "=== Railway Login ===" -ForegroundColor Cyan
railway login
if ($LASTEXITCODE -ne 0) { exit 1 }

Write-Host "=== Vercel Login ===" -ForegroundColor Cyan
vercel login
if ($LASTEXITCODE -ne 0) { exit 1 }

Write-Host "=== Deploying Backend to Railway ===" -ForegroundColor Yellow
railway up --detach
if ($LASTEXITCODE -ne 0) { exit 1 }

Write-Host "=== Getting Railway URL ===" -ForegroundColor Yellow
$railwayOutput = railway domain 2>&1 | Out-String
$railwayUrl = if ($railwayOutput -match '([a-zA-Z0-9-]+\.up\.railway\.app)') { $matches[1] } else { "" }
if (-not $railwayUrl) {
    $railwayStatus = railway status 2>&1 | Out-String
    if ($railwayStatus -match 'https://([^ ]+)') { $railwayUrl = $matches[1] }
}

Write-Host "=== Deploying Frontend to Vercel ===" -ForegroundColor Yellow
Set-Location frontend
$vercelOutput = vercel --prod --yes 2>&1 | Out-String
$vercelUrl = if ($vercelOutput -match 'https://([^ ]+\.vercel\.app)') { $matches[1] } else { "" }
Set-Location ..

Write-Host "=== Updating Configs ===" -ForegroundColor Yellow
if (Test-Path "frontend\.env.production") {
    $content = Get-Content "frontend\.env.production" -Raw
    $content = $content -replace "https://document-system-production.up.railway.app", "https://$railwayUrl"
    $content = $content -replace "https://document-system-theta.vercel.app", "https://$vercelUrl"
    Set-Content -Path "frontend\.env.production" -Value $content
}

Write-Host "=== Testing URLs ===" -ForegroundColor Yellow
try {
    $null = Invoke-WebRequest -Uri "https://$railwayUrl/api/health" -UseBasicParsing -TimeoutSec 10
    $backendOk = $true
} catch { $backendOk = $false }

try {
    $null = Invoke-WebRequest -Uri "https://$vercelUrl" -UseBasicParsing -TimeoutSec 10
    $frontendOk = $true
} catch { $frontendOk = $false }

if ($backendOk -and $frontendOk) {
    Write-Host "Railway URL: https://$railwayUrl"
    Write-Host "Vercel URL: https://$vercelUrl"
    Write-Host "SUCCESS"
} else {
    Write-Host "Railway URL: https://$railwayUrl"
    Write-Host "Vercel URL: https://$vercelUrl"
    Write-Host "FAILED"
    exit 1
}
