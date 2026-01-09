#!/bin/bash
set -e

BACKEND_URL=${BACKEND_URL:-"https://document-system-production.up.railway.app"}
FRONTEND_URL=${FRONTEND_URL:-"https://document-system-theta.vercel.app"}

echo "=== Finalizing Production Deployment ==="

echo "1. Updating URLs..."
sed -i.bak "s|https://document-system-production.up.railway.app|$BACKEND_URL|g" frontend/.env.production
sed -i.bak "s|https://document-system-theta.vercel.app|$FRONTEND_URL|g" frontend/.env.production
rm -f frontend/.env.production.bak

echo "2. Running smoke tests..."
./validate.sh "$BACKEND_URL" "$FRONTEND_URL"

echo "3. Preparing git commit..."
git add -A
git status

echo "=== Ready to commit ==="
echo "Run: git commit -m 'Production release v1.0.0'"
echo "Run: git tag -a v1.0.0 -m 'Production release v1.0.0'"
echo "Run: git push origin main && git push origin v1.0.0"
