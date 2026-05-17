# IBM Bob App Engine - Frontend Implementation Plan (Summary)

**Project**: IBM Bob App Engine - AI-Powered Application Generator  
**Timeline**: 48 hours (Hackathon)  
**Team**: Frontend Lead (Developer 1) + Full-Stack Support (Developer 4)  
**Tech Stack**: React 18, TypeScript, SCSS, React DnD, Monaco Editor, Zustand

---

## 📋 Quick Overview

### Core Features
- 🎨 Freeform canvas with drag-and-drop sticky notes
- 💬 AI chat interface (IBM watsonx.ai integration)
- 📚 Template library with pre-built app templates
- ⚡ Real-time code generation
- 🔍 Live sandbox preview
- 📦 Export to desktop (.exe)

### Success Metrics
- ✅ All 22 tasks completed in 48 hours
- ✅ Handle 100+ sticky notes smoothly
- ✅ Responsive design (mobile/tablet/desktop)
- ✅ WCAG AA accessibility compliance

---

## 🗂️ Project Structure

```
src/
├── components/
│   ├── Canvas/          # Infinite canvas with pan/zoom
│   ├── Chat/            # AI chat interface
│   ├── Layout/          # Main layout & navigation
│   ├── Sandbox/         # Code preview & editor
│   ├── StickyNote/      # Draggable sticky notes
│   ├── TemplateSelector/# Template selection modal
│   └── common/          # Reusable components
├── hooks/               # Custom React hooks
├── services/            # API & WebSocket services
├── store/               # Zustand state management
├── types/               # TypeScript definitions
├── utils/               # Helper functions
├── styles/              # Global SCSS
└── data/                # Static data (templates)
```

---

## 📅 Implementation Timeline

| Phase | Hours | Tasks | Focus |
|-------|-------|-------|-------|
| **Phase 1** | 0-16 | FE-001 to FE-006 | Setup & Core Components |
| **Phase 2** | 16-28 | FE-007 to FE-010 | Integration & State |
| **Phase 3** | 28-40 | FE-011 to FE-014 | Code Generation & Sandbox |
| **Phase 4** | 40-46 | FE-015 to FE-020 | Polish & Error Handling |
| **Phase 5** | 46-48 | FE-021 to FE-022 | Demo Preparation |

---

## 🚀 Phase 1: Setup & Core Components (Hours 0-16)

### TASK-FE-001: Project Setup (2h) - Developer 1
**Dependencies**: None

**Key Actions**:
1. Initialize Vite + React + TypeScript
2. Install dependencies: `react-dnd`, `zustand`, `axios`, `@monaco-editor/react`, `sass`
3. Create folder structure
4. Configure ESLint, Prettier, TypeScript
5. Set up environment variables
6. Configure Vite proxy for backend API

**Deliverables**: Complete project structure, build configuration

---

### TASK-FE-002: Canvas Component (4h) - Developer 1
**Dependencies**: FE-001

**Key Features**:
- Infinite canvas with pan (middle-click or Cmd+drag)
- Zoom in/out (Ctrl+scroll or buttons)
- Grid background
- Keyboard shortcuts (Ctrl+A, Delete, Escape)
- 60fps performance

**Components**: `Canvas.tsx`, `CanvasControls.tsx`, `GridBackground.tsx`  
**Hooks**: `useCanvas.ts`  
**Store**: `canvasStore.ts`

---

### TASK-FE-003: Sticky Note Component (3h) - Developer 1
**Dependencies**: FE-001

**Key Features**:
- ContentEditable for inline editing
- Drag-and-drop with React DnD
- 8-direction resize handles
- 8 predefined colors
- Auto-save (500ms debounce)
- 500 character limit
- Duplicate & delete actions

**📌 NOTE**: See [`STICKY_NOTE_IMPLEMENTATION_PLAN.md`](STICKY_NOTE_IMPLEMENTATION_PLAN.md) for complete details

**Components**: `StickyNote.tsx`, `NoteToolbar.tsx`, `ResizeHandles.tsx`

---

### TASK-FE-004: Template Selector (2h) - Developer 4
**Dependencies**: FE-001

