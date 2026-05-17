# Sandbox Live Review App - Architecture Diagram

## System Architecture Overview

```mermaid
graph TB
    subgraph "User Interface Layer"
        A[SandboxPage] --> B{Mode Selector}
        B -->|Development| C[Development Mode]
        B -->|Review| D[LiveReviewApp]
    end

    subgraph "LiveReviewApp Component"
        D --> E[TestingEnvironment]
        D --> F[FeedbackPanel]
        D --> G[TestControls]
        D --> H[TestResultsDashboard]
    end

    subgraph "Testing Environment"
        E --> I[Preview Iframe]
        E --> J[InteractionRecorder]
        E --> K[PerformanceMonitor]
        E --> L[ConsoleCapture]
    end

    subgraph "Feedback System"
        F --> M[CommentThread]
        F --> N[IssueTracker]
        F --> O[ScreenshotTool]
        F --> P[AnnotationEditor]
    end

    subgraph "Test Controls"
        G --> Q[SessionManager]
        G --> R[TestRunner]
        G --> S[ApprovalWorkflow]
        G --> T[ExportReview]
    end

    subgraph "Dashboard & Analytics"
        H --> U[TestResults]
        H --> V[PerformanceMetrics]
        H --> W[IssuesSummary]
        H --> X[ApprovalChecklist]
    end

    subgraph "State Management"
        Y[ReviewStore] --> D
        Y --> E
        Y --> F
        Y --> G
        Y --> H
    end

    subgraph "Data Persistence"
        Z[IndexedDB] --> Y
        AA[Backend API] --> Y
    end

    subgraph "Additional Features"
        AB[SessionRecorder] --> E
        AC[VersionComparison] --> D
        AD[ReviewHistory] --> D
    end
```

## Component Hierarchy

```
LiveReviewApp
├── Header
│   ├── ModeToggle (Dev/Review)
│   ├── SessionInfo
│   └── ExportButton
├── MainContent
│   ├── TestingEnvironment (60% width)
│   │   ├── PreviewIframe
│   │   ├── DeviceSimulator
│   │   ├── InteractionOverlay
│   │   └── PerformanceBar
│   └── FeedbackPanel (40% width)
│       ├── TabNavigation
│       │   ├── Comments Tab
│       │   ├── Issues Tab
│       │   └── Tests Tab
│       ├── CommentList
│       ├── IssueList
│       └── TestResultsList
├── BottomPanel
│   ├── TestResultsDashboard
│   │   ├── MetricsCards
│   │   ├── ConsoleOutput
│   │   └── NetworkActivity
│   └── ApprovalSection
│       ├── Checklist
│       └── ApprovalButtons
└── Modals
    ├── IssueCreationModal
    ├── ScreenshotAnnotationModal
    ├── ExportReviewModal
    └── VersionComparisonModal
```

## Data Flow Diagram

```mermaid
sequenceDiagram
    participant User
    participant UI as LiveReviewApp
    participant Store as ReviewStore
    participant Recorder as InteractionRecorder
    participant Monitor as PerformanceMonitor
    participant API as Backend API

    User->>UI: Enter Review Mode
    UI->>Store: Initialize Review Session
    Store->>API: Create Session
    API-->>Store: Session ID

    User->>UI: Interact with Preview
    UI->>Recorder: Capture Interaction
    Recorder->>Store: Store Event

    UI->>Monitor: Collect Metrics
    Monitor->>Store: Update Metrics

    User->>UI: Add Comment
    UI->>Store: Add Feedback
    Store->>API: Save Feedback

    User->>UI: Report Issue
    UI->>Store: Create Issue
    Store->>API: Save Issue

    User->>UI: Run Tests
    UI->>Store: Execute Tests
    Store->>API: Save Results

    User->>UI: Approve/Reject
    UI->>Store: Update Session Status
    Store->>API: Finalize Session
    API-->>Store: Confirmation
    Store-->>UI: Update UI
    UI-->>User: Show Success
```

## State Management Structure

