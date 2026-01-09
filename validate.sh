#!/bin/bash
set -e

BACKEND_URL=${1:-${BACKEND_URL:-"https://document-system-production.up.railway.app"}}
FRONTEND_URL=${2:-${FRONTEND_URL:-"https://document-system-theta.vercel.app"}}

echo "Validating Backend..."
curl -sf "$BACKEND_URL/api/health" || exit 1

echo "Validating Frontend..."
curl -sf "$FRONTEND_URL" || exit 1

echo "Validating Sepolia..."
curl -sf -X POST https://rpc.sepolia.org -H "Content-Type: application/json" -d '{"jsonrpc":"2.0","method":"eth_chainId","params":[],"id":1}' | grep -q "0xaa36a7" || exit 1

echo "All validations passed"
