$VERSION = "1.0.0"
$ErrorActionPreference = "Stop"

Write-Host "=== Committing Release ===" -ForegroundColor Cyan

git add -A
git status

$confirm = Read-Host "Commit changes? (y/n)"
if ($confirm -eq "y" -or $confirm -eq "Y") {
    $commitMsg = @"
Production release v$VERSION

- Migrated to Sepolia testnet
- Railway backend deployment ready
- Vercel frontend deployment ready
- Production hardening complete
- Security headers enabled
- Health check endpoints added
- Build optimizations applied
"@
    
    git commit -m $commitMsg
    git tag -a "v$VERSION" -m "Production release v$VERSION"
    
    Write-Host "`n=== Ready to push ===" -ForegroundColor Green
    Write-Host "Run: git push origin main"
    Write-Host "Run: git push origin v$VERSION"
} else {
    Write-Host "Aborted" -ForegroundColor Red
    exit 1
}
