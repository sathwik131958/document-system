#!/bin/bash
set -e

BACKEND_URL=${1:-${BACKEND_URL:-"https://document-system-production.up.railway.app"}}
FRONTEND_URL=${2:-${FRONTEND_URL:-"https://document-system-theta.vercel.app"}}

echo "=== Smoke Tests ==="

echo "Test 1: Backend Health..."
if curl -sf "$BACKEND_URL/api/health" > /dev/null; then
    echo "✓ Backend healthy"
else
    echo "✗ Backend failed"
    exit 1
fi

echo "Test 2: Backend Readiness..."
if curl -sf "$BACKEND_URL/api/ready" > /dev/null; then
    echo "✓ Backend ready"
else
    echo "✗ Backend not ready"
    exit 1
fi

echo "Test 3: Frontend..."
if curl -sf "$FRONTEND_URL" > /dev/null; then
    echo "✓ Frontend accessible"
else
    echo "✗ Frontend failed"
    exit 1
fi

echo "Test 4: Sepolia RPC..."
if curl -sf -X POST https://rpc.sepolia.org \
    -H "Content-Type: application/json" \
    -d '{"jsonrpc":"2.0","method":"eth_chainId","params":[],"id":1}' \
    | grep -q "0xaa36a7"; then
    echo "✓ Sepolia connected"
else
    echo "✗ Sepolia failed"
    exit 1
fi

echo "=== All tests passed ==="
