# 🧪 Integration Test Guide

Complete testing guide for verifying all implementations work together correctly.

## 📋 Prerequisites Checklist

- [ ] Node.js 18+ installed
- [ ] Backend dependencies installed (`cd backend && npm install`)
- [ ] Frontend dependencies installed (`npm install`)
- [ ] Desktop dependencies installed (`cd desktop && npm install`)
- [ ] Environment variables configured (`.env` files)
- [ ] Watsonx API credentials configured

## 🔧 Environment Setup

### 1. Backend Environment Variables

Create `backend/.env`:

```env
# Server Configuration
PORT=3001
NODE_ENV=development
FRONTEND_URL=http://localhost:5173

# Watsonx Configuration
WATSONX_API_KEY=your_api_key_here
WATSONX_PROJECT_ID=your_project_id_here
WATSONX_URL=https://us-south.ml.cloud.ibm.com

# Database
DATABASE_PATH=./data/projects.db
```

### 2. Frontend Environment Variables

Create `.env`:

```env
VITE_API_URL=http://localhost:3001
VITE_APP_NAME=IBM Bob
```

## 🧪 Test Scenarios

### Test 1: Backend API Health Check ✅

**Purpose:** Verify backend server starts and responds

```bash
# Terminal 1: Start backend
cd backend
npm start

# Terminal 2: Test health endpoint
curl http://localhost:3001/health
```

**Expected Response:**

```json
{
  "status": "ok",
  "message": "IBM Bob Backend API is running",
  "timestamp": "2026-05-17T04:00:00.000Z",
  "environment": "development"
}
```

**Status:** [ ] Pass [ ] Fail

---

### Test 2: Code Generation API Endpoints ✅

**Purpose:** Verify all code generation routes are accessible

#### 2.1 Health Check

```bash
curl http://localhost:3001/api/code-generation/health
```

**Expected Response:**

```json
{
  "success": true,
  "status": "operational",
  "services": {
    "watsonx": "configured",
    "parser": "available",
    "validator": "available",
    "exporter": "available"
  }
}
```

#### 2.2 Generate Code

```bash
curl -X POST http://localhost:3001/api/code-generation/generate \
  -H "Content-Type: application/json" \
  -d '{
    "projectData": {
      "name": "Test Todo App",
      "description": "A simple todo list application",
      "framework": "react",
      "features": ["add tasks", "delete tasks", "mark complete"]
    }
  }'
```

**Expected Response:**

```json
{
  "success": true,
  "files": [...],
  "validation": {
    "isValid": true,
    "qualityScore": 85,
    "issues": [],
    "suggestions": []
  },
  "metadata": {
    "fileCount": 3,
    "totalLines": 150,
    "languages": ["javascript", "css"]
  }
}
```

#### 2.3 Validate Code

```bash
curl -X POST http://localhost:3001/api/code-generation/validate \
  -H "Content-Type: application/json" \
  -d '{
    "files": [
      {
        "filename": "App.js",
        "content": "import React from \"react\";\n\nfunction App() {\n  return <div>Hello</div>;\n}\n\nexport default App;",
        "language": "javascript"
      }
    ]
  }'
```

**Status:** [ ] Pass [ ] Fail

---

### Test 3: Frontend Development Server ✅

**Purpose:** Verify frontend builds and runs

```bash
# Terminal 3: Start frontend
npm run dev
```

**Checks:**

- [ ] Server starts on http://localhost:5173
- [ ] No TypeScript errors
- [ ] No build errors
- [ ] Landing page loads

**Status:** [ ] Pass [ ] Fail

---

### Test 4: Desktop Service Integration ✅

**Purpose:** Verify desktop service works in web environment

#### 4.1 Test in Browser Console

Open browser console on http://localhost:5173 and run:

```javascript
// Import desktop service (if available in window)
const isDesktop = window.desktopService?.isDesktop();
console.log('Is Desktop:', isDesktop); // Should be false in browser

const platform = window.desktopService?.getPlatform();
console.log('Platform:', platform); // Should be 'web'
```

**Expected:**

- `isDesktop()` returns `false`
- `getPlatform()` returns `'web'`
- No errors in console

**Status:** [ ] Pass [ ] Fail

---

### Test 5: Chat Interface with Code Generation ✅

**Purpose:** Verify enhanced chat interface works

#### 5.1 Navigate to Chat

1. Open http://localhost:5173
2. Navigate to Chat interface
3. Verify UI loads without errors

#### 5.2 Test Code Generation Detection

Enter these prompts and verify detection:

**Should Trigger Code Generation:**