**Key Features**:
- Modal with template gallery
- Category filter (Web, Mobile, Desktop, Game, Utility)
- Search functionality
- "Start from Scratch" option
- Template preview images

**Components**: `TemplateSelector.tsx`, `TemplateCard.tsx`, `TemplateGallery.tsx`  
**Data**: `templates.json` with 5+ templates

---

### TASK-FE-005: Bob Chat Interface (3h) - Developer 1
**Dependencies**: FE-001

**Key Features**:
- Message bubbles (user vs Bob)
- Typing indicator animation
- Auto-scroll to latest message
- Markdown support in messages
- Multiline input (Shift+Enter for newline)

**Components**: `ChatInterface.tsx`, `MessageBubble.tsx`, `MessageInput.tsx`, `TypingIndicator.tsx`

---

### TASK-FE-006: Main Layout & Navigation (2h) - Developer 4
**Dependencies**: FE-001

**Key Features**:
- Top navigation bar
- Editable project title
- Action buttons (Save, Export, Settings)
- Chat sidebar toggle
- Responsive layout

**Components**: `MainLayout.tsx`, `Navigation.tsx`

---

## 🔗 Phase 2: Integration & State Management (Hours 16-28)

### TASK-FE-007: API Integration Layer (3h) - Developer 4
**Dependencies**: FE-001, Backend API

**Key Actions**:
1. Create Axios client with interceptors
2. Implement API endpoints:
   - `POST /api/projects` - Create project
   - `GET /api/projects/:id` - Get project
   - `PUT /api/projects/:id` - Update project
   - `POST /api/chat` - Send message to Bob
   - `POST /api/generate` - Generate code
   - `GET /api/templates` - Get templates
3. Add error handling & retry logic
4. Create mock API for offline development

**Files**: `api.ts`, `mockApi.ts`, `useApi.ts`

---

### TASK-FE-008: State Management Setup (2h) - Developer 1
**Dependencies**: FE-001

**Key Actions**:
1. Create Zustand stores:
   - `projectStore.ts` - Project & sticky notes
   - `canvasStore.ts` - Canvas state (zoom, pan, selection)
   - `chatStore.ts` - Messages & conversation
   - `sandboxStore.ts` - Generated code & preview
   - `uiStore.ts` - UI state (modals, theme)
2. Implement localStorage persistence
3. Add state debugging tools

---

### TASK-FE-009: Connect Chat to Backend AI (3h) - Developer 1
**Dependencies**: FE-005, FE-007, Backend AI

**Key Actions**:
1. Implement message sending to backend
2. Handle streaming responses (optional)
3. Display Bob's responses in real-time
4. Add error handling & retry logic
5. Maintain conversation context

**Files**: Update `ChatInterface.tsx`, `useChat.ts`, `api.ts`

---

### TASK-FE-010: Sticky Notes to Prompt Conversion (2h) - Developer 4
**Dependencies**: FE-003, FE-009

**Key Actions**:
1. Create prompt builder utility
2. Extract features, requirements, constraints from notes
3. Format data for AI consumption
4. Add "Generate" button
5. Show prompt preview before sending

**Files**: `promptBuilder.ts`, `GenerateButton.tsx`, `PromptPreview.tsx`

---

## ⚡ Phase 3: Code Generation & Sandbox (Hours 28-40)

### TASK-FE-011: Sandbox Preview Interface (4h) - Developer 1
**Dependencies**: FE-001, Backend code generation

**Key Features**:
- Sandboxed iframe for preview
- Monaco code editor with syntax highlighting
- File tree navigator
- Preview/Code toggle
- Console output display
- Refresh functionality

**Components**: `SandboxPreview.tsx`, `CodeEditor.tsx`, `FileTree.tsx`, `Console.tsx`  
**Dependencies**: `@monaco-editor/react`

---

### TASK-FE-012: Code Display & Syntax Highlighting (2h) - Developer 4
**Dependencies**: FE-011

