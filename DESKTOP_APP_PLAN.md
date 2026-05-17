# IBM Bob Desktop App - Hybrid Desktop Application Plan

## Overview

This document outlines the plan to convert the IBM Bob Frontend from a web application to a hybrid desktop application that can run on Windows, macOS, and Linux.

## Framework Selection: Electron

**Recommendation: Electron**

### Why Electron?

- ✅ Mature ecosystem with extensive documentation
- ✅ Seamless integration with existing React + Vite setup
- ✅ Large community and proven track record (VS Code, Slack, Discord)
- ✅ Full Node.js API access for file system operations
- ✅ Cross-platform support (Windows, macOS, Linux)
- ✅ Built-in auto-updater
- ⚠️ Larger bundle size (~150MB) - acceptable for desktop apps

### Alternative: Tauri

- Smaller bundle size (~10MB)
- Better performance (uses system webview)
- Rust-based backend
- ⚠️ Newer, less mature ecosystem
- ⚠️ More complex setup with existing Vite/React

## Architecture Overview

```
┌─────────────────────────────────────────┐
│         Electron Main Process           │
│  (Node.js - File System, OS APIs)       │
│                                          │
│  - Window Management                    │
│  - File System Access                   │
│  - Native Menus                         │
│  - Auto Updates                         │
└──────────────┬──────────────────────────┘
               │ IPC Communication
               │
┌──────────────▼──────────────────────────┐
│      Electron Renderer Process          │
│   (React App - Current Frontend)        │
│                                          │
│  - Canvas Interface                     │
│  - Chat with Bob                        │
│  - Code Generation                      │
│  - Sandbox Preview                      │
└─────────────────────────────────────────┘
```

## Implementation Plan

### Phase 1: Electron Setup & Configuration (4-6 hours)

#### 1.1 Install Dependencies

```bash
npm install --save-dev electron electron-builder
npm install --save-dev vite-plugin-electron vite-plugin-electron-renderer
npm install --save-dev concurrently wait-on cross-env
```

#### 1.2 Project Structure

```
project-root/
├── electron/
│   ├── main.ts              # Electron main process
│   ├── preload.ts           # Preload script (security bridge)
│   └── ipc/                 # IPC handlers
│       ├── fileSystem.ts    # File operations
│       ├── window.ts        # Window management
│       └── export.ts        # Export functionality
├── src/                     # Existing React app (renderer)
├── dist/                    # Build output
└── release/                 # Packaged apps (.exe, .dmg, .AppImage)
```

#### 1.3 Key Files to Create

**electron/main.ts** - Main process entry point

- Window creation and management
- Application lifecycle
- Native menu setup
- IPC handlers registration

**electron/preload.ts** - Security bridge

- Expose safe APIs to renderer
- Context isolation
- IPC communication setup

**vite.config.ts** - Update for Electron

- Add electron plugins
- Configure build for both main and renderer
- Handle native modules

### Phase 2: Core Desktop Features (6-8 hours)

#### 2.1 Window Management

- Create main application window
- Handle window state (minimize, maximize, close)
- Remember window size/position
- Multi-window support (if needed)
- Custom title bar (optional)

#### 2.2 File System Integration

- Save/load projects to local disk
- Export generated code to files
- Import project files
- Recent files list
- File watchers for auto-reload

#### 2.3 Native Menus

- Application menu (File, Edit, View, Help)
- Context menus
- Keyboard shortcuts
- Platform-specific menu items

#### 2.4 IPC Communication

```typescript
// Renderer → Main
window.electronAPI.saveProject(projectData);
window.electronAPI.exportCode(code, format);
window.electronAPI.openFile();

// Main → Renderer
mainWindow.webContents.send('project-saved', result);
mainWindow.webContents.send('file-opened', fileData);
```

### Phase 3: Backend Integration Strategy (4-6 hours)

Since backend will be implemented later, we have two approaches:

#### Option A: Embedded Backend (Recommended)

- Package a lightweight backend server with the desktop app
- Start backend server when app launches
- Use localhost communication
- No CORS issues
- Works offline

**Technologies:**

- Express.js server bundled with Electron
- SQLite for local database
- Local AI model (optional, for offline mode)

#### Option B: Remote Backend

- Connect to external backend API
- Requires internet connection
- Easier to update backend independently
- Use environment variables for API endpoints

**Hybrid Approach (Best):**

- Local backend for offline functionality
- Sync with remote backend when online
- Fallback to mock data if both unavailable

### Phase 4: Desktop-Specific Enhancements (4-6 hours)

#### 4.1 System Integration