- "Create a todo list app"
- "Build a calculator"
- "Generate a login form"
- "Make a weather app"

**Should NOT Trigger:**

- "Hello, how are you?"
- "What can you do?"
- "Tell me about React"

#### 5.3 Test Code Generation Flow

1. Enter: "Create a simple counter app with React"
2. Verify:
   - [ ] Loading indicator appears
   - [ ] API request is made to `/api/code-generation/generate`
   - [ ] Generated files are displayed
   - [ ] File tabs are clickable
   - [ ] Code syntax highlighting works
   - [ ] Quality score is shown
   - [ ] Copy button works
   - [ ] Export button appears

**Status:** [ ] Pass [ ] Fail

---

### Test 6: Desktop App Functionality ✅

**Purpose:** Verify Electron desktop app works

#### 6.1 Start Desktop App

```bash
# Terminal 4: Start desktop app
cd desktop
npm run dev
```

**Checks:**

- [ ] Electron window opens
- [ ] Frontend loads inside Electron
- [ ] Window controls work (minimize, maximize, close)
- [ ] Menu bar appears (if configured)

#### 6.2 Test Desktop-Specific Features

In Electron app console:

```javascript
// Test desktop detection
console.log('Is Desktop:', window.electronAPI !== undefined);

// Test platform
console.log('Platform:', window.electronAPI?.platform);

// Test file operations (if implemented)
window.electronAPI?.selectDirectory?.().then((result) => {
  console.log('Selected directory:', result);
});
```

**Expected:**

- `electronAPI` is available
- Platform is detected (win32, darwin, or linux)
- File dialogs work

**Status:** [ ] Pass [ ] Fail

---

### Test 7: Code Generation API Service ✅

**Purpose:** Verify frontend API service works

#### 7.1 Test Service Methods

In browser console:

```javascript
// Import the service (adjust path as needed)
import { generateCode, isCodeGenerationRequest } from '/src/services/codeGenerationApi.ts';

// Test detection
console.log(isCodeGenerationRequest('Create a todo app')); // true
console.log(isCodeGenerationRequest('Hello')); // false

// Test generation (requires backend running)
generateCode({
  name: 'Test App',
  description: 'A test application',
  features: ['feature1', 'feature2'],
})
  .then((result) => {
    console.log('Generation result:', result);
  })
  .catch((error) => {
    console.error('Generation error:', error);
  });
```

**Status:** [ ] Pass [ ] Fail

---

### Test 8: Error Handling ✅

**Purpose:** Verify graceful error handling

#### 8.1 Backend Offline

1. Stop backend server
2. Try to generate code in frontend
3. Verify:
   - [ ] Error message is displayed
   - [ ] No console errors
   - [ ] UI remains functional

#### 8.2 Invalid Input

```bash
curl -X POST http://localhost:3001/api/code-generation/generate \
  -H "Content-Type: application/json" \
  -d '{}'
```

**Expected:**

```json
{
  "success": false,
  "error": "Project data is required"
}
```

#### 8.3 Watsonx Not Configured

1. Remove Watsonx credentials from `.env`
2. Restart backend
3. Try to generate code
4. Verify appropriate error message

**Status:** [ ] Pass [ ] Fail

---

### Test 9: File Export Functionality ✅

**Purpose:** Verify code export works

#### 9.1 Web Environment

1. Generate code in browser
2. Click "Export" or "Download" button
3. Verify:
   - [ ] ZIP file downloads
   - [ ] ZIP contains all generated files
   - [ ] File structure is correct

#### 9.2 Desktop Environment

1. Generate code in Electron app
2. Click "Export to File System"
3. Verify:
   - [ ] Directory picker opens
   - [ ] Files are saved to selected directory
   - [ ] Success notification appears

**Status:** [ ] Pass [ ] Fail

---

### Test 10: Performance Testing ✅

**Purpose:** Verify acceptable performance

#### 10.1 Code Generation Speed

- Generate code for a simple app
- Measure time from request to response
- **Target:** < 10 seconds

#### 10.2 UI Responsiveness

- Generate code while interacting with UI
- Verify UI remains responsive
- No freezing or blocking

#### 10.3 Memory Usage

- Monitor memory usage during code generation
- Check for memory leaks
- **Target:** < 500MB for frontend

**Status:** [ ] Pass [ ] Fail

---

## 🐛 Common Issues and Solutions

### Issue 1: Backend Won't Start

**Symptoms:** Port already in use, database errors

**Solutions:**