**Key Actions**:
1. Configure Monaco Editor
2. Add language support (HTML, CSS, JS, Python, etc.)
3. Implement line numbers, code folding
4. Add search functionality
5. Configure light/dark themes
6. Add copy-to-clipboard button

---

### TASK-FE-013: Template Library UI (3h) - Developer 4
**Dependencies**: FE-004

**Key Actions**:
1. Expand template gallery
2. Add template preview images
3. Create template detail modal
4. Implement at least 5 templates:
   - Todo List App
   - Weather App
   - Calculator
   - Tic-Tac-Toe Game
   - Unit Converter

---

### TASK-FE-014: Conversation History (2h) - Developer 1
**Dependencies**: FE-009

**Key Features**:
- Conversation history sidebar
- Search conversations
- Export conversation (JSON/TXT)
- Clear history button
- Bookmark important messages

**Components**: `ConversationHistory.tsx`, `ConversationSearch.tsx`

---

## 🎨 Phase 4: Polish & Error Handling (Hours 40-46)

### TASK-FE-015: Error Handling & User Feedback (2h) - Developer 4
**Dependencies**: All integration tasks

**Key Actions**:
1. Create error boundary components
2. Add toast notifications
3. Implement loading spinners
4. Add progress indicators
5. Handle common error scenarios:
   - Network errors
   - API failures
   - Invalid input
   - Code generation failures

**Components**: `ErrorBoundary.tsx`, `Toast.tsx`, `LoadingSpinner.tsx`

---

### TASK-FE-016: Responsive Design (2h) - Developer 1
**Dependencies**: All UI components

**Key Actions**:
1. Test on mobile/tablet/desktop
2. Adjust layouts for different screen sizes
3. Implement responsive navigation
4. Add touch gestures for canvas
5. Test on different browsers

**Breakpoints**: Mobile (<768px), Tablet (768-1024px), Desktop (>1024px)

---

### TASK-FE-017: Performance Optimization (2h) - Developer 4
**Dependencies**: All components

**Key Actions**:
1. Implement `React.memo` for expensive components
2. Add `useMemo` and `useCallback` where needed
3. Lazy load components
4. Optimize re-renders
5. Add virtual scrolling for long lists
6. Profile with React DevTools

**Targets**: FCP <1.5s, TTI <3s, 60fps animations

---

### TASK-FE-018: Accessibility (2h) - Developer 1
**Dependencies**: All UI components

**Key Actions**:
1. Add ARIA labels to interactive elements
2. Ensure keyboard navigation works
3. Add focus indicators
4. Test with screen reader
5. Ensure color contrast meets WCAG AA
6. Add alt text to images

**Tools**: axe DevTools, WAVE, NVDA/JAWS

---

### TASK-FE-019: UI Polish & Animations (2h) - Developer 1
**Dependencies**: All UI components

**Key Actions**:
1. Add micro-interactions (hover, click effects)
2. Implement smooth transitions
3. Add loading animations
4. Polish sticky note interactions
5. Add canvas zoom animations
6. Respect `prefers-reduced-motion`

---

### TASK-FE-020: Testing & Bug Fixes (4h) - All Developers
**Dependencies**: All features complete

**Testing Checklist**:
- [ ] Create new project
- [ ] Add/edit/delete sticky notes
- [ ] Use template
- [ ] Chat with Bob
- [ ] Generate code
- [ ] Preview in sandbox
- [ ] Export project
- [ ] Error handling
- [ ] Responsive design
- [ ] Cross-browser (Chrome, Firefox, Safari)
- [ ] Performance

---

## 🎬 Phase 5: Demo Preparation (Hours 46-48)

### TASK-FE-021: Demo Environment Setup (1h) - Developer 1
**Dependencies**: All features complete

**Key Actions**:
1. Create demo project with sample data
2. Prepare demo script
3. Test demo flow multiple times
4. Create backup demo video
5. Prepare fallback scenarios

**Demo Flow**:
1. Show empty canvas
2. Select template or create from scratch
3. Add/edit sticky notes
4. Chat with Bob
5. Generate code
6. Preview in sandbox
7. Export as .exe

---

### TASK-FE-022: Final UI Polish (1h) - Developer 4
**Dependencies**: FE-021