```typescript
// ReviewStore Structure
interface ReviewStoreState {
  // Current session
  currentSession: ReviewSession | null;

  // UI state
  mode: 'development' | 'review';
  activeTab: 'comments' | 'issues' | 'tests';
  isPanelOpen: boolean;

  // Testing state
  isRecording: boolean;
  recordedEvents: InteractionEvent[];
  performanceMetrics: PerformanceMetrics;
  consoleMessages: ConsoleMessage[];

  // Feedback state
  comments: Feedback[];
  issues: Issue[];
  testResults: TestResult[];

  // Approval state
  checklist: ChecklistItem[];
  approvalStatus: 'pending' | 'approved' | 'rejected';

  // History
  sessions: ReviewSession[];

  // Actions
  startSession: (projectId: string) => Promise<void>;
  endSession: () => Promise<void>;
  addComment: (comment: Feedback) => Promise<void>;
  createIssue: (issue: Issue) => Promise<void>;
  updateTestResult: (result: TestResult) => Promise<void>;
  approveSession: () => Promise<void>;
  rejectSession: (reason: string) => Promise<void>;
  exportSession: (format: 'pdf' | 'json') => Promise<void>;
}
```

## File Structure

```
src/
├── components/
│   └── Sandbox/
│       ├── LiveReview/
│       │   ├── LiveReviewApp.tsx
│       │   ├── LiveReviewApp.scss
│       │   ├── TestingEnvironment/
│       │   │   ├── TestingEnvironment.tsx
│       │   │   ├── TestingEnvironment.scss
│       │   │   ├── PreviewIframe.tsx
│       │   │   ├── InteractionRecorder.tsx
│       │   │   ├── PerformanceMonitor.tsx
│       │   │   └── ConsoleCapture.tsx
│       │   ├── FeedbackPanel/
│       │   │   ├── FeedbackPanel.tsx
│       │   │   ├── FeedbackPanel.scss
│       │   │   ├── CommentThread.tsx
│       │   │   ├── IssueTracker.tsx
│       │   │   ├── ScreenshotTool.tsx
│       │   │   └── AnnotationEditor.tsx
│       │   ├── TestControls/
│       │   │   ├── TestControls.tsx
│       │   │   ├── TestControls.scss
│       │   │   ├── SessionManager.tsx
│       │   │   ├── TestRunner.tsx
│       │   │   ├── ApprovalWorkflow.tsx
│       │   │   └── ExportReview.tsx
│       │   ├── Dashboard/
│       │   │   ├── TestResultsDashboard.tsx
│       │   │   ├── TestResultsDashboard.scss
│       │   │   ├── MetricsCards.tsx
│       │   │   ├── PerformanceCharts.tsx
│       │   │   └── IssuesSummary.tsx
│       │   ├── Advanced/
│       │   │   ├── SessionRecorder.tsx
│       │   │   ├── VersionComparison.tsx
│       │   │   ├── ReviewHistory.tsx
│       │   │   └── SessionReplay.tsx
│       │   └── Modals/
│       │       ├── IssueCreationModal.tsx
│       │       ├── ScreenshotAnnotationModal.tsx
│       │       ├── ExportReviewModal.tsx
│       │       └── VersionComparisonModal.tsx
│       ├── Sandbox.tsx (existing)
│       ├── SandboxPage.tsx (to be updated)
│       └── ...
├── store/
│   ├── reviewStore.ts
│   └── ...
├── types/
│   ├── review.ts
│   └── ...
├── services/
│   ├── reviewApi.ts
│   ├── performanceService.ts
│   ├── recordingService.ts
│   └── exportService.ts (to be updated)
└── utils/
    ├── reviewHelpers.ts
    ├── performanceUtils.ts
    └── ...
```

## Integration Points

### 1. SandboxPage Integration

```typescript
// Update SandboxPage.tsx to include review mode
const SandboxPage: React.FC<SandboxPageProps> = ({ onNavigate }) => {
  const [mode, setMode] = useState<'development' | 'review'>('development');
  const [code, setCode] = useState<string>('');

  return (
    <div className="sandbox-page">
      <Header>
        <ModeToggle value={mode} onChange={setMode} />
      </Header>

      {mode === 'development' ? (
        <DevelopmentMode code={code} onCodeChange={setCode} />
      ) : (
        <LiveReviewApp code={code} />
      )}
    </div>
  );
};
```

### 2. Existing Sandbox Component Integration

```typescript
// Reuse existing Sandbox.tsx preview logic
import { createPreviewDocument } from './Sandbox';

// In TestingEnvironment.tsx
const TestingEnvironment: React.FC = ({ code }) => {
  const previewDoc = createPreviewDocument(code);
  // ... rest of implementation
};
```

