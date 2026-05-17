# 🧪 Desktop App Testing Guide

## Prerequisites

Before testing, ensure:

1. ✅ Desktop dependencies installed: `cd desktop && npm install`
2. ✅ Frontend dev server running: `npm run dev` (port 5173)
3. ✅ Backend server running: `cd backend && npm start` (port 3001)

## Testing Steps

### 1. Launch Desktop App

```bash
cd desktop
npm run dev
```

**Expected Results:**

- ✅ Electron window opens
- ✅ Window size: 1280x800 (or last saved size)
- ✅ DevTools open automatically in dev mode
- ✅ Frontend loads from http://localhost:5173
- ✅ No console errors in DevTools

### 2. Test Window Operations

**Actions to Test:**

- Click minimize button → Window minimizes
- Click maximize button → Window maximizes/restores
- Resize window → Size persists on restart
- Move window → Position persists on restart
- Close and reopen → Window state restored

**Expected Results:**

- ✅ All window operations work smoothly
- ✅ Window state saved to userData directory
- ✅ State restored on next launch

### 3. Test Menu Items

**File Menu:**

- New Project (Ctrl+N) → Triggers new project action
- Open Project (Ctrl+O) → Triggers open project action
- Export Project (Ctrl+E) → Triggers export action
- Exit (Ctrl+Q) → App closes

**Edit Menu:**

- Undo, Redo, Cut, Copy, Paste → Standard operations work

**View Menu:**

- Reload → Page reloads
- Toggle DevTools → DevTools open/close
- Zoom In/Out → Zoom level changes
- Toggle Fullscreen → Fullscreen mode works

**Help Menu:**

- Documentation → Opens external link
- Report Issue → Opens external link
- About → Shows version dialog

**Expected Results:**

- ✅ All menu items respond correctly
- ✅ Keyboard shortcuts work
- ✅ External links open in browser

### 4. Test IPC Communication

**Test in Browser Console:**

```javascript
// Check if Electron API is available
console.log('Is Desktop:', window.electronAPI?.isDesktop);
console.log('Platform:', window.electronAPI?.platform);

// Test file operations
await window.electronAPI.fileExists('test.txt');

// Test directory selection
await window.electronAPI.selectDirectory();

// Test notifications
await window.electronAPI.showNotification('Test', 'This is a test notification');

// Test app version
const version = await window.electronAPI.getAppVersion();
console.log('App Version:', version);
```

**Expected Results:**

- ✅ `window.electronAPI` is defined
- ✅ `isDesktop` returns `true`
- ✅ Platform returns correct OS (win32, darwin, linux)
- ✅ All IPC methods return proper responses
- ✅ No errors in console

### 5. Test Desktop Service Integration

**Test in Browser Console:**

```javascript
// Import desktop service (if available in console)
// Or test through UI components that use it

// Check desktop detection
const isDesktop = window.electronAPI?.isDesktop;
console.log('Running in desktop:', isDesktop);

// Test project save (through UI)
// 1. Create a project
// 2. Save it
// 3. Check userData/projects directory

// Test project load (through UI)
// 1. Load saved project
// 2. Verify data loaded correctly

// Test export (through UI)
// 1. Export project
// 2. Check export dialog opens
// 3. Verify file created
```

**Expected Results:**

- ✅ Desktop service detects Electron environment
- ✅ Projects save to userData directory
- ✅ Projects load correctly
- ✅ Export dialog works
- ✅ Notifications appear

### 6. Test File System Operations

**Actions to Test:**

1. **Save Project:**
   - Create a project with sticky notes
   - Save project
   - Check: `%APPDATA%/ibm-bob-desktop/projects/` (Windows)
   - Verify JSON file created

2. **Load Project:**
   - Close and reopen app
   - Load saved project
   - Verify all data restored

3. **Export Project:**
   - Click export
   - Choose location
   - Verify ZIP file created

4. **Delete Project:**
   - Delete a project
   - Verify file removed from disk

**Expected Results:**

- ✅ Projects saved to correct location
- ✅ JSON files properly formatted
- ✅ Load restores all data
- ✅ Export creates valid ZIP
- ✅ Delete removes files

