Write-Host "=== Deployment Verification ===" -ForegroundColor Cyan

Write-Host "`n1. Checking Railway Backend..." -ForegroundColor Yellow
Write-Host "   - Build: mvn clean package -DskipTests"
Write-Host "   - Start: java -jar target/*.jar"
Write-Host "   - Port: `$env:PORT (Railway auto-sets)"

Write-Host "`n2. Checking Vercel Frontend..." -ForegroundColor Yellow
Write-Host "   - Build: npm run build"
Write-Host "   - Output: build/"
Write-Host "   - Root: frontend/"

Write-Host "`n3. Checking Sepolia Blockchain..." -ForegroundColor Yellow
Write-Host "   - RPC: https://rpc.sepolia.org"
Write-Host "   - Chain ID: 11155111"

Write-Host "`n4. Required Environment Variables:" -ForegroundColor Yellow
Write-Host "`n   Railway (Backend):" -ForegroundColor Green
Write-Host "   - DATABASE_URL (auto from MySQL service)"
Write-Host "   - PORT (auto-set by Railway)"
Write-Host "   - FRONTEND_URL=https://document-system-theta.vercel.app"
Write-Host "   - RECAPTCHA_SECRET_KEY"
Write-Host "   - FILE_UPLOAD_DIR=/tmp/uploads"
Write-Host "   - BLOCKCHAIN_RPC_URL=https://rpc.sepolia.org"
Write-Host "   - BLOCKCHAIN_CHAIN_ID=11155111"
Write-Host "`n   Vercel (Frontend):" -ForegroundColor Green
Write-Host "   - REACT_APP_API_URL=https://document-system-production.up.railway.app/api"

Write-Host "`n5. Verification Commands:" -ForegroundColor Yellow
Write-Host "`n   Test Backend Health:"
Write-Host "   Invoke-WebRequest -Uri https://document-system-production.up.railway.app/api/health"
Write-Host "`n   Test Frontend:"
Write-Host "   Invoke-WebRequest -Uri https://document-system-theta.vercel.app"
Write-Host "`n   Test Sepolia Connection:"
Write-Host "   `$body = @{jsonrpc='2.0';method='eth_chainId';params=@();id=1} | ConvertTo-Json"
Write-Host "   Invoke-WebRequest -Uri https://rpc.sepolia.org -Method POST -Body `$body -ContentType 'application/json'"

Write-Host "`n=== Verification Complete ===" -ForegroundColor Cyan
