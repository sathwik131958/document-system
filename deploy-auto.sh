#!/bin/bash
set -e

echo "=== Railway Login ==="
railway login || exit 1

echo "=== Vercel Login ==="
vercel login || exit 1

echo "=== Deploying Backend to Railway ==="
railway up --detach || exit 1

echo "=== Getting Railway URL ==="
RAILWAY_URL=$(railway domain 2>/dev/null | grep -o '[a-zA-Z0-9-]*\.up\.railway\.app' | head -1)
if [ -z "$RAILWAY_URL" ]; then
    RAILWAY_URL=$(railway status 2>/dev/null | grep -o 'https://[^ ]*' | head -1 | sed 's|https://||')
fi

echo "=== Deploying Frontend to Vercel ==="
cd frontend
VERCEL_OUTPUT=$(vercel --prod --yes 2>&1)
VERCEL_URL=$(echo "$VERCEL_OUTPUT" | grep -o 'https://[^ ]*\.vercel\.app' | head -1 | sed 's|https://||')
cd ..

echo "=== Updating Configs ==="
if [ -f "frontend/.env.production" ]; then
    sed -i.bak "s|https://document-system-production.up.railway.app|https://$RAILWAY_URL|g" frontend/.env.production
    sed -i.bak "s|https://document-system-theta.vercel.app|https://$VERCEL_URL|g" frontend/.env.production
    rm -f frontend/.env.production.bak
fi

echo "=== Testing URLs ==="
curl -sf "https://$RAILWAY_URL/api/health" > /dev/null && BACKEND_OK=1 || BACKEND_OK=0
curl -sf "https://$VERCEL_URL" > /dev/null && FRONTEND_OK=1 || FRONTEND_OK=0

if [ $BACKEND_OK -eq 1 ] && [ $FRONTEND_OK -eq 1 ]; then
    echo "Railway URL: https://$RAILWAY_URL"
    echo "Vercel URL: https://$VERCEL_URL"
    echo "SUCCESS"
else
    echo "Railway URL: https://$RAILWAY_URL"
    echo "Vercel URL: https://$VERCEL_URL"
    echo "FAILED"
    exit 1
fi
