# IBM Bob App Engine - Application Structure

## Overview

The application now follows a **3-page hybrid structure** as requested:

1. **Landing Page** - Project creation
2. **Blueprint/Ideal Tab** - Canvas with sticky notes for planning
3. **Sandbox Tab** - Live coding environment

---

## Page Flow

### 1. Landing Page (`LandingPage.tsx`)

**Purpose**: Entry point where users create new projects

**Features**:

- Welcome screen with feature showcase
- "Create New Project" button
- Modal form for project creation:
  - Project Name (required)
  - Project Description (optional)
- Creates a new `Project` object and navigates to workspace

**User Journey**:

```
User lands on page → Clicks "Create New Project" → Fills form → Project created → Enters Workspace
```

---

### 2. Workspace Page (`WorkspacePage.tsx`)

**Purpose**: Main working environment with two tabs

#### Tab 1: Blueprint / Ideal (Canvas)

- **Infinite canvas** with sticky notes
- **Drag & drop** functionality
- **Zoom and pan** controls
- **AI Chat sidebar** for assistance
- **Template selector** for quick starts
- Perfect for **brainstorming and planning**

#### Tab 2: Sandbox

- **Code editor** with syntax highlighting
- **Live preview** iframe
- **Multiple language support**:
  - HTML
  - JavaScript
  - TypeScript
  - CSS
  - Python
- **Real-time code execution**
- Perfect for **testing and prototyping**

**Common Features** (available in both tabs):

- Project title editing
- Template selector
- Save functionality
- Export options (JSON, Markdown, HTML)
- AI Chat sidebar (toggle on/off)
- Back to Landing button

---

## Component Structure

```
App.tsx (Root)
├── LandingPage.tsx
│   └── Project Creation Modal
│
└── WorkspacePage.tsx
    ├── Header (Navigation & Actions)
    ├── Tab Navigation (Blueprint | Sandbox)
    ├── Main Content Area
    │   ├── Canvas (Blueprint Tab)
    │   │   └── StickyNote components
    │   └── Sandbox (Sandbox Tab)
    │       ├── Code Editor
    │       └── Live Preview
    └── Chat Sidebar (Optional)
        └── ChatInterface
```

---

## Key Features

### Landing Page

✅ Clean, modern welcome screen
✅ Feature showcase with icons
✅ "How It Works" section
✅ Modal-based project creation
✅ Form validation

### Workspace - Blueprint Tab

✅ Infinite canvas for sticky notes
✅ Drag, zoom, and pan controls
✅ Color-coded notes
✅ Template system
✅ AI chat integration

### Workspace - Sandbox Tab

✅ Multi-language code editor
✅ Live preview with iframe
✅ Error handling
✅ Clear/reset functionality
✅ Syntax highlighting (via Monaco-style textarea)

### Shared Features

✅ Project title editing
✅ Auto-save capability
✅ Export functionality
✅ Responsive design
✅ Smooth animations

---

## User Workflow

### Creating a Project

1. User visits the landing page
2. Clicks "Create New Project"
3. Enters project name (required)
4. Optionally adds description
5. Clicks "Create Project"
6. Automatically enters workspace with Blueprint tab active

### Working in Blueprint Tab

1. Double-click canvas to create sticky notes
2. Drag notes to organize ideas
3. Use chat to get AI assistance
4. Apply templates for quick starts
5. Switch to Sandbox tab when ready to code

### Working in Sandbox Tab

1. Select programming language
2. Write code in the editor
3. See live preview automatically
4. Test and iterate quickly
5. Switch back to Blueprint for planning

### Saving & Exporting

1. Click "Save" to persist locally
2. Click "Export" for multiple formats:
   - JSON (data structure)
   - Markdown (documentation)
   - HTML (web page)

---

## Technical Implementation

### State Management

- **App-level state**: Current project (null = landing, object = workspace)
- **Workspace state**: Active tab, chat visibility, project details
- **Canvas state**: Sticky notes (via Zustand store)
- **Sandbox state**: Code, language, preview

### Navigation

- **Landing → Workspace**: Via project creation
- **Workspace → Landing**: Via "Back" button (with confirmation)
- **Blueprint ↔ Sandbox**: Via tab switching (instant)

### Data Flow

```
Landing Page
    ↓ (creates Project object)
Workspace Page
    ↓ (manages)
├── Blueprint Tab (reads/writes sticky notes)
└── Sandbox Tab (manages code state)
```

---

## File Structure

```
src/
├── App.tsx                          # Root component with routing logic
├── components/
│   ├── Landing/
│   │   ├── LandingPage.tsx         # Landing page with project creation
│   │   └── LandingPage.scss        # Landing page styles + modal
│   ├── Workspace/
│   │   ├── WorkspacePage.tsx       # Main workspace with tabs
│   │   └── WorkspacePage.scss      # Workspace styles
│   ├── Canvas/
│   │   ├── Canvas.tsx              # Infinite canvas component
│   │   └── Canvas.scss
│   ├── StickyNote/
│   │   ├── StickyNote.tsx          # Individual sticky note
│   │   └── StickyNote.scss
│   ├── Chat/
│   │   ├── ChatInterface.tsx       # AI chat sidebar
│   │   └── ChatInterface.scss
│   └── ... (other components)
└── types/
    └── index.ts                     # TypeScript definitions
```

---

## Next Steps

### Recommended Enhancements

1. **Persistence**: Add localStorage/backend integration
2. **Project List**: Show recent projects on landing page
3. **Collaboration**: Multi-user support
4. **Version Control**: Track project history
5. **Code Export**: Export sandbox code to files
6. **AI Integration**: Connect to IBM Watson AI
7. **Templates**: Add more pre-built templates
8. **Themes**: Dark/light mode support

---

## Summary

The app now has a clear **3-page structure**:

1. **Landing Page** → Create projects
2. **Blueprint Tab** → Plan with sticky notes
3. **Sandbox Tab** → Code and test

This structure provides a **logical workflow** from ideation to implementation, with AI assistance available throughout the process.

---

_Made with Bob_ 🤖
