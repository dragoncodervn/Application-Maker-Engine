# 🧪 Localhost Testing Guide

**Quick guide to test IBM Bob on your local machine**

---

## 🚀 Quick Start (3 Steps)

### Step 1: Configure Environment Variables

```bash
# Backend configuration
cd backend
cp .env.example .env
```

**Edit `backend/.env` and add your credentials:**

```env
PORT=3001
NODE_ENV=development
WATSONX_API_KEY=your_api_key_here
WATSONX_PROJECT_ID=your_project_id_here
WATSONX_URL=https://us-south.ml.cloud.ibm.com
DATABASE_PATH=./data/projects.db
FRONTEND_URL=http://localhost:5173
```

```bash
# Frontend configuration
cd ..
cp .env.example .env
```

**Edit `.env`:**

```env
VITE_API_BASE_URL=http://localhost:3001
VITE_WATSONX_API_KEY=your_api_key_here
VITE_WATSONX_PROJECT_ID=your_project_id_here
```

### Step 2: Install Dependencies

```bash
# Install frontend dependencies
npm install

# Install backend dependencies
cd backend
npm install
cd ..
```

### Step 3: Start the Servers

**Terminal 1 - Backend:**

```bash
cd backend
npm start
```

You should see:

```
🚀 Server running on port 3001
📊 Environment: development
✅ Database connected
```

**Terminal 2 - Frontend:**

```bash
npm run dev
```

You should see:

```
VITE v8.0.13  ready in XXX ms

➜  Local:   http://localhost:5173/
➜  Network: use --host to expose
```

**Open your browser:** http://localhost:5173

---

## ✅ Testing Checklist

### 1. Backend Health Check

Open a new terminal and run:

```bash
# Test backend health
curl http://localhost:3001/health

# Expected response:
# {"status":"ok","timestamp":"..."}

# Test code generation health
curl http://localhost:3001/api/code-generation/health

# Expected response:
# {"status":"healthy","watsonx":"connected","timestamp":"..."}
```

### 2. Frontend Testing

Open http://localhost:5173 and verify:

- [ ] Landing page loads without errors
- [ ] Navigation works (Home, Workspace, Sandbox)
- [ ] No console errors (press F12 to check)
- [ ] Styles are applied correctly
- [ ] Images/icons load properly

### 3. Create a New Project

1. Click "Get Started" or "New Project"
2. Enter project details:
   - Name: "Test Project"
   - Description: "Testing the application"
3. Click "Create Project"
4. Verify project is created successfully

### 4. Test Chat Interface

1. Navigate to the chat/workspace
2. Type a message: "Hello, can you help me?"
3. Verify:
   - [ ] Message appears in chat
   - [ ] Loading indicator shows
   - [ ] AI response appears
   - [ ] No errors in console

### 5. Test Code Generation

Type in chat:

```
Create a simple React counter component
```

Verify:

- [ ] System detects it as code generation request
- [ ] Loading indicator shows
- [ ] Generated code appears
- [ ] Files are displayed with syntax highlighting
- [ ] Quality score is shown
- [ ] Copy button works
- [ ] Export/Download button works

### 6. Test Sandbox/Preview

1. Navigate to Sandbox page
2. Verify:
   - [ ] Preview panel loads
   - [ ] Code editor works
   - [ ] Console tab shows logs
   - [ ] Review panel displays correctly

### 7. Test Desktop Features (if applicable)

If running the desktop app:

```bash
cd desktop
npm install
npm run dev
```

Test:

- [ ] App window opens
- [ ] File operations work
- [ ] Window controls work (minimize, maximize, close)
- [ ] System notifications work

---

## 🐛 Common Issues & Solutions

### Issue 1: Backend won't start

**Error:** `Port 3001 is already in use`

**Solution:**

```bash
# Windows
netstat -ano | findstr :3001
taskkill /PID <PID> /F

# macOS/Linux
lsof -ti:3001 | xargs kill -9

# Or change port in backend/.env
PORT=3002
```

### Issue 2: Frontend can't connect to backend

**Error:** `Network Error` or `CORS error`

**Solution:**

1. Verify backend is running: `curl http://localhost:3001/health`
2. Check VITE_API_BASE_URL in `.env`
3. Verify CORS settings in `backend/server.js`

### Issue 3: Watsonx API errors

**Error:** `401 Unauthorized` or `Invalid API key`

**Solution:**

1. Verify your API key in `backend/.env`
2. Check project ID is correct
3. Test credentials:

```bash
curl -X POST http://localhost:3001/api/code-generation/health
```

