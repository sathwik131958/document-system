# Deploy Now - Commands

## Railway Backend

```bash
# Install Railway CLI
npm i -g @railway/cli

# Login
railway login

# Initialize project
railway init

# Link to existing project (or create new)
railway link

# Deploy
railway up

# Get URL
railway domain
```

## Vercel Frontend

```bash
# Install Vercel CLI
npm i -g vercel

# Login
vercel login

# Deploy
cd frontend
vercel --prod

# Get URL from output
```

## Automated Script

```bash
# Set these after deployment
export RAILWAY_URL="<from railway domain command>"
export VERCEL_URL="<from vercel deploy output>"

# Update configs
./deploy-final.sh
```
