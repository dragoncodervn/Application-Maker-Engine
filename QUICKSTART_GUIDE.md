# IBM Bob App Engine - Quick Start Guide

**Get up and running in 30 minutes** ⚡

This guide will help you set up your development environment and start contributing to the IBM Bob App Engine project quickly.

---

## 📋 Table of Contents

1. [Prerequisites](#prerequisites)
2. [30-Minute Setup](#30-minute-setup)
3. [Project Structure](#project-structure)
4. [Configuration](#configuration)
5. [Development Workflow](#development-workflow)
6. [Task Checklists](#task-checklists)
7. [Testing Commands](#testing-commands)
8. [Troubleshooting](#troubleshooting)
9. [Key Resources](#key-resources)

---

## ✅ Prerequisites

Before you begin, ensure you have the following installed:

### Required Software

| Software    | Version | Check Command    | Download                                               |
| ----------- | ------- | ---------------- | ------------------------------------------------------ |
| **Node.js** | 18.0.0+ | `node --version` | [nodejs.org](https://nodejs.org)                       |
| **npm**     | 9.0.0+  | `npm --version`  | Included with Node.js                                  |
| **Git**     | Latest  | `git --version`  | [git-scm.com](https://git-scm.com)                     |
| **VS Code** | Latest  | -                | [code.visualstudio.com](https://code.visualstudio.com) |

### Optional but Recommended

- **Postman** or **Insomnia** - API testing
- **DB Browser for SQLite** - Database inspection
- **Windows Terminal** - Better terminal experience

### IBM Cloud Account

You'll need an IBM Cloud account with watsonx.ai access:

1. Go to [IBM Cloud](https://cloud.ibm.com)
2. Sign up or log in
3. Navigate to watsonx.ai
4. Create a project and obtain API credentials

---

## ⚡ 30-Minute Setup

### Step 1: Clone and Install Frontend (5 minutes)

```bash
# Clone the repository
git clone <repository-url>
cd TheAIAgentForAPPMaker

# Install frontend dependencies
npm install

# Copy environment template
cp .env.example .env

# Edit .env with your credentials (use your favorite editor)
code .env
```

**Edit `.env` file**:

```env
VITE_API_BASE_URL=http://localhost:3001
VITE_WATSONX_API_KEY=your_api_key_here
VITE_WATSONX_PROJECT_ID=your_project_id_here
```

**Test frontend**:

```bash
npm run dev
# Should open at http://localhost:5173
```

✅ **Checkpoint**: Frontend should load with canvas and chat interface

---

### Step 2: Set Up Backend (10 minutes)

```bash
# Create backend directory
mkdir backend
cd backend

# Initialize Node.js project
npm init -y

# Install dependencies
npm install express cors dotenv sqlite3 body-parser
npm install --save-dev nodemon

# Install IBM watsonx.ai SDK
npm install @ibm-cloud/watsonx-ai
```

**Create `backend/.env`**:

```env
PORT=3001
NODE_ENV=development
FRONTEND_URL=http://localhost:5173
WATSONX_API_KEY=your_api_key_here
WATSONX_PROJECT_ID=your_project_id_here
WATSONX_URL=https://us-south.ml.cloud.ibm.com
DATABASE_PATH=./data/projects.db
```

**Create `backend/package.json` scripts**:

```json
{
  "scripts": {
    "start": "node src/server.js",
    "dev": "nodemon src/server.js"
  }
}
```

**Create basic server** (`backend/src/server.js`):

```javascript
const express = require('express');
const cors = require('cors');
require('dotenv').config();

const app = express();
const PORT = process.env.PORT || 3001;

// Middleware
app.use(cors({ origin: process.env.FRONTEND_URL }));
app.use(express.json());

// Health check
app.get('/health', (req, res) => {
  res.json({ status: 'ok', timestamp: new Date().toISOString() });
});

// Start server
app.listen(PORT, () => {
  console.log(`🚀 Backend server running on http://localhost:${PORT}`);
});
```

**Test backend**:

```bash
npm run dev
# Should show: 🚀 Backend server running on http://localhost:3001
```

✅ **Checkpoint**: Backend should respond to http://localhost:3001/health

---

### Step 3: Set Up Desktop (10 minutes)

```bash
# From project root
mkdir desktop
cd desktop

# Initialize Electron project
npm init -y

# Install Electron
npm install electron electron-builder

# Install development dependencies
npm install --save-dev electron-reload
```

**Create `desktop/package.json` scripts**:

```json
{
  "main": "main.js",
  "scripts": {
    "start": "electron .",
    "dev": "electron . --dev",
    "build": "electron-builder"
  }
}
```

**Create `desktop/main.js`**:

```javascript
const { app, BrowserWindow } = require('electron');
const path = require('path');

let mainWindow;

function createWindow() {
  mainWindow = new BrowserWindow({
    width: 1280,
    height: 800,
    webPreferences: {
      nodeIntegration: false,
      contextIsolation: true,
      preload: path.join(__dirname, 'preload.js'),
    },
  });

  // Load frontend (dev mode)
  const isDev = process.argv.includes('--dev');
  const startUrl = isDev
    ? 'http://localhost:5173'
    : `file://${path.join(__dirname, '../dist/index.html')}`;

  mainWindow.loadURL(startUrl);

  if (isDev) {
    mainWindow.webContents.openDevTools();
  }
}

app.whenReady().then(createWindow);

app.on('window-all-closed', () => {
  if (process.platform !== 'darwin') {
    app.quit();
  }
});
```

**Create `desktop/preload.js`**:

```javascript
const { contextBridge } = require('electron');

contextBridge.exposeInMainWorld('electronAPI', {
  platform: process.platform,
  version: process.versions.electron,
});
```

**Test desktop app**:

```bash
npm run dev
# Should open desktop window with frontend
```

✅ **Checkpoint**: Desktop app should open and load frontend

---

### Step 4: Verify Setup (5 minutes)

**Open 3 terminals and run**:

**Terminal 1 - Frontend**:

```bash
cd TheAIAgentForAPPMaker
npm run dev
```

**Terminal 2 - Backend**:

```bash
cd TheAIAgentForAPPMaker/backend
npm run dev
```

**Terminal 3 - Desktop**:

```bash
cd TheAIAgentForAPPMaker/desktop
npm run dev
```

**Verify**:

- ✅ Frontend loads at http://localhost:5173
- ✅ Backend responds at http://localhost:3001/health
- ✅ Desktop app opens and displays frontend
- ✅ No console errors

🎉 **Setup Complete!** You're ready to start developing!

---

## 📁 Project Structure

```
TheAIAgentForAPPMaker/
├── src/                          # Frontend source (React + TypeScript)
│   ├── components/               # React components
│   │   ├── Canvas/              # ✅ Canvas with sticky notes
│   │   ├── Chat/                # ✅ Chat interface
│   │   ├── Sandbox/             # ✅ Code preview
│   │   ├── Landing/             # ✅ Landing page
│   │   └── Workspace/           # ✅ Workspace page
│   ├── store/                   # ✅ Zustand state management
│   ├── services/                # ✅ API services
│   ├── types/                   # ✅ TypeScript types
│   ├── hooks/                   # ✅ Custom React hooks
│   └── styles/                  # ✅ Global styles
│
├── backend/                     # 🔄 Backend (Node.js + Express)
│   ├── src/
│   │   ├── routes/             # API routes
│   │   ├── controllers/        # Request handlers
│   │   ├── services/           # Business logic
│   │   ├── models/             # Data models
│   │   ├── middleware/         # Express middleware
│   │   └── utils/              # Utility functions
│   ├── data/                   # SQLite database
│   └── .env                    # Backend environment variables
│
├── desktop/                     # 🔄 Desktop app (Electron)
│   ├── main.js                 # Main process
│   ├── preload.js              # Preload script
│   ├── ipc-handlers.js         # IPC handlers
│   └── assets/                 # App icons and resources
│
├── TASKS/                       # 📋 Task definitions
│   ├── TASKS_BACKEND.md        # Backend tasks (20 tasks)
│   ├── TASKS_AI.md             # AI tasks (12 tasks)
│   ├── TASKS_DESKTOP.md        # Desktop tasks (17 tasks)
│   └── TASKS_QA.md             # QA tasks (13 tasks)
│
├── docs/                        # 📚 Documentation
│   ├── IBM_BOB_IMPLEMENTATION_ROADMAP.md
│   ├── QUICKSTART_GUIDE.md
│   └── IMPLEMENTATION_PRIORITIES.md
│
├── .env                         # Frontend environment variables
├── package.json                 # Frontend dependencies
├── vite.config.ts              # Vite configuration
└── tsconfig.json               # TypeScript configuration

Legend:
✅ Complete
🔄 To Build
📋 Reference
📚 Documentation
```

---

## ⚙️ Configuration

### Frontend Configuration (`.env`)

```env
# API Configuration
VITE_API_BASE_URL=http://localhost:3001

# IBM watsonx.ai Configuration
VITE_WATSONX_API_KEY=your_api_key_here
VITE_WATSONX_PROJECT_ID=your_project_id_here
VITE_WATSONX_URL=https://us-south.ml.cloud.ibm.com

# Feature Flags (optional)
VITE_ENABLE_MOCK_API=false
VITE_ENABLE_DEBUG=true
```

### Backend Configuration (`backend/.env`)

```env
# Server Configuration
PORT=3001
NODE_ENV=development
FRONTEND_URL=http://localhost:5173

# IBM watsonx.ai Configuration
WATSONX_API_KEY=your_api_key_here
WATSONX_PROJECT_ID=your_project_id_here
WATSONX_URL=https://us-south.ml.cloud.ibm.com
WATSONX_VERSION=2024-05-31

# Database Configuration
DATABASE_PATH=./data/projects.db

# Logging
LOG_LEVEL=debug

# Security
API_KEY=your_secure_api_key_here
RATE_LIMIT_WINDOW=15
RATE_LIMIT_MAX_REQUESTS=100
```

### Desktop Configuration (`desktop/electron-builder.yml`)

```yaml
appId: com.ibm.bob-app-engine
productName: IBM Bob App Engine
directories:
  output: dist
  buildResources: assets
win:
  target:
    - nsis
  icon: assets/icon.ico
mac:
  target:
    - dmg
  icon: assets/icon.icns
linux:
  target:
    - AppImage
  icon: assets/icon.png
```

---

## 🔄 Development Workflow

### Daily Workflow

```mermaid
graph LR
    A[Pull Latest] --> B[Check Tasks]
    B --> C[Start Dev Servers]
    C --> D[Implement Feature]
    D --> E[Test Locally]
    E --> F[Commit Changes]
    F --> G[Push & PR]
```

### 1. Start Your Day

```bash
# Pull latest changes
git pull origin main

# Check your assigned tasks
# See TASKS/TASKS_*.md for your role

# Start all dev servers (3 terminals)
npm run dev              # Terminal 1: Frontend
cd backend && npm run dev    # Terminal 2: Backend
cd desktop && npm run dev    # Terminal 3: Desktop
```

### 2. Development Process

**For Backend Developers (Developer 2, 4)**:

```bash
# Create new feature branch
git checkout -b feature/be-001-project-api

# Implement task (see TASKS/TASKS_BACKEND.md)
# Example: TASK-BE-003 - REST API Endpoints

# Test with Postman/Insomnia
# POST http://localhost:3001/api/projects

# Run tests (when available)
npm test

# Commit with task reference
git commit -m "feat(backend): implement project API endpoints (BE-003)"
```

**For Desktop Developers (Developer 3)**:

```bash
# Create feature branch
git checkout -b feature/dt-002-window-management

# Implement task (see TASKS/TASKS_DESKTOP.md)
# Example: TASK-DT-002 - Window Management

# Test desktop app
npm run dev

# Test packaging
npm run build

# Commit
git commit -m "feat(desktop): implement window management (DT-002)"
```

**For QA (Developer 4)**:

```bash
# Create test branch
git checkout -b test/qa-003-frontend-testing

# Follow test plan (see TASKS/TASKS_QA.md)
# Example: TASK-QA-003 - Frontend Component Testing

# Document issues in GitHub Issues

# Update test results
# See docs/TEST_RESULTS.md

# Commit
git commit -m "test(qa): complete frontend component testing (QA-003)"
```

### 3. Testing Your Changes

**Frontend Testing**:

```bash
# Run dev server
npm run dev

# Test in browser
# - Open http://localhost:5173
# - Test your feature
# - Check console for errors

# Run linter
npm run lint

# Format code
npm run format
```

**Backend Testing**:

```bash
# Test health endpoint
curl http://localhost:3001/health

# Test API with Postman
# Import collection from docs/postman/

# Check logs
tail -f backend/logs/app.log
```

**Desktop Testing**:

```bash
# Run in dev mode
npm run dev

# Test IPC communication
# Open DevTools in Electron window

# Test packaging
npm run build

# Test installer
# Run the generated .exe
```

### 4. Commit and Push

```bash
# Stage changes
git add .

# Commit with conventional commit format
git commit -m "type(scope): description (TASK-ID)"

# Examples:
# feat(backend): add project API endpoints (BE-003)
# fix(desktop): resolve window state persistence (DT-002)
# test(qa): add frontend component tests (QA-003)
# docs: update API documentation

# Push to remote
git push origin feature/your-branch-name

# Create Pull Request on GitHub
```

---

## ✅ Task Checklists

### Phase 1: Setup & Core (Hours 0-16)

#### Backend Developer Checklist

- [ ] **BE-001**: Backend setup complete
  - [ ] Express server running
  - [ ] Environment variables configured
  - [ ] Health check endpoint working
- [ ] **BE-002**: Database setup complete
  - [ ] SQLite database created
  - [ ] Schema initialized
  - [ ] Seed data loaded
- [ ] **BE-003**: Project API endpoints working
  - [ ] POST /api/projects
  - [ ] GET /api/projects/:id
  - [ ] PUT /api/projects/:id
  - [ ] DELETE /api/projects/:id
- [ ] **BE-004**: watsonx.ai integration working
  - [ ] SDK installed
  - [ ] API connection tested
  - [ ] Basic prompts working

#### AI Developer Checklist

- [ ] **AI-001**: watsonx.ai account setup
  - [ ] IBM Cloud account active
  - [ ] API credentials obtained
  - [ ] Connection tested
- [ ] **AI-002**: Models selected
  - [ ] Conversation model tested
  - [ ] Code generation model tested
  - [ ] Parameters configured
- [ ] **AI-003**: Bob's personality defined
  - [ ] System prompts created
  - [ ] Personality traits documented
  - [ ] Test responses reviewed

#### Desktop Developer Checklist

- [ ] **DT-001**: Technology decision made
  - [ ] Electron chosen
  - [ ] Development environment setup
  - [ ] Basic window opens
- [ ] **DT-002**: Window management working
  - [ ] Window opens with correct size
  - [ ] Window state persists
  - [ ] Window controls work
- [ ] **DT-003**: Webview integration complete
  - [ ] Frontend loads in desktop
  - [ ] Dev/production URLs work
  - [ ] Security configured
- [ ] **DT-004**: IPC communication working
  - [ ] IPC channels defined
  - [ ] Main process handlers work
  - [ ] Preload script API functional

#### QA Checklist

- [ ] **QA-001**: Test plan created
  - [ ] Test scenarios defined
  - [ ] Acceptance criteria clear
  - [ ] Responsibilities assigned
- [ ] **QA-002**: Test environment ready
  - [ ] Test data prepared
  - [ ] Tools configured
  - [ ] Bug tracking setup

---

### Phase 2: AI Integration (Hours 16-28)

#### Backend + AI Checklist

- [ ] **BE-005**: Chat API working
  - [ ] POST /api/chat/conversations
  - [ ] POST /api/chat/messages
  - [ ] Streaming responses work
- [ ] **AI-004**: Question generation working
  - [ ] Bob asks relevant questions
  - [ ] Context-aware questions
  - [ ] Follow-up logic works
- [ ] **BE-009**: Code generation engine working
  - [ ] File structure creation
  - [ ] Multi-file projects
  - [ ] Language templates
- [ ] **AI-005**: Code generation prompts optimized
  - [ ] Code quality acceptable
  - [ ] Multiple languages supported
  - [ ] Framework support added

#### Desktop Checklist

- [ ] **DT-005**: File system access working
  - [ ] Read/write operations
  - [ ] File picker dialogs
  - [ ] Path validation
- [ ] **DT-006**: Frontend-desktop integration complete
  - [ ] IPC calls from frontend
  - [ ] File operations UI
  - [ ] Integration tested

#### QA Checklist

- [ ] **QA-003**: Frontend components tested
  - [ ] Canvas tested
  - [ ] Chat tested
  - [ ] Sandbox tested
- [ ] **QA-004**: Backend API tested
  - [ ] All endpoints tested
  - [ ] Error handling verified
  - [ ] Performance acceptable
- [ ] **QA-005**: AI integration tested
  - [ ] Bob responses quality checked
  - [ ] Code generation tested
  - [ ] Error handling verified

---

### Phase 3: Features & Polish (Hours 28-40)

#### Backend Checklist

- [ ] **BE-011**: Template system working
  - [ ] 6 templates created
  - [ ] Template loading works
  - [ ] Customization functional
- [ ] **BE-014**: Project export working
  - [ ] ZIP creation
  - [ ] Metadata included
  - [ ] README generated

#### Desktop Checklist

- [ ] **DT-009**: Build configuration complete
  - [ ] electron-builder configured
  - [ ] Build scripts working
  - [ ] Icons added
- [ ] **DT-010**: .exe generation working
  - [ ] Packaging pipeline functional
  - [ ] Installer created
  - [ ] Installation tested

#### QA Checklist

- [ ] **QA-007**: End-to-end testing complete
  - [ ] Complete workflows tested
  - [ ] Template usage tested
  - [ ] Export functionality tested

---

### Phase 4: Testing (Hours 40-46)

#### All Developers Checklist

- [ ] **Performance**: All features optimized
  - [ ] Response times acceptable
  - [ ] Memory usage reasonable
  - [ ] No memory leaks
- [ ] **Security**: Security hardened
  - [ ] Input validation
  - [ ] API keys secure
  - [ ] File operations safe
- [ ] **Testing**: All tests passing
  - [ ] Unit tests pass
  - [ ] Integration tests pass
  - [ ] E2E tests pass
- [ ] **Bugs**: Critical bugs fixed
  - [ ] P0 bugs: 0
  - [ ] P1 bugs: < 3
  - [ ] Known issues documented

---

### Phase 5: Demo Prep (Hours 46-48)

#### Demo Checklist

- [ ] **Demo Data**: Demo environment ready
  - [ ] Demo projects created
  - [ ] Test data prepared
  - [ ] Demo flow tested
- [ ] **Demo Build**: Production build ready
  - [ ] Frontend built
  - [ ] Backend deployed
  - [ ] Desktop .exe created
- [ ] **Demo Practice**: Demo rehearsed
  - [ ] Full run-through completed (3x)
  - [ ] Timing verified (< 10 min)
  - [ ] Backup plan ready
- [ ] **Documentation**: Docs complete
  - [ ] README updated
  - [ ] User guide created
  - [ ] Known issues documented

---

## 🧪 Testing Commands

### Frontend Testing

```bash
# Start dev server
npm run dev

# Run linter
npm run lint

# Fix linting issues
npm run lint -- --fix

# Format code
npm run format

# Build for production
npm run build

# Preview production build
npm run preview

# Type check
npx tsc --noEmit
```

### Backend Testing

```bash
# Start dev server
npm run dev

# Run tests (when available)
npm test

# Run tests with coverage
npm run test:coverage

# Test specific endpoint
curl -X POST http://localhost:3001/api/projects \
  -H "Content-Type: application/json" \
  -d '{"name":"Test Project"}'

# Check database
sqlite3 data/projects.db "SELECT * FROM projects;"
```

### Desktop Testing

```bash
# Run in dev mode
npm run dev

# Build for current platform
npm run build

# Build for all platforms
npm run build:all

# Test installer
# Windows: Run the .exe in dist/
# macOS: Open the .dmg in dist/
# Linux: Run the .AppImage in dist/
```

### Integration Testing

```bash
# Start all services
# Terminal 1
npm run dev

# Terminal 2
cd backend && npm run dev

# Terminal 3
cd desktop && npm run dev

# Test complete workflow
# 1. Create project in frontend
# 2. Verify in backend database
# 3. Test in desktop app
# 4. Export as .exe
```

---

## 🔧 Troubleshooting

### Common Issues

#### Issue: Port Already in Use

**Problem**: `Error: listen EADDRINUSE: address already in use :::5173`

**Solution**:

```bash
# Windows
netstat -ano | findstr :5173
taskkill /PID <PID> /F

# macOS/Linux
lsof -ti:5173 | xargs kill -9
```

#### Issue: Module Not Found

**Problem**: `Error: Cannot find module 'express'`

**Solution**:

```bash
# Delete node_modules and reinstall
rm -rf node_modules package-lock.json
npm install
```

#### Issue: watsonx.ai Connection Failed

**Problem**: `Error: Invalid API key`

**Solution**:

1. Verify API key in `.env` file
2. Check IBM Cloud account is active
3. Verify project ID is correct
4. Test connection:

```bash
curl -X POST "https://us-south.ml.cloud.ibm.com/ml/v1/text/generation?version=2024-05-31" \
  -H "Authorization: Bearer YOUR_API_KEY" \
  -H "Content-Type: application/json"
```

#### Issue: Electron Window Won't Open

**Problem**: Desktop app starts but no window appears

**Solution**:

```bash
# Check for errors
npm run dev

# Clear Electron cache
rm -rf ~/AppData/Roaming/IBM\ Bob\ App\ Engine

# Reinstall Electron
npm uninstall electron
npm install electron
```

#### Issue: Database Locked

**Problem**: `Error: SQLITE_BUSY: database is locked`

**Solution**:

```bash
# Close all connections to database
# Stop backend server
# Delete database lock file
rm backend/data/projects.db-journal

# Restart backend
cd backend && npm run dev
```

#### Issue: CORS Error

**Problem**: `Access to fetch at 'http://localhost:3001' has been blocked by CORS policy`

**Solution**:

```javascript
// backend/src/server.js
app.use(
  cors({
    origin: process.env.FRONTEND_URL || 'http://localhost:5173',
    credentials: true,
  })
);
```

#### Issue: Build Fails

**Problem**: `npm run build` fails with errors

**Solution**:

```bash
# Clear build cache
rm -rf dist node_modules/.vite

# Reinstall dependencies
npm install

# Try build again
npm run build
```

---

## 📚 Key Resources

### Documentation

| Resource                      | Description             | Link                                                                     |
| ----------------------------- | ----------------------- | ------------------------------------------------------------------------ |
| **Implementation Roadmap**    | Complete 48-hour plan   | [`IBM_BOB_IMPLEMENTATION_ROADMAP.md`](IBM_BOB_IMPLEMENTATION_ROADMAP.md) |
| **Implementation Priorities** | Priority matrix & risks | [`IMPLEMENTATION_PRIORITIES.md`](IMPLEMENTATION_PRIORITIES.md)           |
| **Backend Tasks**             | 20 backend tasks        | [`TASKS/TASKS_BACKEND.md`](TASKS/TASKS_BACKEND.md)                       |
| **AI Tasks**                  | 12 AI/ML tasks          | [`TASKS/TASKS_AI.md`](TASKS/TASKS_AI.md)                                 |
| **Desktop Tasks**             | 17 desktop tasks        | [`TASKS/TASKS_DESKTOP.md`](TASKS/TASKS_DESKTOP.md)                       |
| **QA Tasks**                  | 13 QA/testing tasks     | [`TASKS/TASKS_QA.md`](TASKS/TASKS_QA.md)                                 |

### External Resources

| Resource                | Description               | Link                                                                     |
| ----------------------- | ------------------------- | ------------------------------------------------------------------------ |
| **IBM watsonx.ai Docs** | AI platform documentation | [ibm.com/docs/watsonx](https://www.ibm.com/docs/en/watsonx-as-a-service) |
| **Electron Docs**       | Desktop framework docs    | [electronjs.org/docs](https://www.electronjs.org/docs/latest)            |
| **Express.js Guide**    | Backend framework guide   | [expressjs.com](https://expressjs.com/en/guide/routing.html)             |
| **React Docs**          | Frontend framework docs   | [react.dev](https://react.dev)                                           |
| **Vite Guide**          | Build tool documentation  | [vitejs.dev](https://vitejs.dev/guide/)                                  |
| **SQLite Docs**         | Database documentation    | [sqlite.org/docs](https://www.sqlite.org/docs.html)                      |

### Quick Reference

**API Endpoints**:

```
GET    /health                              - Health check
POST   /api/projects                        - Create project
GET    /api/projects/:id                    - Get project
POST   /api/chat/conversations              - Start conversation
POST   /api/chat/conversations/:id/messages - Send message
POST   /api/generate                        - Generate code
```

**IPC Channels**:

```javascript
'file:read'           - Read file
'file:write'          - Write file
'project:export'      - Export project
'window:minimize'     - Minimize window
'system:open-external' - Open URL
```

**Environment Variables**:

```env
VITE_API_BASE_URL          - Frontend API URL
VITE_WATSONX_API_KEY       - watsonx.ai API key
PORT                       - Backend port
WATSONX_PROJECT_ID         - watsonx.ai project ID
DATABASE_PATH              - SQLite database path
```

---

## 🎯 Next Steps

Now that you're set up, here's what to do next:

1. **Review your role's tasks**:
   - Backend: See [`TASKS/TASKS_BACKEND.md`](TASKS/TASKS_BACKEND.md)
   - AI: See [`TASKS/TASKS_AI.md`](TASKS/TASKS_AI.md)
   - Desktop: See [`TASKS/TASKS_DESKTOP.md`](TASKS/TASKS_DESKTOP.md)
   - QA: See [`TASKS/TASKS_QA.md`](TASKS/TASKS_QA.md)

2. **Check the roadmap**:
   - See [`IBM_BOB_IMPLEMENTATION_ROADMAP.md`](IBM_BOB_IMPLEMENTATION_ROADMAP.md)
   - Find your current phase
   - Review hour-by-hour timeline

3. **Start with Phase 1 tasks**:
   - Backend: BE-001, BE-002, BE-003
   - AI: AI-001, AI-002, AI-003
   - Desktop: DT-001, DT-002, DT-003
   - QA: QA-001, QA-002

4. **Join daily standups**:
   - Every 8 hours
   - Share progress and blockers
   - Coordinate with team

5. **Test continuously**:
   - Don't wait until the end
   - Test after each task
   - Document issues immediately

---

## 💡 Tips for Success

### Development Tips

1. **Use 3 terminals**: Frontend, Backend, Desktop
2. **Test frequently**: After every change
3. **Commit often**: Small, focused commits
4. **Document as you go**: Don't wait until the end
5. **Ask for help**: Team is here to support

### Time Management

1. **Focus on P0 tasks first**: Critical path items
2. **Set hourly goals**: Stay on track
3. **Take breaks**: Every 2 hours
4. **Communicate blockers**: Don't wait
5. **Cut features if needed**: MVP over perfection

### Quality Tips

1. **Follow code style**: Use linter and formatter
2. **Write clear commits**: Conventional commit format
3. **Test edge cases**: Not just happy path
4. **Handle errors**: Gracefully
5. **Document decisions**: Why, not just what

---

## 🚀 Ready to Build!

You're all set! Here's your quick start command:

```bash
# Open 3 terminals and run:

# Terminal 1 - Frontend
npm run dev

# Terminal 2 - Backend
cd backend && npm run dev

# Terminal 3 - Desktop
cd desktop && npm run dev
```

**Happy coding! Let's build something amazing! 🎉**

---

**Document Version**: 1.0
**Last Updated**: 2026-05-17
**Questions?** Ask in team chat or check [`IBM_BOB_IMPLEMENTATION_ROADMAP.md`](IBM_BOB_IMPLEMENTATION_ROADMAP.md)
