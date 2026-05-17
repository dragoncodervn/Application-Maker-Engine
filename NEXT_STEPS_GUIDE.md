# 🚀 Next Steps Guide - IBM Bob App Engine

## What You Have Now

✅ **Phase 3 Complete**: Code generation engine with prompts, parsing, validation, templates, and export
✅ **Phase 4 Core Complete**: Electron desktop app with IPC, file system, and build configuration

---

## 📋 Immediate Next Steps (Priority Order)

### 1. **Integrate Backend Services with API Routes** (1-2 hours)

Create API endpoints to expose the new services:

```bash
# Create new route file
backend/src/routes/codeGeneration.js
backend/src/routes/templates.js
```

**What to do**:

- Add routes for code generation using the prompt system
- Add routes for template CRUD operations
- Add routes for code validation
- Add routes for project export
- Connect to existing watsonx service

**Example**:

```javascript
// backend/src/routes/codeGeneration.js
router.post('/generate', async (req, res) => {
  const { projectData } = req.body;
  const prompt = buildCodeGenerationPrompt(projectData);
  const aiResponse = await watsonxService.generateCode(prompt);
  const parsed = codeParser.parseComplete(aiResponse);
  const validated = codeValidator.validate(parsed.files);
  res.json({ parsed, validated });
});
```

### 2. **Create Frontend Desktop Service** (1 hour)

Create TypeScript service to communicate with Electron:

```bash
# Create file
src/services/desktopService.ts
```

**What to do**:

```typescript
// src/services/desktopService.ts
class DesktopService {
  isDesktop(): boolean {
    return typeof window !== 'undefined' && 'electronAPI' in window;
  }

  async saveProject(project: any) {
    if (this.isDesktop()) {
      return await window.electronAPI.saveProject(project);
    }
    // Fallback to localStorage
    localStorage.setItem(`project-${project.id}`, JSON.stringify(project));
  }

  async exportProject(projectId: string) {
    if (this.isDesktop()) {
      return await window.electronAPI.exportProject(projectId);
    }
    throw new Error('Export only available in desktop app');
  }
}

export default new DesktopService();
```

### 3. **Add TypeScript Definitions for Electron API** (30 min)

```bash
# Create file
src/types/electron.d.ts
```

**What to do**:

```typescript
interface ElectronAPI {
  // File operations
  readFile: (path: string) => Promise<{ success: boolean; content?: string }>;
  writeFile: (path: string, content: string) => Promise<{ success: boolean }>;

  // Project operations
  saveProject: (project: any) => Promise<{ success: boolean }>;
  loadProject: (id: string) => Promise<{ success: boolean; project?: any }>;
  exportProject: (id: string) => Promise<{ success: boolean; path?: string }>;

  // System
  platform: string;
  isDesktop: boolean;
}

interface Window {
  electronAPI?: ElectronAPI;
}
```

### 4. **Test the Desktop App** (30 min)

```bash
# Install desktop dependencies
cd desktop
npm install

# Run in development mode
npm run dev
```

**What to test**:

- Window opens correctly
- Menu items work
- IPC communication works
- File dialogs open
- Project save/load works

### 5. **Integrate Code Generation into Chat** (2 hours)

Update `src/components/Chat/ChatInterface.tsx`:

**What to do**:

- When user requests code generation, call the new API
- Parse the response using the code parser
- Display generated files in the UI
- Show validation results
- Add export button

### 6. **Create Desktop Build** (1 hour)

```bash
# Build the React app first
npm run build

# Then build desktop app
cd desktop
npm run build:win
```

**What you'll get**:

- `desktop/dist/IBM Bob App Engine-1.0.0-x64.exe` (installer)
- `desktop/dist/IBM Bob App Engine-1.0.0-portable.exe` (portable)

---

## 🔧 Quick Setup Commands

### Backend Setup

```bash
cd backend
npm install
npm start
```

### Frontend Setup

```bash
npm install
npm run dev
```

### Desktop Setup

```bash
cd desktop
npm install
npm run dev
```

---

## 📝 Testing Checklist

### Backend Testing

- [ ] Start backend server: `cd backend && npm start`
- [ ] Test template API: `GET http://localhost:3001/api/templates`
- [ ] Test code generation with watsonx
- [ ] Test code validation
- [ ] Test export functionality

### Desktop Testing

- [ ] Run desktop app: `cd desktop && npm run dev`
- [ ] Test window opens
- [ ] Test menu items
- [ ] Test file save/load
- [ ] Test project export
- [ ] Test notifications

### Integration Testing

- [ ] Frontend connects to backend
- [ ] Desktop app loads frontend
- [ ] Code generation works end-to-end
- [ ] Export creates valid ZIP files
- [ ] Validation catches errors

---

## 🎯 Recommended Development Order

1. **Day 1**: Backend API integration (routes for new services)
2. **Day 2**: Frontend desktop service + TypeScript types
3. **Day 3**: Chat integration with code generation
4. **Day 4**: Testing and bug fixes
5. **Day 5**: Desktop build and installer testing

---

## 📚 Key Files Reference

### Backend Services (Already Created)

- `backend/src/prompts/codeGeneration.js` - Prompt templates
- `backend/src/services/codeParser.js` - Parse AI responses
- `backend/src/services/codeValidator.js` - Validate code
- `backend/src/services/templateService.js` - Template management
- `backend/src/services/exportService.js` - Export projects

### Desktop Files (Already Created)

- `desktop/main.js` - Main Electron process
- `desktop/preload.js` - Secure IPC bridge
- `desktop/ipcHandlers.js` - IPC handlers
- `desktop/windowState.js` - Window state manager
- `desktop/package.json` - Build configuration

### Files You Need to Create

- `backend/src/routes/codeGeneration.js` - Code gen API
- `backend/src/routes/templates.js` - Template API
- `src/services/desktopService.ts` - Desktop integration
- `src/types/electron.d.ts` - TypeScript definitions
- `desktop/assets/icon.png` - App icon (256x256)

---

## 🐛 Common Issues & Solutions

### Issue: Electron app won't start

**Solution**: Make sure React dev server is running on port 5173

### Issue: IPC not working

**Solution**: Check preload script is loaded in main.js

### Issue: Build fails

**Solution**: Run `npm run build` in root first, then build desktop

### Issue: Code generation not working

**Solution**: Check watsonx API credentials in backend/.env

---

## 💡 Pro Tips

1. **Use the template system**: Start with templates for faster generation
2. **Validate before export**: Always run validation before exporting
3. **Test in desktop app**: Desktop app provides better file system access
4. **Check quality scores**: Aim for 70+ quality score
5. **Use dev mode**: Run `npm run dev` for hot reload during development

---

## 🎉 When You're Done

You'll have:

- ✅ Full-stack AI code generation system
- ✅ Desktop application with installer
- ✅ 8 ready-to-use templates
- ✅ Code validation and quality checking
- ✅ Project export functionality
- ✅ Cross-platform support

**Ready to build amazing apps with AI! 🚀**
