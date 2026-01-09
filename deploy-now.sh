#!/bin/bash
set -e

echo "=== Deploying to Railway and Vercel ==="
echo "Note: Requires Railway and Vercel CLI installed and authenticated"
echo ""

# Check if Railway CLI is installed
if ! command -v railway &> /dev/null; then
    echo "Installing Railway CLI..."
    npm i -g @railway/cli
fi

# Check if Vercel CLI is installed
if ! command -v vercel &> /dev/null; then
    echo "Installing Vercel CLI..."
    npm i -g vercel
fi

echo "1. Deploying to Railway..."
railway up --detach || {
    echo "Railway deployment failed. Please run manually:"
    echo "  railway login"
    echo "  railway link"
    echo "  railway up"
    exit 1
}

echo "2. Getting Railway URL..."
RAILWAY_URL=$(railway domain 2>/dev/null || echo "")
if [ -z "$RAILWAY_URL" ]; then
    echo "Please get Railway URL manually from dashboard"
    read -p "Enter Railway URL: " RAILWAY_URL
fi

echo "3. Deploying to Vercel..."
cd frontend
VERCEL_URL=$(vercel --prod --yes 2>&1 | grep -o 'https://[^ ]*\.vercel\.app' | head -1 || echo "")
if [ -z "$VERCEL_URL" ]; then
    echo "Please get Vercel URL manually from deployment output"
    read -p "Enter Vercel URL: " VERCEL_URL
fi
cd ..

echo "4. Updating configs..."
export BACKEND_URL="https://$RAILWAY_URL"
export FRONTEND_URL="$VERCEL_URL"
./deploy-final.sh

echo ""
echo "=== Deployment Complete ==="
echo "Railway URL: $RAILWAY_URL"
echo "Vercel URL: $VERCEL_URL"
echo "Status: SUCCESS"
