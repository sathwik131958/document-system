# Deployment Commands

## Railway Backend

```bash
# Build locally
mvn clean package -DskipTests

# Run locally
java -jar target/*.jar

# Railway auto-deploys on git push
git add .
git commit -m "Deploy backend"
git push origin main
```

**Railway Environment Variables:**
```
DATABASE_URL=mysql://... (auto from MySQL service)
PORT=8080 (auto-set)
FRONTEND_URL=https://document-system-theta.vercel.app
RECAPTCHA_SECRET_KEY=your-secret-key
FILE_UPLOAD_DIR=/tmp/uploads
BLOCKCHAIN_RPC_URL=https://rpc.sepolia.org
BLOCKCHAIN_CHAIN_ID=11155111
```

**Verify Backend:**
```bash
curl https://document-system-production.up.railway.app/api/health
```

## Vercel Frontend

```bash
cd frontend
npm install
npm run build

# Vercel auto-deploys on git push
git add .
git commit -m "Deploy frontend"
git push origin main
```

**Vercel Environment Variables:**
```
REACT_APP_API_URL=https://document-system-production.up.railway.app/api
```

**Verify Frontend:**
```bash
curl https://document-system-theta.vercel.app
```

## Sepolia Blockchain

**Verify Sepolia Connection:**
```bash
curl -X POST https://rpc.sepolia.org \
  -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","method":"eth_chainId","params":[],"id":1}'
```

**Expected Response:**
```json
{"jsonrpc":"2.0","id":1,"result":"0xaa36a7"}
```

**Chain ID:** 11155111 (0xaa36a7)
