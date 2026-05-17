# 🚀 Deployment Checklist

Complete checklist for deploying IBM Bob with all new features.

## 📦 Pre-Deployment Verification

### ✅ Code Quality

- [ ] All TypeScript files compile without errors
- [ ] No ESLint warnings or errors
- [ ] All tests pass (if implemented)
- [ ] Code follows project conventions
- [ ] No console.log statements in production code
- [ ] All TODO comments addressed or documented

### ✅ Dependencies

- [ ] All package.json dependencies are up to date
- [ ] No security vulnerabilities (`npm audit`)
- [ ] Lock files are committed (package-lock.json)
- [ ] Desktop dependencies installed (`cd desktop && npm install`)

### ✅ Environment Configuration

- [ ] `.env.example` files are up to date
- [ ] All required environment variables documented
- [ ] Sensitive data not committed to git
- [ ] Production environment variables configured

### ✅ Backend Verification

- [ ] Database schema is up to date
- [ ] All API routes are registered
- [ ] Error handling is comprehensive
- [ ] Logging is configured correctly
- [ ] CORS settings are correct for production
- [ ] Rate limiting configured (if needed)
- [ ] API documentation is complete

### ✅ Frontend Verification

- [ ] All components render without errors
- [ ] TypeScript types are complete
- [ ] API integration works correctly
- [ ] Desktop service fallbacks work in web
- [ ] Build succeeds (`npm run build`)
- [ ] Production build is optimized
- [ ] Assets are properly bundled

### ✅ Desktop App Verification

- [ ] Electron app builds successfully
- [ ] IPC handlers are implemented
- [ ] File operations work correctly
- [ ] Window state management works
- [ ] Menu items are functional
- [ ] Auto-updater configured (if needed)
- [ ] Code signing configured (for distribution)

## 🔧 Configuration Steps

### 1. Backend Configuration

#### Environment Variables (`backend/.env`)

```env
# Server
PORT=3001
NODE_ENV=production
FRONTEND_URL=https://your-domain.com

# Watsonx AI
WATSONX_API_KEY=your_production_api_key
WATSONX_PROJECT_ID=your_project_id
WATSONX_URL=https://us-south.ml.cloud.ibm.com

# Database
DATABASE_PATH=./data/projects.db

# Logging
LOG_LEVEL=info
LOG_FILE=./logs/combined.log
ERROR_LOG_FILE=./logs/error.log

# Security
JWT_SECRET=your_secure_jwt_secret
SESSION_SECRET=your_secure_session_secret
```

#### Database Setup

```bash
cd backend
npm run db:migrate  # If migrations exist
npm run db:seed     # If seed data exists
```

### 2. Frontend Configuration

#### Environment Variables (`.env.production`)

```env
VITE_API_URL=https://api.your-domain.com
VITE_APP_NAME=IBM Bob
VITE_APP_VERSION=1.0.0
VITE_ENABLE_ANALYTICS=true
```

#### Build Configuration

```bash
npm run build
# Output will be in dist/
```

### 3. Desktop App Configuration

#### Package Configuration (`desktop/package.json`)

```json
{
  "name": "ibm-bob-desktop",
  "version": "1.0.0",
  "description": "IBM Bob Desktop Application",
  "main": "main.js",
  "build": {
    "appId": "com.ibm.bob",
    "productName": "IBM Bob",
    "directories": {
      "output": "dist"
    },
    "files": ["main.js", "preload.js", "ipcHandlers.js", "windowState.js"],
    "win": {
      "target": "nsis",
      "icon": "assets/icon.ico"
    },
    "mac": {
      "target": "dmg",
      "icon": "assets/icon.icns"
    },
    "linux": {
      "target": "AppImage",
      "icon": "assets/icon.png"
    }
  }
}
```

## 🧪 Pre-Deployment Testing

### Backend Tests

```bash
cd backend

# Start server
npm start

# Run integration tests
cd ..
powershell -ExecutionPolicy Bypass -File test-integration.ps1

# Check logs
tail -f backend/logs/combined.log
```

### Frontend Tests

```bash
# Development build
npm run dev

# Production build
npm run build
npm run preview

# Check for errors in browser console
```

### Desktop App Tests

```bash
cd desktop

# Development mode
npm run dev

# Production build
npm run build

# Test the built app
npm run start
```

## 📋 Deployment Steps

### Option 1: Web Deployment

#### Backend Deployment (Node.js Server)

```bash
# 1. Build and prepare
cd backend
npm ci --production
npm run build  # If build step exists

# 2. Set environment variables on server
export NODE_ENV=production
export PORT=3001
# ... other variables

# 3. Start with PM2 (recommended)
pm2 start server.js --name ibm-bob-backend
pm2 save
pm2 startup

# 4. Configure reverse proxy (nginx example)
# /etc/nginx/sites-available/ibm-bob
server {
    listen 80;
    server_name api.your-domain.com;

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

#### Frontend Deployment (Static Files)

```bash
# 1. Build
npm run build

# 2. Deploy to static hosting
# Option A: Netlify
netlify deploy --prod --dir=dist

# Option B: Vercel
vercel --prod

# Option C: AWS S3 + CloudFront
aws s3 sync dist/ s3://your-bucket-name
aws cloudfront create-invalidation --distribution-id YOUR_DIST_ID --paths "/*"