- System tray icon
- Notifications
- Deep linking (bob://open-project/123)
- File associations (.bob files)
- Drag & drop files into app

#### 4.2 Performance Optimization

- Lazy load heavy components
- Optimize IPC calls
- Cache frequently used data
- Background processes for heavy tasks

#### 4.3 Security

- Content Security Policy (CSP)
- Context isolation enabled
- Node integration disabled in renderer
- Validate all IPC messages
- Sanitize file paths

### Phase 5: Build & Packaging (3-4 hours)

#### 5.1 Build Configuration

**package.json updates:**

```json
{
  "main": "dist-electron/main.js",
  "scripts": {
    "dev": "vite",
    "dev:electron": "concurrently \"vite\" \"wait-on http://localhost:5173 && electron .\"",
    "build": "tsc && vite build && electron-builder",
    "build:win": "npm run build -- --win",
    "build:mac": "npm run build -- --mac",
    "build:linux": "npm run build -- --linux"
  },
  "build": {
    "appId": "com.ibm.bob",
    "productName": "IBM Bob App Engine",
    "directories": {
      "output": "release"
    },
    "files": ["dist/**/*", "dist-electron/**/*"],
    "win": {
      "target": ["nsis", "portable"],
      "icon": "build/icon.ico"
    },
    "mac": {
      "target": ["dmg", "zip"],
      "icon": "build/icon.icns"
    },
    "linux": {
      "target": ["AppImage", "deb"],
      "icon": "build/icon.png"
    }
  }
}
```

#### 5.2 Platform-Specific Builds

- **Windows**: NSIS installer (.exe) + portable version
- **macOS**: DMG installer + ZIP archive
- **Linux**: AppImage + DEB package

#### 5.3 Code Signing (Production)

- Windows: Authenticode certificate
- macOS: Apple Developer certificate
- Linux: GPG signing

### Phase 6: Auto-Update System (2-3 hours)

#### 6.1 Update Server Setup

- Host update files (GitHub Releases recommended)
- Version manifest (latest.yml)
- Delta updates for smaller downloads

#### 6.2 Update Integration

```typescript
import { autoUpdater } from 'electron-updater';

autoUpdater.checkForUpdatesAndNotify();
autoUpdater.on('update-available', () => {
  // Notify user
});
autoUpdater.on('update-downloaded', () => {
  // Prompt to restart
});
```

### Phase 7: Testing & Quality Assurance (4-6 hours)

#### 7.1 Testing Checklist

- [ ] App launches successfully on all platforms
- [ ] Window management works correctly
- [ ] File operations (save/load/export) work
- [ ] IPC communication is reliable
- [ ] No memory leaks
- [ ] Performance is acceptable
- [ ] Updates work correctly
- [ ] Offline mode functions properly

#### 7.2 Platform-Specific Testing

- Windows 10/11
- macOS 11+ (Intel & Apple Silicon)
- Ubuntu 20.04+

## API Service Adaptation

### Current Web API (src/services/api.ts)

```typescript
// Uses axios with CORS
const API_BASE_URL = import.meta.env.VITE_API_BASE_URL;
```

### Desktop API Strategy

```typescript
// Option 1: Local backend
const API_BASE_URL = 'http://localhost:3000';

// Option 2: Electron IPC
window.electronAPI.callBackend('generateCode', params);

// Option 3: Hybrid
const API_BASE_URL = isOnline ? 'https://api.ibm-bob.com' : 'http://localhost:3000';
```

### File System API (New)

```typescript
// electron/ipc/fileSystem.ts
export const fileSystemHandlers = {
  saveProject: async (projectData) => {
    const { filePath } = await dialog.showSaveDialog({
      filters: [{ name: 'Bob Project', extensions: ['bob'] }],
    });
    await fs.writeFile(filePath, JSON.stringify(projectData));
  },

  loadProject: async () => {
    const { filePaths } = await dialog.showOpenDialog({
      filters: [{ name: 'Bob Project', extensions: ['bob'] }],
    });
    const data = await fs.readFile(filePaths[0], 'utf-8');
    return JSON.parse(data);
  },

  exportCode: async (code, filename) => {
    const { filePath } = await dialog.showSaveDialog({
      defaultPath: filename,
    });
    await fs.writeFile(filePath, code);
  },
};
```

## Environment Variables

### Development (.env.development)

```env
VITE_APP_MODE=desktop
VITE_API_BASE_URL=http://localhost:3000
VITE_ENABLE_MOCK_API=true
VITE_ELECTRON_DEV_MODE=true
```

### Production (.env.production)

```env
VITE_APP_MODE=desktop
VITE_API_BASE_URL=https://api.ibm-bob.com
VITE_ENABLE_MOCK_API=false
VITE_ELECTRON_DEV_MODE=false
```

## Migration Checklist

### Code Changes Required

#### 1. Update API Service

- [ ] Add desktop mode detection
- [ ] Implement IPC-based API calls
- [ ] Add offline fallback logic
- [ ] Update error handling for desktop

#### 2. Update Export Service

- [ ] Use Electron dialog for file selection
- [ ] Save directly to file system
- [ ] Add progress indicators
- [ ] Handle large file exports

#### 3. Update Stores

- [ ] Use electron-store for persistence (instead of localStorage)
- [ ] Add file-based project storage
- [ ] Implement auto-save with file watchers

#### 4. Update Components

- [ ] Add desktop-specific UI elements
- [ ] Update file upload/download flows
- [ ] Add native menu integration
- [ ] Update keyboard shortcuts

### New Features for Desktop

#### 1. File Menu

- New Project (Ctrl+N)
- Open Project (Ctrl+O)
- Save Project (Ctrl+S)
- Save As (Ctrl+Shift+S)
- Recent Projects
- Exit (Alt+F4)

#### 2. Edit Menu

- Undo (Ctrl+Z)
- Redo (Ctrl+Y)
- Cut/Copy/Paste
- Select All (Ctrl+A)
- Preferences

#### 3. View Menu

- Zoom In/Out
- Reset Zoom
- Toggle Fullscreen (F11)
- Toggle Developer Tools (F12)

#### 4. Help Menu

- Documentation
- Check for Updates
- About

## Development Workflow

### Running in Development

```bash
# Terminal 1: Start Vite dev server
npm run dev

# Terminal 2: Start Electron
npm run dev:electron

# Or combined:
npm run dev:desktop
```

### Building for Production

```bash
# Build for current platform
npm run build

# Build for specific platform
npm run build:win
npm run build:mac
npm run build:linux

# Build for all platforms (requires platform-specific tools)
npm run build:all
```

## Distribution Strategy

### 1. GitHub Releases

- Automatic builds via GitHub Actions
- Version tagging
- Release notes
- Download statistics

### 2. Microsoft Store (Windows)

- Wider distribution
- Automatic updates
- User reviews
- Requires certification

### 3. Mac App Store (macOS)

- Requires Apple Developer account
- Sandboxing requirements
- Review process

### 4. Snap Store (Linux)

- Easy distribution
- Automatic updates
- Cross-distro support

## Timeline Estimate

| Phase                     | Duration        | Priority |
| ------------------------- | --------------- | -------- |
| Phase 1: Setup            | 4-6 hours       | Critical |
| Phase 2: Core Features    | 6-8 hours       | Critical |
| Phase 3: Backend Strategy | 4-6 hours       | High     |
| Phase 4: Enhancements     | 4-6 hours       | Medium   |
| Phase 5: Build & Package  | 3-4 hours       | Critical |
| Phase 6: Auto-Update      | 2-3 hours       | Medium   |
| Phase 7: Testing          | 4-6 hours       | Critical |
| **Total**                 | **27-39 hours** |          |

## Dependencies to Install

```json
{
  "dependencies": {
    "electron-store": "^8.1.0",
    "electron-updater": "^6.1.0"
  },
  "devDependencies": {
    "electron": "^28.0.0",
    "electron-builder": "^24.9.0",
    "vite-plugin-electron": "^0.28.0",
    "vite-plugin-electron-renderer": "^0.14.0",
    "concurrently": "^8.2.0",
    "wait-on": "^7.2.0",
    "cross-env": "^7.0.3"
  }
}
```

## Security Considerations

### 1. Context Isolation

- Always enabled
- Prevents renderer from accessing Node.js APIs directly
- Use preload scripts for safe API exposure

### 2. Content Security Policy

```typescript
session.defaultSession.webRequest.onHeadersReceived((details, callback) => {
  callback({
    responseHeaders: {
      ...details.responseHeaders,
      'Content-Security-Policy': ["default-src 'self'"],
    },
  });
});
```

### 3. Input Validation

- Validate all IPC messages
- Sanitize file paths
- Prevent path traversal attacks
- Validate URLs before opening

### 4. Secure Storage

- Use electron-store with encryption
- Never store sensitive data in plain text
- Use OS keychain for credentials

## Performance Targets

- **Launch Time**: < 3 seconds
- **Memory Usage**: < 200MB idle
- **CPU Usage**: < 5% idle
- **Bundle Size**: < 200MB (Windows installer)
- **Update Size**: < 50MB (delta updates)

## Known Limitations

1. **Bundle Size**: Electron apps are larger than web apps
2. **Memory Usage**: Higher than native apps
3. **Platform-Specific**: Some features require platform-specific code
4. **Updates**: Requires update server infrastructure

## Next Steps

1. **Immediate**: Set up Electron development environment
2. **Short-term**: Implement core desktop features
3. **Medium-term**: Add backend integration
4. **Long-term**: Implement auto-updates and distribution

## Resources

- [Electron Documentation](https://www.electronjs.org/docs)
- [Electron Builder](https://www.electron.build/)
- [Vite Plugin Electron](https://github.com/electron-vite/vite-plugin-electron)
- [Electron Security Best Practices](https://www.electronjs.org/docs/latest/tutorial/security)

---

**Document Version**: 1.0
**Last Updated**: 2026-05-16
**Status**: Ready for Implementation
**Estimated Effort**: 27-39 hours
