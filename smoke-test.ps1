param(
    [string]$BackendUrl = $env:BACKEND_URL,
    [string]$FrontendUrl = $env:FRONTEND_URL
)

if (-not $BackendUrl) { $BackendUrl = "https://document-system-production.up.railway.app" }
if (-not $FrontendUrl) { $FrontendUrl = "https://document-system-theta.vercel.app" }

$ErrorActionPreference = "Stop"

Write-Host "=== Smoke Tests ===" -ForegroundColor Cyan

Write-Host "Test 1: Backend Health..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "$BackendUrl/api/health" -UseBasicParsing -TimeoutSec 10
    if ($response.StatusCode -eq 200) {
        Write-Host "✓ Backend healthy" -ForegroundColor Green
    } else { exit 1 }
} catch { Write-Host "✗ Backend failed" -ForegroundColor Red; exit 1 }

Write-Host "Test 2: Backend Readiness..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "$BackendUrl/api/ready" -UseBasicParsing -TimeoutSec 10
    if ($response.StatusCode -eq 200) {
        Write-Host "✓ Backend ready" -ForegroundColor Green
    } else { exit 1 }
} catch { Write-Host "✗ Backend not ready" -ForegroundColor Red; exit 1 }

Write-Host "Test 3: Frontend..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri $FrontendUrl -UseBasicParsing -TimeoutSec 10
    if ($response.StatusCode -eq 200) {
        Write-Host "✓ Frontend accessible" -ForegroundColor Green
    } else { exit 1 }
} catch { Write-Host "✗ Frontend failed" -ForegroundColor Red; exit 1 }

Write-Host "Test 4: Sepolia RPC..." -ForegroundColor Yellow
$body = @{jsonrpc="2.0";method="eth_chainId";params=@();id=1} | ConvertTo-Json
try {
    $response = Invoke-WebRequest -Uri "https://rpc.sepolia.org" -Method POST -Body $body -ContentType "application/json" -UseBasicParsing -TimeoutSec 10
    if ($response.Content -match "0xaa36a7") {
        Write-Host "✓ Sepolia connected" -ForegroundColor Green
    } else { exit 1 }
} catch { Write-Host "✗ Sepolia failed" -ForegroundColor Red; exit 1 }

Write-Host "=== All tests passed ===" -ForegroundColor Green
