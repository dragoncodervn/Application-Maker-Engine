# IBM Bob App Engine - New Features

This document describes the newly implemented features for the IBM Bob App Engine Frontend.

## 🎯 Features Overview

### 1. TemplateSelector Component

**Location:** `src/components/TemplateSelector/`

A modal component that allows users to quickly start projects using pre-built templates.

**Features:**

- 6 pre-built templates covering common application types:
  - E-Commerce Platform
  - Task Management App
  - REST API Service
  - Mobile Application
  - Data Processing Pipeline
  - Machine Learning Model
- Category filtering (Web Application, Mobile Application, API Service, Data Processing, Machine Learning, DevOps)
- Search functionality to find templates by name or description
- Visual cards showing template details and component count
- One-click template application to canvas

**Usage:**

```typescript
import TemplateSelector from './components/TemplateSelector/TemplateSelector';

<TemplateSelector
  onSelectTemplate={(template) => handleTemplateSelect(template)}
  onClose={() => setShowTemplateSelector(false)}
/>
```

**Integration:**

- Accessible via "Templates" button in the main header
- Replaces current canvas content (with confirmation)
- Automatically populates canvas with template sticky notes

---

### 2. Sandbox Component

**Location:** `src/components/Sandbox/`

A live code preview component with iframe isolation for safe code execution.

**Features:**

- Live preview of generated code in isolated iframe
- Side-by-side view: preview on left, source code on right
- Support for multiple languages (HTML, JavaScript, TypeScript, Python, Java, etc.)
- Copy to clipboard functionality
- Download generated code as file
- Error handling and loading states
- Responsive design (stacks vertically on mobile)

**Usage:**

```typescript
import Sandbox from './components/Sandbox/Sandbox';

<Sandbox
  code={generatedCode}
  onClose={() => setShowSandbox(false)}
/>
```

**Security:**

- Uses iframe with `sandbox` attribute
- Restricts to `allow-scripts` and `allow-same-origin`
- Isolated execution environment

---

### 3. IBM watsonx.ai Integration

**Location:** `src/services/watsonxApi.ts`

Real IBM watsonx.ai API integration for AI-powered features.

**Features:**

- Chat interface powered by IBM Granite models
- Code generation using `ibm/granite-20b-code-instruct`
- Conversational AI using `ibm/granite-13b-chat-v2`
- Code explanation capabilities
- Automatic token caching and refresh
- Fallback to mock API when credentials not configured

**Configuration:**

Add to your `.env` file:

```env
VITE_WATSONX_API_KEY=your_api_key_here
VITE_WATSONX_PROJECT_ID=your_project_id_here
```

**API Methods:**

```typescript
// Send chat message
const response = await sendChatMessage(message, conversationHistory);

// Generate code
const code = await generateCode(prompt, language);

// Explain code
const explanation = await explainCode(code, language);

// Check if configured
const isConfigured = isWatsonxConfigured();
```

**Models Used:**

- **Chat:** `ibm/granite-13b-chat-v2` - Conversational AI assistant
- **Code Generation:** `ibm/granite-20b-code-instruct` - Code generation and completion
- **Code Explanation:** `ibm/granite-13b-chat-v2` - Code analysis and explanation

**Authentication:**

- Uses IBM Cloud IAM for authentication
- Automatic token caching and refresh
- Tokens cached for 55 minutes (5 min safety margin)

---

### 4. Export Functionality

**Location:** `src/services/exportService.ts`

Comprehensive project export in multiple formats.

**Supported Formats:**

- **JSON** - Complete project data with metadata
- **Markdown** - Human-readable documentation format
- **HTML** - Styled, standalone HTML document
- **PDF** - Export as HTML, then print to PDF (browser feature)

**Features:**

- Configurable export options:
  - Include/exclude metadata
  - Include/exclude timestamps
- Automatic filename generation with date
- Component organization and sorting
- Styled HTML output with embedded CSS
- Multiple project export support

**Usage:**

```typescript
import { exportProject, ExportFormat } from './services/exportService';

// Export single project
await exportProject(project, {
  format: 'json',
  includeMetadata: true,
  includeTimestamps: true,
});

// Export multiple projects
await exportMultipleProjects(projects, 'json');
```

**Export Options:**

```typescript
interface ExportOptions {
  format: 'json' | 'markdown' | 'html' | 'pdf';
  includeMetadata?: boolean;
  includeTimestamps?: boolean;
}
```

---

## 🔧 Technical Implementation

### State Management

**Canvas Store Updates:**

- Added `addStickyNoteWithData()` method for template loading
- Maintains existing `addStickyNote()` for manual creation

**Chat Store Updates:**

- Integrated watsonx.ai API with fallback to mock API
- Automatic detection of API configuration
- Error handling with user-friendly messages

### Component Integration

**MainLayout Updates:**

- Template selector modal integration
- Sandbox modal integration
- Export menu with dropdown
- State management for modals and menus

### Styling

All components include comprehensive SCSS styling:

- Responsive design (mobile, tablet, desktop)
- Smooth animations and transitions
- Accessible color schemes
- Consistent with IBM Carbon Design System principles