### Issue 4: Database errors

**Error:** `SQLITE_CANTOPEN` or database errors

**Solution:**

```bash
# Create data directory
cd backend
mkdir -p data

# Database will be created automatically on first run
npm start
```

### Issue 5: Module not found errors

**Error:** `Cannot find module 'xyz'`

**Solution:**

```bash
# Clear and reinstall
rm -rf node_modules package-lock.json
npm install

# Backend
cd backend
rm -rf node_modules package-lock.json
npm install
```

---

## 🔍 Detailed Testing Scenarios

### Scenario 1: Full Code Generation Flow

1. Start both servers
2. Open http://localhost:5173
3. Navigate to workspace/chat
4. Type: "Create a todo list app with React and TypeScript"
5. Wait for generation (may take 10-30 seconds)
6. Verify:
   - Multiple files generated
   - Code is properly formatted
   - Quality score displayed
   - Validation results shown
7. Click "Copy Code" - verify clipboard
8. Click "Export" - verify download/save

### Scenario 2: Error Handling

1. Stop the backend server
2. Try to send a chat message
3. Verify:
   - Error message displays
   - User is notified
   - App doesn't crash
4. Restart backend
5. Try again - should work

### Scenario 3: Desktop Integration

1. Start desktop app: `cd desktop && npm run dev`
2. Test file operations:
   - Create a project
   - Generate code
   - Export to file system
   - Verify files are saved
3. Test window operations:
   - Minimize
   - Maximize
   - Restore
   - Close

---

## 📊 Performance Testing

### Load Testing

```bash
# Install Apache Bench (if not installed)
# Windows: Download from Apache website
# macOS: brew install httpd
# Linux: sudo apt-get install apache2-utils

# Test backend endpoint
ab -n 100 -c 10 http://localhost:3001/health

# Expected: < 100ms average response time
```

### Memory Testing

1. Open browser DevTools (F12)
2. Go to Performance tab
3. Record while using the app
4. Check for memory leaks
5. Verify memory usage stays stable

---

## 🔧 Development Tools

### Browser DevTools

**Chrome/Edge:**

- F12 to open DevTools
- Console tab: Check for errors
- Network tab: Monitor API calls
- Application tab: Check localStorage

### Backend Logs

```bash
# View real-time logs
cd backend
tail -f logs/combined.log

# View error logs only
tail -f logs/error.log
```

### Database Inspection

```bash
# Install SQLite browser
# Windows: Download DB Browser for SQLite
# macOS: brew install --cask db-browser-for-sqlite
# Linux: sudo apt-get install sqlitebrowser

# Open database
cd backend/data
sqlitebrowser projects.db
```

---

## 📝 Test Results Template

Use this template to document your testing:

```markdown
# Test Results - [Date]

## Environment

- OS: Windows 11 / macOS / Linux
- Node.js: v18.x.x
- Browser: Chrome 120.x

## Backend Tests

- [ ] Health check: PASS/FAIL
- [ ] Code generation health: PASS/FAIL
- [ ] Database connection: PASS/FAIL
- [ ] API endpoints: PASS/FAIL

## Frontend Tests

- [ ] Landing page: PASS/FAIL
- [ ] Navigation: PASS/FAIL
- [ ] Chat interface: PASS/FAIL
- [ ] Code generation: PASS/FAIL
- [ ] File export: PASS/FAIL

## Issues Found

1. [Issue description]
   - Severity: High/Medium/Low
   - Steps to reproduce: ...
   - Expected: ...
   - Actual: ...

## Performance

- Page load time: X seconds
- API response time: X ms
- Code generation time: X seconds

## Notes

[Any additional observations]
```

---

## 🎯 Next Steps After Testing

Once testing is complete:

1. **If all tests pass:**
   - Document any configuration changes
   - Proceed with deployment
   - Use `deploy.ps1` script

2. **If issues found:**
   - Document issues in test results
   - Fix critical issues first
   - Re-test after fixes
   - Update documentation

3. **Before production:**
   - Run security audit: `npm audit`
   - Fix vulnerabilities: `npm audit fix --force`
   - Run integration tests: `test-integration.ps1`
   - Review deployment checklist

---

## 📞 Need Help?

- Check console logs (F12 in browser)
- Check backend logs: `backend/logs/error.log`
- Review documentation: `QUICKSTART_GUIDE.md`
- Check deployment guide: `QUICK_DEPLOY.md`

---

**Happy Testing! 🧪**

_Last Updated: 2026-05-17_
