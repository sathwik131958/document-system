#!/bin/bash
set -e

VERSION="1.0.0"

echo "=== Committing Release ==="

git add -A
git status

read -p "Commit changes? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    git commit -m "Production release v$VERSION
    
    - Migrated to Sepolia testnet
    - Railway backend deployment ready
    - Vercel frontend deployment ready
    - Production hardening complete
    - Security headers enabled
    - Health check endpoints added
    - Build optimizations applied"
    
    git tag -a "v$VERSION" -m "Production release v$VERSION"
    
    echo "=== Ready to push ==="
    echo "Run: git push origin main"
    echo "Run: git push origin v$VERSION"
else
    echo "Aborted"
    exit 1
fi