### 3. Store Integration

```typescript
// Connect to existing stores
import { useCanvasStore } from '../../store/canvasStore';
import { useChatStore } from '../../store/chatStore';
import { useReviewStore } from '../../store/reviewStore';

// Share project context
const projectId = useCanvasStore((state) => state.currentProject?.id);
```

## Technology Stack

### Core Technologies

- **React 18+** - UI framework
- **TypeScript** - Type safety
- **Zustand** - State management
- **SCSS** - Styling
- **Monaco Editor** - Code editing (existing)

### New Dependencies

- **html2canvas** - Screenshot capture
- **jspdf** - PDF export
- **chart.js** / **recharts** - Performance charts
- **react-beautiful-dnd** - Drag-and-drop for checklists
- **date-fns** - Date formatting
- **lodash** - Utility functions

### Browser APIs

- **Performance API** - Metrics collection
- **IntersectionObserver** - Viewport tracking
- **MutationObserver** - DOM change detection
- **IndexedDB** - Local storage
- **Blob API** - File handling

## Security Considerations

### Iframe Sandbox

```html
<iframe
  sandbox="allow-scripts allow-same-origin allow-forms"
  csp="default-src 'self'; script-src 'unsafe-inline' 'unsafe-eval';"
/>
```

### Input Sanitization

```typescript
import DOMPurify from 'dompurify';

const sanitizeInput = (input: string): string => {
  return DOMPurify.sanitize(input, {
    ALLOWED_TAGS: ['b', 'i', 'em', 'strong', 'a', 'p', 'br'],
    ALLOWED_ATTR: ['href', 'target'],
  });
};
```

### API Security

- JWT authentication
- Rate limiting
- CORS configuration
- Input validation
- XSS prevention

## Performance Optimization

### Code Splitting

```typescript
// Lazy load review components
const LiveReviewApp = lazy(() => import('./LiveReview/LiveReviewApp'));
const SessionRecorder = lazy(() => import('./Advanced/SessionRecorder'));
```

### Memoization

```typescript
// Memoize expensive computations
const performanceScore = useMemo(() => {
  return calculatePerformanceScore(metrics);
}, [metrics]);
```

### Virtual Scrolling

```typescript
// For large lists
import { FixedSizeList } from 'react-window';

<FixedSizeList
  height={600}
  itemCount={issues.length}
  itemSize={80}
>
  {IssueRow}
</FixedSizeList>
```

## Testing Strategy

### Unit Tests

- Component rendering
- State management
- Utility functions
- API services

### Integration Tests

- User workflows
- Component interactions
- API integration
- State synchronization

### E2E Tests

- Complete review workflow
- Approval process
- Export functionality
- Session management

## Deployment Considerations

### Build Configuration

```json
{
  "scripts": {
    "build:review": "vite build --mode review",
    "preview:review": "vite preview --mode review"
  }
}
```

### Environment Variables

```env
VITE_REVIEW_API_URL=https://api.example.com/review
VITE_ENABLE_REVIEW_MODE=true
VITE_MAX_SESSION_DURATION=3600000
VITE_MAX_SCREENSHOT_SIZE=5242880
```

### Feature Flags

```typescript
const FEATURE_FLAGS = {
  enableReviewMode: true,
  enableSessionRecording: true,
  enableVersionComparison: false, // Coming soon
  enableAITesting: false, // Future feature
};
```

## Monitoring & Analytics

### Metrics to Track

- Review session duration
- Issues reported per session
- Approval/rejection rate
- Time to approval
- Performance score trends
- User engagement

### Error Tracking

- Sentry integration
- Console error capture
- API error logging
- User action tracking

## Accessibility

### WCAG 2.1 AA Compliance

- Keyboard navigation
- Screen reader support
- Color contrast ratios
- Focus indicators
- ARIA labels

### Keyboard Shortcuts

- `Ctrl+R` - Start review
- `Ctrl+C` - Add comment
- `Ctrl+I` - Report issue
- `Ctrl+S` - Save session
- `Ctrl+E` - Export review
- `Esc` - Close modals

## Conclusion

This architecture provides a scalable, maintainable foundation for the Live Review App. The modular design allows for incremental development and easy testing, while the clear separation of concerns ensures code quality and reusability.