```bash
# Check if port 3001 is in use
netstat -ano | findstr :3001  # Windows
lsof -i :3001                 # Mac/Linux

# Kill process using port
taskkill /PID <PID> /F        # Windows
kill -9 <PID>                 # Mac/Linux

# Recreate database
cd backend
rm -rf data/projects.db
npm start
```

### Issue 2: Frontend Build Errors

**Symptoms:** TypeScript errors, module not found

**Solutions:**

```bash
# Clear cache and reinstall
rm -rf node_modules package-lock.json
npm install

# Clear Vite cache
rm -rf .vite
npm run dev
```

### Issue 3: Watsonx API Errors

**Symptoms:** 401 Unauthorized, API key invalid

**Solutions:**

1. Verify API key in `backend/.env`
2. Check Watsonx service status
3. Verify project ID is correct
4. Test API key with curl:

```bash
curl -X POST https://us-south.ml.cloud.ibm.com/ml/v1/text/generation \
  -H "Authorization: Bearer YOUR_API_KEY" \
  -H "Content-Type: application/json"
```

### Issue 4: Desktop App Won't Start

**Symptoms:** Electron errors, blank window

**Solutions:**

```bash
# Reinstall Electron
cd desktop
rm -rf node_modules
npm install

# Clear Electron cache
rm -rf ~/.electron  # Mac/Linux
rmdir /s %APPDATA%\electron  # Windows

# Run with debug
npm run dev -- --enable-logging
```

### Issue 5: CORS Errors

**Symptoms:** Network errors, blocked by CORS policy

**Solutions:**

1. Verify `FRONTEND_URL` in `backend/.env`
2. Check CORS configuration in `backend/server.js`
3. Ensure frontend is running on correct port

### Issue 6: Code Generation Not Working

**Symptoms:** No response, timeout errors

**Solutions:**

1. Check backend logs: `backend/logs/error.log`
2. Verify Watsonx credentials
3. Test with simpler prompts
4. Check network connectivity

---

## 📊 Test Results Summary

| Test                | Status | Notes |
| ------------------- | ------ | ----- |
| Backend Health      | [ ]    |       |
| Code Generation API | [ ]    |       |
| Frontend Dev Server | [ ]    |       |
| Desktop Service     | [ ]    |       |
| Chat Interface      | [ ]    |       |
| Desktop App         | [ ]    |       |
| API Service         | [ ]    |       |
| Error Handling      | [ ]    |       |
| File Export         | [ ]    |       |
| Performance         | [ ]    |       |

---

## ✅ Final Deployment Checklist

### Backend

- [ ] All dependencies installed
- [ ] Environment variables configured
- [ ] Database initialized
- [ ] Watsonx API tested
- [ ] All routes responding
- [ ] Error logging working
- [ ] CORS configured correctly

### Frontend

- [ ] All dependencies installed
- [ ] TypeScript compiles without errors
- [ ] All components render correctly
- [ ] API integration working
- [ ] Desktop service fallbacks working
- [ ] Build succeeds (`npm run build`)

### Desktop App

- [ ] Electron dependencies installed
- [ ] IPC handlers implemented
- [ ] Window state management working
- [ ] File operations tested
- [ ] Menu items functional
- [ ] Build succeeds (`npm run build`)

### Documentation

- [ ] README updated
- [ ] API documentation complete
- [ ] Testing guide reviewed
- [ ] Deployment guide created
- [ ] User guide updated

---

## 🚀 Quick Test Script

Run all basic tests at once:

```bash
#!/bin/bash

echo "🧪 Running Integration Tests..."

# Test 1: Backend Health
echo "Test 1: Backend Health Check"
curl -s http://localhost:3001/health | jq .

# Test 2: Code Generation Health
echo "Test 2: Code Generation Health"
curl -s http://localhost:3001/api/code-generation/health | jq .

# Test 3: API Root
echo "Test 3: API Root"
curl -s http://localhost:3001/api | jq .

# Test 4: Frontend
echo "Test 4: Frontend Health"
curl -s http://localhost:5173 | grep -q "IBM Bob" && echo "✅ Frontend OK" || echo "❌ Frontend Failed"

echo "✅ Basic tests complete!"
```

Save as `test-integration.sh` and run:

```bash
chmod +x test-integration.sh
./test-integration.sh
```

---

## 📝 Notes

- Always test in both web and desktop environments
- Check browser console for errors
- Monitor backend logs during testing
- Test with different project types and sizes
- Verify error messages are user-friendly
- Test on different operating systems if possible

---

**Last Updated:** 2026-05-17
**Version:** 1.0.0
**Status:** Ready for Testing
