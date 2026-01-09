# Production Hardening

## Build Commands

**Backend:**
```bash
mvn clean package -DskipTests -Dmaven.test.skip=true
java -jar target/*.jar
```

**Frontend:**
```bash
cd frontend
npm ci
GENERATE_SOURCEMAP=false npm run build
```

## Security Features

1. **Security Headers:**
   - X-Content-Type-Options: nosniff
   - X-Frame-Options: DENY
   - X-XSS-Protection: 1; mode=block
   - Strict-Transport-Security
   - Content-Security-Policy
   - Referrer-Policy

2. **Health Checks:**
   - `/api/health` - Full health check (database + blockchain)
   - `/api/ready` - Readiness probe (database only)

3. **Error Handling:**
   - No stack traces in production
   - No sensitive error messages
   - Proper HTTP status codes

4. **Build Optimizations:**
   - No source maps in production
   - Layered JAR for faster startup
   - Excluded dev dependencies

## Verification

```bash
# Health check
curl https://document-system-production.up.railway.app/api/health

# Readiness
curl https://document-system-production.up.railway.app/api/ready
```
