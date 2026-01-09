param(
    [string]$BackendUrl = $env:BACKEND_URL,
    [string]$FrontendUrl = $env:FRONTEND_URL
)

if (-not $BackendUrl) { $BackendUrl = "https://document-system-production.up.railway.app" }
if (-not $FrontendUrl) { $FrontendUrl = "https://document-system-theta.vercel.app" }

$ErrorActionPreference = "Stop"

Write-Host "Validating Backend..." -ForegroundColor Cyan
try {
    $response = Invoke-WebRequest -Uri "$BackendUrl/api/health" -UseBasicParsing
    if ($response.StatusCode -ne 200) { exit 1 }
} catch { exit 1 }

Write-Host "Validating Frontend..." -ForegroundColor Cyan
try {
    $response = Invoke-WebRequest -Uri $FrontendUrl -UseBasicParsing
    if ($response.StatusCode -ne 200) { exit 1 }
} catch { exit 1 }

Write-Host "Validating Sepolia..." -ForegroundColor Cyan
$body = @{jsonrpc="2.0";method="eth_chainId";params=@();id=1} | ConvertTo-Json
try {
    $response = Invoke-WebRequest -Uri "https://rpc.sepolia.org" -Method POST -Body $body -ContentType "application/json" -UseBasicParsing
    if ($response.Content -notmatch "0xaa36a7") { exit 1 }
} catch { exit 1 }

Write-Host "All validations passed" -ForegroundColor Green
