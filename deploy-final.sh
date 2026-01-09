#!/bin/bash
set -e

export BACKEND_URL=${BACKEND_URL:-"https://document-system-production.up.railway.app"}
export FRONTEND_URL=${FRONTEND_URL:-"https://document-system-theta.vercel.app"}

echo "=== Finalizing Production Deployment ==="

if [ -f "frontend/.env.production" ]; then
    echo "1. Updating .env.production..."
    sed -i.bak "s|https://document-system-production.up.railway.app|$BACKEND_URL|g" frontend/.env.production
    sed -i.bak "s|https://document-system-theta.vercel.app|$FRONTEND_URL|g" frontend/.env.production
    rm -f frontend/.env.production.bak
fi

echo "2. Running smoke tests..."
./smoke-test.sh "$BACKEND_URL" "$FRONTEND_URL"

echo "3. Initializing git (if needed)..."
if [ ! -d ".git" ]; then
    git init
    git branch -M main
fi

echo "4. Staging changes..."
git add -A

echo "5. Commit & Tag..."
git commit -m "Production release v1.0.0

- Migrated to Sepolia testnet
- Railway backend deployment ready
- Vercel frontend deployment ready
- Production hardening complete
- Security headers enabled
- Health check endpoints added
- Build optimizations applied" || echo "No changes to commit"

git tag -a v1.0.0 -m "Production release v1.0.0" 2>/dev/null || echo "Tag exists"

echo "=== Ready to push ==="
echo "Run: git remote add origin <your-repo-url> (if needed)"
echo "Run: git push -u origin main"
echo "Run: git push origin v1.0.0"