**Key Actions**:
1. Fix visual inconsistencies
2. Ensure branding is consistent
3. Add missing loading states
4. Polish error messages
5. Add helpful tooltips
6. Ensure all text is professional

---

## 📊 Key Dependencies & Integration Points

### Backend Integration
- API endpoints for project CRUD
- WebSocket/SSE for streaming AI responses
- Code generation endpoint
- Template data endpoint

### Desktop Integration
- Window management events
- File system access
- IPC communication
- Build output for .exe packaging

---

## 🛠️ Technology Stack Details

### Core Dependencies
```json
{
  "dependencies": {
    "react": "^18.2.0",
    "react-dom": "^18.2.0",
    "react-router-dom": "^6.14.0",
    "typescript": "^5.0.0",
    "zustand": "^4.3.0",
    "axios": "^1.4.0",
    "react-dnd": "^16.0.0",
    "react-dnd-html5-backend": "^16.0.0",
    "@monaco-editor/react": "^4.5.0",
    "uuid": "^9.0.0",
    "date-fns": "^2.30.0",
    "clsx": "^2.0.0",
    "sass": "^1.63.0"
  }
}
```

### Development Tools
- **Vite**: Fast build tool
- **ESLint**: Code linting
- **Prettier**: Code formatting
- **TypeScript**: Type safety
- **React DevTools**: Debugging
- **Chrome DevTools**: Performance profiling

---

## 📝 Known Limitations (Post-Hackathon)

- Limited automated testing
- Basic error handling
- No user authentication
- No cloud sync
- Limited template library
- Basic code editor features

---

## 🎯 Success Criteria

### Must Have (Critical)
- ✅ Canvas with drag-and-drop sticky notes
- ✅ Chat interface with Bob
- ✅ Code generation working
- ✅ Sandbox preview functional
- ✅ Template selection working
- ✅ Export to desktop

### Should Have (High Priority)
- ✅ Responsive design
- ✅ Error handling
- ✅ Performance optimization
- ✅ Accessibility features

### Nice to Have (Medium Priority)
- ✅ Conversation history
- ✅ Template library expansion
- ✅ UI animations
- ✅ Keyboard shortcuts

---

## 📞 Communication Protocol

### Daily Standups
- **Morning** (Hour 0, 16, 28, 40): Sync on progress, blockers
- **Evening** (Hour 8, 24, 36, 46): Review completed tasks, plan next phase

### Handoff Points
- **FE-001 → FE-002/003**: Project setup complete
- **FE-006 → FE-007**: UI ready for backend integration
- **FE-010 → FE-011**: Prompt conversion ready for code generation
- **FE-020 → FE-021**: All features complete, ready for demo

### Blocker Resolution
- Immediate Slack notification for critical blockers
- Pair programming for complex issues
- Mock data/API for backend delays

---

## 🚨 Risk Mitigation

### Technical Risks
| Risk | Mitigation |
|------|------------|
| Backend API delays | Use mock API for development |
| Performance issues | Profile early, optimize incrementally |
| Browser compatibility | Test on major browsers from Phase 1 |
| Time overruns | Prioritize must-have features first |

### Demo Risks
| Risk | Mitigation |
|------|------------|
| Live demo failure | Record backup video |
| Network issues | Offline mode with mock data |
| Unexpected bugs | Thorough testing in Phase 4 |

---

## 📚 Additional Resources

### Design References
- IBM Carbon Design System: https://carbondesignsystem.com/
- Figma mockups: [Link to be added]
- Color palette: IBM Blue (#0f62fe), Gray (#393939)

### API Documentation
- Backend API docs: [Link to be added]
- IBM watsonx.ai docs: https://www.ibm.com/watsonx

### Learning Resources
- React DnD: https://react-dnd.github.io/react-dnd/
- Monaco Editor: https://microsoft.github.io/monaco-editor/
- Zustand: https://github.com/pmndrs/zustand

---

**Document Version**: 1.0  
**Last Updated**: 2026-05-16  
**Status**: Ready for Implementation  
**Total Estimated Time**: 48 hours