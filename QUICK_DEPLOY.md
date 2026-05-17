# 🚀 Quick Deployment Guide - IBM Bob

**Get IBM Bob running in production in under 30 minutes!**

---

## ⚡ Quick Start (5 Minutes)

### Prerequisites

- Node.js 18+ installed
- IBM Watsonx API credentials
- Git installed

### 1. Clone & Install (2 min)

```bash
# Clone the repository
git clone <your-repo-url>
cd TheAIAgentForAPPMaker

# Install dependencies
npm install
cd backend && npm install && cd ..
```

### 2. Configure Environment (2 min)

```bash
# Backend configuration
cd backend
cp .env.example .env
# Edit .env and add your Watsonx credentials

# Frontend configuration
cd ..
cp .env.example .env
# Edit .env and set VITE_API_BASE_URL
```

**Required values:**

- `WATSONX_API_KEY` - Your IBM Watsonx API key
- `WATSONX_PROJECT_ID` - Your Watsonx project ID
- `VITE_API_BASE_URL` - Backend URL (e.g., http://localhost:3001)

### 3. Start Application (1 min)

```bash
# Terminal 1: Start backend
cd backend
npm start

# Terminal 2: Start frontend
npm run dev
```

**Done!** Open http://localhost:5173

---

## 🔧 Automated Deployment

### Using the Deployment Script

```bash
# Development deployment (with tests)
powershell -ExecutionPolicy Bypass -File deploy.ps1 -Environment dev

# Fix vulnerabilities and deploy
powershell -ExecutionPolicy Bypass -File deploy.ps1 -FixVulnerabilities

# Build only (no deployment)
powershell -ExecutionPolicy Bypass -File deploy.ps1 -BuildOnly

# Skip tests (faster)
powershell -ExecutionPolicy Bypass -File deploy.ps1 -SkipTests

# Production deployment
powershell -ExecutionPolicy Bypass -File deploy.ps1 -Environment production
```

---

## 🏭 Production Deployment

### Option 1: Traditional Server

#### Backend (Node.js)

```bash
# 1. Install PM2 globally
npm install -g pm2

# 2. Build and start backend
cd backend
npm ci --production
pm2 start server.js --name ibm-bob-backend
pm2 save
pm2 startup

# 3. Configure nginx reverse proxy
sudo nano /etc/nginx/sites-available/ibm-bob
```

**Nginx configuration:**

```nginx
server {
    listen 80;
    server_name api.yourdomain.com;

    location / {
        proxy_pass http://localhost:3001;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
    }
}
```

#### Frontend (Static Files)

```bash
# 1. Build frontend
npm run build

# 2. Deploy to nginx
sudo cp -r dist/* /var/www/html/

# Or upload to S3, Netlify, Vercel, etc.
```

### Option 2: Cloud Platforms

#### Netlify (Frontend)

```bash
# Install Netlify CLI
npm install -g netlify-cli

# Deploy
npm run build
netlify deploy --prod --dir=dist
```

#### Vercel (Frontend)

```bash
# Install Vercel CLI
npm install -g vercel

# Deploy
vercel --prod
```

#### Heroku (Backend)

```bash
# Login to Heroku
heroku login

# Create app
heroku create ibm-bob-backend

# Set environment variables
heroku config:set WATSONX_API_KEY=your_key
heroku config:set WATSONX_PROJECT_ID=your_project_id

# Deploy
git subtree push --prefix backend heroku main
```

#### AWS (Full Stack)

```bash
# Backend: Elastic Beanstalk
eb init
eb create ibm-bob-backend
eb deploy

# Frontend: S3 + CloudFront
aws s3 sync dist/ s3://your-bucket-name
aws cloudfront create-invalidation --distribution-id YOUR_ID --paths "/*"
```

---

## 🖥️ Desktop App Distribution

### Windows

```bash
cd desktop
npm install
npm run build:win

# Output: dist/IBM Bob Setup 1.0.0.exe
# Distribute via website or Microsoft Store
```

### macOS

```bash
cd desktop
npm install
npm run build:mac

# Output: dist/IBM Bob-1.0.0.dmg
# Code sign and notarize for distribution
```

### Linux

```bash
cd desktop
npm install
npm run build:linux

# Output: dist/IBM Bob-1.0.0.AppImage
# Distribute via website or Snap Store
```

---

## ✅ Post-Deployment Verification

### 1. Health Checks

```bash
# Backend health
curl http://your-domain:3001/health

# Code generation health
curl http://your-domain:3001/api/code-generation/health

# Frontend
curl http://your-domain
```

### 2. Smoke Tests

- [ ] Landing page loads
- [ ] Can create new project
- [ ] Chat interface works
- [ ] Code generation works
- [ ] File export works
- [ ] No console errors

### 3. Performance Tests

```bash
# Run integration tests
powershell -ExecutionPolicy Bypass -File test-integration.ps1
```

---

## 🔒 Security Checklist

Before going live:

- [ ] Fix all security vulnerabilities: `npm audit fix --force`
- [ ] HTTPS enabled (use Let's Encrypt)
- [ ] Environment variables secured
- [ ] CORS configured correctly
- [ ] API keys not exposed in client code
- [ ] Database backed up
- [ ] Error logging configured
- [ ] Rate limiting enabled (if needed)

---

## 📊 Monitoring Setup

### PM2 Monitoring

```bash
# View logs
pm2 logs ibm-bob-backend

# Monitor resources
pm2 monit

# View status
pm2 status
```

### Log Files

```bash
# Backend logs
tail -f backend/logs/combined.log
tail -f backend/logs/error.log
```

### Health Monitoring

Set up a cron job or monitoring service to check:

```bash
*/5 * * * * curl -f http://your-domain:3001/health || echo "Backend down!"
```

---

## 🆘 Troubleshooting

### Backend won't start

```bash
# Check logs
cd backend
npm start

# Common issues:
# - Missing .env file → Copy from .env.example
# - Port already in use → Change PORT in .env
# - Database error → Check DATABASE_PATH in .env
```

### Frontend build fails

```bash
# Clear cache and rebuild
rm -rf node_modules dist
npm install
npm run build

# Check for TypeScript errors
npm run build 2>&1 | grep error
```

### Code generation not working

```bash
# Verify Watsonx credentials
curl -X POST http://localhost:3001/api/code-generation/health

# Check backend logs
tail -f backend/logs/error.log

# Common issues:
# - Invalid API key → Check WATSONX_API_KEY
# - Wrong project ID → Check WATSONX_PROJECT_ID
# - Network issues → Check firewall/proxy
```

### Desktop app won't build

```bash
cd desktop

# Install dependencies
npm install --save-dev electron electron-builder

# Try building again
npm run build:win  # or build:mac, build:linux

# Check for errors in console
```

---

## 🔄 Rollback Procedure

If something goes wrong:

```bash
# 1. Stop services
pm2 stop ibm-bob-backend

# 2. Restore from backup
cp backup/projects.db.backup backend/data/projects.db

# 3. Checkout previous version
git checkout <previous-stable-tag>

# 4. Reinstall dependencies
cd backend && npm ci --production && cd ..
npm ci

# 5. Rebuild
npm run build

# 6. Restart services
pm2 restart ibm-bob-backend
```

---

## 📚 Additional Resources

- **[PRE_DEPLOYMENT_REPORT.md](./PRE_DEPLOYMENT_REPORT.md)** - Detailed deployment status
- **[DEPLOYMENT_CHECKLIST.md](./DEPLOYMENT_CHECKLIST.md)** - Complete checklist
- **[INTEGRATION_TEST_GUIDE.md](./INTEGRATION_TEST_GUIDE.md)** - Testing guide
- **[DESKTOP_TESTING_GUIDE.md](./DESKTOP_TESTING_GUIDE.md)** - Desktop testing
- **[QUICKSTART_GUIDE.md](./QUICKSTART_GUIDE.md)** - User guide

---

## 🎯 Deployment Scenarios

### Scenario 1: Local Development

```bash
# Quick start for development
cd backend && npm start &
npm run dev
```

### Scenario 2: Staging Environment

```bash
# Use deployment script
powershell -ExecutionPolicy Bypass -File deploy.ps1 -Environment staging
```

### Scenario 3: Production Deployment

```bash
# Full production deployment with all checks
powershell -ExecutionPolicy Bypass -File deploy.ps1 -Environment production -FixVulnerabilities
```

### Scenario 4: Desktop App Only

```bash
# Build desktop app without web deployment
cd desktop
npm install
npm run build:win
```

---

## 💡 Pro Tips

1. **Use PM2 for production**: Automatic restarts, monitoring, and clustering
2. **Enable HTTPS**: Use Let's Encrypt for free SSL certificates
3. **Set up monitoring**: Use Sentry, DataDog, or similar for error tracking
4. **Automate backups**: Schedule daily database backups
5. **Use CI/CD**: Set up GitHub Actions or GitLab CI for automated deployments
6. **Monitor logs**: Set up log aggregation (ELK stack, Papertrail, etc.)
7. **Load testing**: Use Apache Bench or k6 to test under load
8. **CDN for frontend**: Use CloudFlare or AWS CloudFront for better performance

---

## 📞 Support

If you encounter issues:

1. Check the troubleshooting section above
2. Review the logs: `backend/logs/error.log`
3. Run the integration tests: `test-integration.ps1`
4. Check the documentation in the docs folder
5. Open an issue on GitHub

---

**Last Updated:** 2026-05-17
**Version:** 1.0.0
**Status:** ✅ Ready for Deployment

---

_Happy Deploying! 🚀_