### 7. Test Error Handling

**Actions to Test:**

1. **Invalid File Path:**

   ```javascript
   await window.electronAPI.readFile('/invalid/path/file.txt');
   // Should return { success: false, error: '...' }
   ```

2. **Permission Denied:**
   - Try to write to protected directory
   - Should show error message

3. **Network Offline:**
   - Disconnect network
   - App should still work offline
   - Local operations continue

**Expected Results:**

- ✅ Errors handled gracefully
- ✅ User-friendly error messages
- ✅ App doesn't crash
- ✅ Console shows helpful error info

### 8. Test Performance

**Metrics to Check:**

- App startup time: < 3 seconds
- Window responsiveness: Smooth, no lag
- Memory usage: < 200MB idle
- CPU usage: < 5% idle
- File operations: < 100ms for small files

**Tools:**

- Task Manager (Windows)
- Activity Monitor (Mac)
- Chrome DevTools Performance tab

**Expected Results:**

- ✅ Fast startup
- ✅ Smooth interactions
- ✅ Low resource usage
- ✅ No memory leaks

### 9. Test Security

**Security Checks:**

1. **Context Isolation:**

   ```javascript
   // Should be undefined (no direct Node access)
   console.log(typeof require); // 'undefined'
   console.log(typeof process); // 'undefined'
   ```

2. **Preload Script:**
   - Only `electronAPI` exposed
   - No other Node.js APIs accessible

3. **External Links:**
   - Click external links
   - Should open in default browser
   - Not in Electron window

**Expected Results:**

- ✅ No direct Node.js access from renderer
- ✅ Only safe APIs exposed
- ✅ External links open externally
- ✅ No XSS vulnerabilities

### 10. Test Cross-Platform (if applicable)

**Test on:**

- Windows 10/11
- macOS (if available)
- Linux (if available)

**Check:**

- Window behavior
- File paths
- Menu shortcuts
- Native dialogs
- Notifications

**Expected Results:**

- ✅ Consistent behavior across platforms
- ✅ Native look and feel
- ✅ Platform-specific features work

## Common Issues & Solutions

### Issue: Window doesn't open

**Solution:**

- Check if port 5173 is available
- Ensure frontend dev server is running
- Check console for errors

### Issue: IPC not working

**Solution:**

- Verify preload script loaded
- Check `webPreferences` in main.js
- Look for errors in main process console

### Issue: File operations fail

**Solution:**

- Check file permissions
- Verify paths are correct
- Check userData directory exists

### Issue: Menu shortcuts don't work

**Solution:**

- Check if menu created correctly
- Verify accelerator syntax
- Test on different OS

## Testing Checklist

- [ ] Desktop app launches successfully
- [ ] Window operations work (minimize, maximize, close)
- [ ] Window state persists across sessions
- [ ] All menu items functional
- [ ] Keyboard shortcuts work
- [ ] IPC communication works
- [ ] File operations work (read, write, delete)
- [ ] Directory operations work
- [ ] Project save/load works
- [ ] Project export works
- [ ] Notifications appear
- [ ] Error handling works
- [ ] Performance is acceptable
- [ ] Security measures in place
- [ ] No console errors
- [ ] DevTools accessible in dev mode

## Next Steps After Testing

1. ✅ Fix any issues found
2. ✅ Document any platform-specific quirks
3. ✅ Create app icon (256x256 PNG)
4. ✅ Test production build
5. ✅ Create installer
6. ✅ Test installer on clean system

## Production Build Testing

```bash
# Build React app first
npm run build

# Build desktop app
cd desktop
npm run build:win  # or build:mac, build:linux
```

**Test Installer:**

1. Install on clean system
2. Launch app
3. Test all features
4. Uninstall cleanly

**Expected Results:**

- ✅ Installer works
- ✅ App runs without dev dependencies
- ✅ All features work in production
- ✅ Clean uninstall

## Success Criteria

✅ All tests pass
✅ No critical bugs
✅ Performance acceptable
✅ Security verified
✅ Ready for integration with code generation

---

**Made with Bob** 🚀