---

## 🚀 Getting Started

### 1. Install Dependencies

```bash
npm install
```

### 2. Configure Environment

Copy `.env.example` to `.env` and add your IBM watsonx.ai credentials:

```bash
cp .env.example .env
```

Edit `.env`:

```env
VITE_WATSONX_API_KEY=your_api_key_here
VITE_WATSONX_PROJECT_ID=your_project_id_here
```

### 3. Run Development Server

```bash
npm run dev
```

### 4. Access Features

- **Templates:** Click "Templates" button in header
- **Export:** Click "Export" button and select format
- **Chat:** Use chat sidebar (powered by watsonx.ai)
- **Code Preview:** Generated code automatically opens in Sandbox

---

## 📝 Usage Examples

### Using Templates

1. Click "Templates" button in header
2. Browse or search for a template
3. Click on a template card to apply it
4. Canvas is populated with template components

### Exporting Projects

1. Click "Export" button in header
2. Select desired format (JSON, Markdown, HTML)
3. File downloads automatically
4. For PDF: Export as HTML, then use browser's Print to PDF

### AI Chat

1. Open chat sidebar (if not already open)
2. Type your message or question
3. AI responds using IBM watsonx.ai (or mock API if not configured)
4. Conversation history maintained for context

### Code Preview

1. Generate code through chat or other means
2. Sandbox automatically opens with live preview
3. View preview on left, source code on right
4. Copy or download code as needed

---

## 🔒 Security Considerations

### Sandbox Isolation

- Code runs in isolated iframe
- Limited permissions via sandbox attribute
- No access to parent window or cookies

### API Security

- API keys stored in environment variables
- Never exposed in client-side code
- Token caching reduces API calls
- Automatic token refresh

### Data Privacy

- No data sent to external services without user action
- Local storage used for preferences only
- Export data stays on user's device

---

## 🐛 Troubleshooting

### watsonx.ai Not Working

**Issue:** Chat shows mock responses instead of AI responses

**Solution:**

1. Check `.env` file has correct credentials
2. Verify `VITE_WATSONX_API_KEY` and `VITE_WATSONX_PROJECT_ID` are set
3. Restart dev server after changing `.env`
4. Check browser console for error messages

### Templates Not Loading

**Issue:** Template selector shows empty or errors

**Solution:**

1. Check browser console for errors
2. Verify `TemplateSelector.tsx` is properly imported
3. Clear browser cache and reload

### Export Not Working

**Issue:** Export button doesn't download file

**Solution:**

1. Check browser's download settings
2. Verify pop-up blocker isn't blocking download
3. Check browser console for errors
4. Try different export format

### Sandbox Preview Not Showing

**Issue:** Code preview shows blank or loading forever

**Solution:**

1. Check if code has syntax errors
2. Verify iframe sandbox permissions
3. Check browser console for errors
4. Try refreshing the preview

---

## 📚 API Reference

### TemplateSelector Props

```typescript
interface TemplateSelectorProps {
  onSelectTemplate: (template: Template) => void;
  onClose: () => void;
}
```

### Sandbox Props

```typescript
interface SandboxProps {
  code: GeneratedCode | null;
  onClose: () => void;
}
```

### Export Service

```typescript
// Export single project
exportProject(
  project: Project,
  options?: ExportOptions
): Promise<void>

// Export multiple projects
exportMultipleProjects(
  projects: Project[],
  format?: ExportFormat
): Promise<void>
```

### watsonx.ai Service

```typescript
// Send chat message
sendChatMessage(
  message: string,
  conversationHistory?: Message[]
): Promise<ApiResponse<Message>>

// Generate code
generateCode(
  prompt: string,
  language?: string
): Promise<ApiResponse<GeneratedCode>>

// Explain code
explainCode(
  code: string,
  language: string
): Promise<ApiResponse<string>>

// Check configuration
isWatsonxConfigured(): boolean
```

---

## 🎨 Customization

### Adding New Templates

Edit `src/components/TemplateSelector/TemplateSelector.tsx`:

```typescript
const TEMPLATES: Template[] = [
  // ... existing templates
  {
    id: 'your-template-id',
    name: 'Your Template Name',
    description: 'Template description',
    category: 'Web Application',
    stickyNotes: [
      {
        content: 'Component 1',
        position: { x: 100, y: 100 },
        size: { width: 200, height: 150 },
        color: '#FFE5B4',
      },
      // ... more components
    ],
  },
];
```

### Customizing Export Formats

Edit `src/services/exportService.ts` to modify export templates or add new formats.

### Styling Components

Each component has its own SCSS file:

- `TemplateSelector.scss`
- `Sandbox.scss`
- `MainLayout.scss` (for export menu)

---

## 📄 License

Made with Bob - IBM watsonx.ai Powered Application Builder

---

## 🤝 Contributing

See [CONTRIBUTING.md](./CONTRIBUTING.md) for contribution guidelines.

---

## 📞 Support

For issues or questions:

1. Check this documentation
2. Review browser console for errors
3. Check `.env` configuration
4. Verify all dependencies are installed

---

**Last Updated:** 2026-05-16