# Option D: Traditional server (nginx)
# Copy dist/ contents to /var/www/html/
sudo cp -r dist/* /var/www/html/
```

### Option 2: Desktop App Distribution

#### Windows

```bash
cd desktop

# Build installer
npm run build:win

# Output: dist/IBM Bob Setup 1.0.0.exe
# Distribute via website or Microsoft Store
```

#### macOS

```bash
cd desktop

# Build DMG
npm run build:mac

# Output: dist/IBM Bob-1.0.0.dmg
# Code sign and notarize for distribution
# Distribute via website or Mac App Store
```

#### Linux

```bash
cd desktop

# Build AppImage
npm run build:linux

# Output: dist/IBM Bob-1.0.0.AppImage
# Distribute via website or Snap Store
```

## 🔒 Security Checklist

### Backend Security

- [ ] API keys stored in environment variables
- [ ] Database credentials secured
- [ ] HTTPS enabled in production
- [ ] CORS configured correctly
- [ ] Input validation on all endpoints
- [ ] SQL injection prevention
- [ ] XSS protection enabled
- [ ] Rate limiting configured
- [ ] Authentication implemented (if needed)
- [ ] Authorization checks in place

### Frontend Security

- [ ] No sensitive data in client code
- [ ] API keys not exposed
- [ ] Content Security Policy configured
- [ ] XSS protection enabled
- [ ] HTTPS enforced
- [ ] Secure cookies (if used)

### Desktop App Security

- [ ] Code signing certificate obtained
- [ ] Auto-update uses HTTPS
- [ ] IPC communication validated
- [ ] File system access restricted
- [ ] User data encrypted (if needed)

## 📊 Monitoring Setup

### Backend Monitoring

```bash
# PM2 monitoring
pm2 monit

# Log monitoring
tail -f backend/logs/error.log

# Health check endpoint
curl https://api.your-domain.com/health
```

### Error Tracking

- [ ] Sentry or similar error tracking configured
- [ ] Error notifications set up
- [ ] Log aggregation configured (e.g., ELK stack)

### Performance Monitoring

- [ ] Application performance monitoring (APM) configured
- [ ] Database query performance monitored
- [ ] API response times tracked

## 🔄 Post-Deployment Verification

### Smoke Tests

```bash
# 1. Backend health
curl https://api.your-domain.com/health

# 2. Code generation health
curl https://api.your-domain.com/api/code-generation/health

# 3. Frontend loads
curl https://your-domain.com

# 4. Desktop app launches
# Open the installed desktop app
```

### Functional Tests

- [ ] User can access landing page
- [ ] User can create a new project
- [ ] Chat interface works
- [ ] Code generation works
- [ ] File export works
- [ ] Desktop app file operations work
- [ ] All navigation works
- [ ] Error messages display correctly

### Performance Tests

- [ ] Page load time < 3 seconds
- [ ] API response time < 2 seconds
- [ ] Code generation completes < 30 seconds
- [ ] No memory leaks detected
- [ ] Desktop app launches < 5 seconds

## 📝 Documentation Updates

### User Documentation

- [ ] README.md updated with deployment info
- [ ] User guide created/updated
- [ ] API documentation published
- [ ] Desktop app usage guide created
- [ ] Troubleshooting guide updated

### Developer Documentation

- [ ] Architecture documentation updated
- [ ] API endpoints documented
- [ ] Database schema documented
- [ ] Deployment process documented
- [ ] Contributing guidelines updated

## 🎯 Rollback Plan

### If Issues Occur

1. **Identify the issue**
   - Check error logs
   - Review monitoring dashboards
   - Check user reports

2. **Quick fixes**
   - Restart services: `pm2 restart ibm-bob-backend`
   - Clear caches
   - Check environment variables

3. **Rollback if needed**

   ```bash
   # Backend rollback
   cd backend
   git checkout previous-stable-tag
   pm2 restart ibm-bob-backend

   # Frontend rollback
   # Redeploy previous version from git
   git checkout previous-stable-tag
   npm run build
   # Deploy dist/ folder
   ```

4. **Database rollback**
   ```bash
   # Restore from backup
   cp backup/projects.db.backup data/projects.db
   ```

## ✅ Final Checklist

### Before Going Live

- [ ] All tests pass
- [ ] Code reviewed and approved
- [ ] Documentation complete
- [ ] Backups configured
- [ ] Monitoring set up
- [ ] Error tracking configured
- [ ] SSL certificates installed
- [ ] DNS configured correctly
- [ ] CDN configured (if used)
- [ ] Team notified of deployment

### After Going Live

- [ ] Verify all services running
- [ ] Check error logs
- [ ] Monitor performance
- [ ] Test critical user flows
- [ ] Verify analytics working
- [ ] Update status page
- [ ] Announce to users
- [ ] Monitor for 24 hours

## 🆘 Support Contacts

### Technical Issues

- Backend: [backend-team@example.com]
- Frontend: [frontend-team@example.com]
- DevOps: [devops-team@example.com]

### Emergency Contacts

- On-call engineer: [phone]
- Team lead: [phone]
- Manager: [phone]

## 📅 Maintenance Schedule

### Regular Maintenance

- **Daily**: Check error logs, monitor performance
- **Weekly**: Review analytics, check for updates
- **Monthly**: Security updates, dependency updates
- **Quarterly**: Performance optimization, feature review

### Backup Schedule

- **Database**: Daily at 2 AM UTC
- **Code**: Continuous (Git)
- **Logs**: Weekly rotation
- **User data**: Daily incremental, weekly full

---

**Deployment Date:** ******\_******
**Deployed By:** ******\_******
**Version:** 1.0.0
**Status:** ⬜ Ready ⬜ In Progress ⬜ Complete ⬜ Rolled Back

---

## 📚 Additional Resources

- [Integration Test Guide](./INTEGRATION_TEST_GUIDE.md)
- [Desktop Testing Guide](./DESKTOP_TESTING_GUIDE.md)
- [Quick Start Guide](./QUICKSTART_GUIDE.md)
- [Implementation Roadmap](./IBM_BOB_IMPLEMENTATION_ROADMAP.md)

---

**Last Updated:** 2026-05-17
**Version:** 1.0.0
