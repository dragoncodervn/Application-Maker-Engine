# Sandbox Live Review App - Implementation Plan

## Overview

Transform the current Sandbox tab into a comprehensive testing/staging environment where users can interact with generated apps, test functionality, and provide feedback before deployment - similar to a pre-production review system.

## Current State Analysis

### Existing Components

1. **SANDBOX_PREVIEW_FE/** - Standalone Monaco-based code editor with live preview
   - [`index.html`](SANDBOX_PREVIEW_FE/index.html:1) - Full-featured sandbox UI
   - [`main.js`](SANDBOX_PREVIEW_FE/main.js:1) - SandboxEnvironment class with editor/preview
   - [`main.css`](SANDBOX_PREVIEW_FE/main.css:1) - VS Code-inspired dark theme

2. **React Components**
   - [`Sandbox.tsx`](src/components/Sandbox/Sandbox.tsx:1) - Modal sandbox with iframe preview
   - [`SandboxPage.tsx`](src/components/Sandbox/SandboxPage.tsx:1) - Standalone sandbox page

### Current Capabilities

- ✅ Live code editing with Monaco Editor
- ✅ Real-time preview in sandboxed iframe
- ✅ Multi-file support (HTML, CSS, JS)
- ✅ Console output capture
- ✅ Code formatting and syntax highlighting
- ✅ Responsive preview (mobile/tablet/desktop)

### Missing Features (To Be Added)

- ❌ Testing/staging environment mode
- ❌ User interaction recording
- ❌ Feedback collection system
- ❌ Issue tracking and bug reporting
- ❌ Test results dashboard
- ❌ Deployment approval workflow
- ❌ Version comparison
- ❌ Performance monitoring
- ❌ Review history
- ❌ Export review reports

---

## Architecture Design

### System Components

```mermaid
graph TB
    A[Sandbox Tab] --> B[Review Mode Toggle]
    B --> C[Testing Environment]
    B --> D[Development Mode]

    C --> E[Interactive Preview]
    C --> F[Feedback Panel]
    C --> G[Test Controls]

    E --> H[Iframe Sandbox]
    E --> I[Interaction Recorder]
    E --> J[Performance Monitor]

    F --> K[Issue Tracker]
    F --> L[Comment System]
    F --> M[Screenshot Tool]

    G --> N[Test Checklist]
    G --> O[Approval Workflow]
    G --> P[Version Compare]

    K --> Q[Review Session Store]
    L --> Q
    N --> Q
    O --> Q
```

### Data Models

#### ReviewSession

```typescript
interface ReviewSession {
  id: string;
  projectId: string;
  version: string;
  status: 'in-progress' | 'approved' | 'rejected' | 'needs-changes';
  createdAt: Date;
  updatedAt: Date;
  reviewer: {
    id: string;
    name: string;
  };
  testResults: TestResult[];
  feedback: Feedback[];
  issues: Issue[];
  performanceMetrics: PerformanceMetrics;
  approvalChecklist: ChecklistItem[];
}
```

#### TestResult

```typescript
interface TestResult {
  id: string;
  testName: string;
  category: 'functionality' | 'ui' | 'performance' | 'accessibility';
  status: 'pass' | 'fail' | 'warning' | 'skipped';
  description: string;
  timestamp: Date;
  evidence?: {
    screenshot?: string;
    recording?: string;
    logs?: string[];
  };
}
```

#### Feedback

```typescript
interface Feedback {
  id: string;
  type: 'comment' | 'suggestion' | 'praise';
  content: string;
  location?: {
    element?: string;
    coordinates?: { x: number; y: number };
    screenshot?: string;
  };
  priority: 'low' | 'medium' | 'high';
  timestamp: Date;
  resolved: boolean;
}
```

#### Issue

```typescript
interface Issue {
  id: string;
  title: string;
  description: string;
  severity: 'critical' | 'major' | 'minor' | 'trivial';
  category: 'bug' | 'ui-issue' | 'performance' | 'accessibility' | 'security';
  status: 'open' | 'in-progress' | 'resolved' | 'wont-fix';
  stepsToReproduce: string[];
  expectedBehavior: string;
  actualBehavior: string;
  screenshot?: string;
  consoleErrors?: string[];
  timestamp: Date;
}
```

#### PerformanceMetrics

```typescript
interface PerformanceMetrics {
  loadTime: number;
  firstContentfulPaint: number;
  largestContentfulPaint: number;
  timeToInteractive: number;
  totalBlockingTime: number;
  cumulativeLayoutShift: number;
  memoryUsage: {
    jsHeapSize: number;
    totalJSHeapSize: number;
    usedJSHeapSize: number;
  };
  consoleErrors: number;
  consoleWarnings: number;
  networkRequests: number;
}
```

#### ChecklistItem

```typescript
interface ChecklistItem {
  id: string;
  category: 'functionality' | 'ui' | 'performance' | 'accessibility' | 'security';
  description: string;
  checked: boolean;
  required: boolean;
  notes?: string;
}
```

---

## Component Structure

### 1. LiveReviewApp Component

**Location:** `src/components/Sandbox/LiveReviewApp.tsx`

Main container component that orchestrates the review experience.

**Features:**

- Mode switching (Development vs Review)
- Session management
- State coordination between sub-components

**Props:**

```typescript
interface LiveReviewAppProps {
  code: GeneratedCode;
  projectId: string;
  onApprove: (session: ReviewSession) => void;
  onReject: (session: ReviewSession) => void;
  onSaveSession: (session: ReviewSession) => void;
}
```

### 2. TestingEnvironment Component

**Location:** `src/components/Sandbox/TestingEnvironment.tsx`

Enhanced iframe preview with interaction recording and monitoring.

**Features:**

- Isolated iframe sandbox
- Interaction event capture (clicks, inputs, navigation)
- Console log interception
- Performance metrics collection
- Screenshot capture
- Responsive device simulation

### 3. FeedbackPanel Component

**Location:** `src/components/Sandbox/FeedbackPanel.tsx`

Collapsible side panel for collecting feedback and reporting issues.

**Features:**

- Comment system with rich text
- Issue creation form
- Screenshot annotation tool
- Priority/severity selection
- Category tagging
- Feedback history

### 4. TestControls Component

**Location:** `src/components/Sandbox/TestControls.tsx`

Toolbar with testing and approval controls.

**Features:**

- Start/stop review session
- Run automated tests
- Capture screenshot
- Record interactions
- Approve/reject buttons
- Export review report

### 5. IssueTracker Component

**Location:** `src/components/Sandbox/IssueTracker.tsx`

Issue management interface.

**Features:**

- Issue list with filtering
- Issue detail view
- Status management
- Severity indicators
- Search and sort

### 6. TestResultsDashboard Component

**Location:** `src/components/Sandbox/TestResultsDashboard.tsx`

Visual dashboard showing test results and metrics.

**Features:**

- Test status overview (pass/fail counts)
- Performance metrics charts
- Console error summary
- Accessibility score
- Test coverage visualization

### 7. DeploymentApproval Component

**Location:** `src/components/Sandbox/DeploymentApproval.tsx`

Approval workflow with checklist.

**Features:**

- Pre-deployment checklist
- Required vs optional checks
- Approval signatures
- Rejection reasons
- Approval history

### 8. VersionComparison Component

**Location:** `src/components/Sandbox/VersionComparison.tsx`

Side-by-side comparison of versions.

**Features:**

- Split-screen preview
- Code diff viewer
- Visual regression detection
- Change highlights

### 9. SessionRecorder Component

**Location:** `src/components/Sandbox/SessionRecorder.tsx`

Records and replays user interactions.

**Features:**

- Event recording (clicks, inputs, scrolls)
- Playback controls
- Timeline scrubbing
- Export recording data

### 10. PerformanceMonitor Component

**Location:** `src/components/Sandbox/PerformanceMonitor.tsx`

Real-time performance monitoring.

**Features:**

- Load time tracking
- Memory usage graphs
- Network request monitoring
- Console error tracking
- Performance score calculation

### 11. ReviewHistory Component

**Location:** `src/components/Sandbox/ReviewHistory.tsx`

Historical view of all review sessions.

**Features:**

- Session list with filters
- Session detail view
- Comparison between sessions
- Trend analysis

### 12. ExportReview Component

**Location:** `src/components/Sandbox/ExportReview.tsx`

Export review data in various formats.

**Features:**

- PDF report generation
- JSON data export
- CSV export for metrics
- Shareable review links

---

## Implementation Phases

### Phase 1: Foundation (Core Infrastructure)

**Duration:** 2-3 days

1. Create type definitions in [`src/types/review.ts`](src/types/review.ts:1)
2. Set up review state management in [`src/store/reviewStore.ts`](src/store/reviewStore.ts:1)
3. Create base LiveReviewApp component structure
4. Implement ReviewSession management system

**Deliverables:**

- Type definitions for all review entities
- Zustand store for review state
- Basic LiveReviewApp shell component
- Session CRUD operations

### Phase 2: Testing Environment (Interactive Preview)

**Duration:** 3-4 days

1. Build enhanced TestingEnvironment component
2. Implement interaction recording system
3. Add screenshot capture functionality
4. Integrate performance monitoring
5. Add console log interception

**Deliverables:**

- Fully functional testing iframe
- Interaction event capture
- Screenshot tool
- Performance metrics collection
- Console monitoring

### Phase 3: Feedback System (User Input)

**Duration:** 2-3 days

1. Create FeedbackPanel component
2. Implement IssueTracker component
3. Add comment system with rich text
4. Build screenshot annotation tool
5. Create issue creation forms

**Deliverables:**

- Feedback collection UI
- Issue tracking system
- Comment threads
- Screenshot annotations
- Priority/severity tagging

### Phase 4: Test Results & Monitoring (Analytics)

**Duration:** 2-3 days

1. Build TestResultsDashboard component
2. Implement PerformanceMonitor component
3. Create automated test runner
4. Add accessibility checker
5. Build metrics visualization

**Deliverables:**

- Test results dashboard
- Performance charts
- Automated test execution
- Accessibility scoring
- Metrics visualization

### Phase 5: Approval Workflow (Deployment Gate)

**Duration:** 2-3 days

1. Create DeploymentApproval component
2. Build approval checklist system
3. Implement approval/rejection workflow
4. Add version comparison feature
5. Create approval history

**Deliverables:**

- Approval checklist UI
- Workflow state machine
- Version comparison tool
- Approval tracking
- Rejection reasons

### Phase 6: Advanced Features (Enhancement)

**Duration:** 3-4 days

1. Implement SessionRecorder component
2. Build ReviewHistory component
3. Create VersionComparison component
4. Add ExportReview functionality
5. Implement session replay

**Deliverables:**

- Session recording/playback
- Review history browser
- Version diff viewer
- PDF/JSON export
- Replay functionality

### Phase 7: Integration & Polish (Finalization)

**Duration:** 2-3 days

1. Integrate with existing Sandbox components
2. Update SandboxPage with review mode
3. Add TestControls toolbar
4. Polish UI/UX
5. Add keyboard shortcuts
6. Implement responsive design

**Deliverables:**

- Fully integrated review system
- Polished UI
- Keyboard shortcuts
- Mobile-responsive design
- User documentation

### Phase 8: Testing & Documentation (Quality Assurance)

**Duration:** 2-3 days

1. End-to-end testing
2. User acceptance testing
3. Performance optimization
4. Create user documentation
5. Create developer documentation

**Deliverables:**

- Tested review workflow
- Performance benchmarks
- User guide
- API documentation
- Code comments

---

## UI/UX Design

### Layout Structure

```
┌─────────────────────────────────────────────────────────────┐
│ Toolbar: [Dev Mode | Review Mode] [Session: #123] [Export] │
├─────────────────────────────────────────────────────────────┤
│                                                               │
│  ┌──────────────────────────┐  ┌─────────────────────────┐ │
│  │                          │  │  Feedback Panel         │ │
│  │   Testing Environment    │  │  ┌───────────────────┐ │ │
│  │   (Interactive Preview)  │  │  │ Comments          │ │ │
│  │                          │  │  │ - Add comment     │ │ │
│  │   [App Preview Here]     │  │  │ - View threads    │ │ │
│  │                          │  │  └───────────────────┘ │ │
│  │                          │  │  ┌───────────────────┐ │ │
│  │                          │  │  │ Issues            │ │ │
│  │                          │  │  │ - Report bug      │ │ │
│  │                          │  │  │ - View issues     │ │ │
│  └──────────────────────────┘  │  └───────────────────┘ │ │
│                                 │  ┌───────────────────┐ │ │
│  ┌──────────────────────────┐  │  │ Test Results      │ │ │
│  │ Performance Metrics      │  │  │ ✓ 12 passed       │ │ │
│  │ Load: 1.2s | Memory: 45MB│  │  │ ✗ 2 failed        │ │ │
│  │ Errors: 0 | Warnings: 3  │  │  │ ⚠ 3 warnings      │ │ │
│  └──────────────────────────┘  │  └───────────────────┘ │ │
│                                 └─────────────────────────┘ │
│                                                               │
│  ┌──────────────────────────────────────────────────────┐  │
│  │ Approval Checklist                                    │  │
│  │ ☑ Functionality tested    ☑ UI reviewed              │  │
│  │ ☑ Performance acceptable  ☐ Accessibility checked    │  │
│  │ [Approve] [Request Changes] [Reject]                 │  │
│  └──────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────┘
```

### Color Scheme (Extending Current Theme)

```css
/* Review-specific colors */
--review-success: #4ec9b0;
--review-warning: #dcdcaa;
--review-error: #f48771;
--review-info: #4fc1ff;
--review-pending: #c586c0;
--review-approved: #4ec9b0;
--review-rejected: #f48771;
```

### Key Interactions

1. **Mode Toggle:** Switch between Development and Review modes
2. **Add Comment:** Click anywhere on preview to add contextual comment
3. **Report Issue:** Quick issue creation with auto-captured context
4. **Screenshot:** Capture current state with annotation tools
5. **Approve/Reject:** Final approval with required checklist completion
6. **Export Report:** Generate comprehensive review report

---

## Technical Considerations

### Performance

- Lazy load review components when entering review mode
- Debounce performance metric collection
- Use virtual scrolling for large issue/feedback lists
- Optimize screenshot capture (compress images)
- Cache review sessions in IndexedDB

### Security

- Sanitize all user input (comments, issue descriptions)
- Sandbox iframe with strict CSP
- Validate file uploads (screenshots)
- Rate limit API calls
- Encrypt sensitive review data

### Accessibility

- Keyboard navigation for all controls
- ARIA labels for screen readers
- Focus management in modals
- High contrast mode support
- Keyboard shortcuts documentation

### Browser Compatibility

- Test in Chrome, Firefox, Safari, Edge
- Polyfills for older browsers
- Graceful degradation for unsupported features
- Mobile browser testing

### Data Persistence

- Store review sessions in IndexedDB
- Auto-save draft feedback
- Sync with backend API
- Export/import review data
- Version control integration

---

## API Endpoints (Backend Requirements)

### Review Sessions

```
POST   /api/review-sessions          - Create new review session
GET    /api/review-sessions/:id      - Get review session
PUT    /api/review-sessions/:id      - Update review session
DELETE /api/review-sessions/:id      - Delete review session
GET    /api/review-sessions           - List review sessions
```

### Feedback

```
POST   /api/feedback                  - Create feedback
GET    /api/feedback/:id              - Get feedback
PUT    /api/feedback/:id              - Update feedback
DELETE /api/feedback/:id              - Delete feedback
GET    /api/review-sessions/:id/feedback - List session feedback
```

### Issues

```
POST   /api/issues                    - Create issue
GET    /api/issues/:id                - Get issue
PUT    /api/issues/:id                - Update issue
DELETE /api/issues/:id                - Delete issue
GET    /api/review-sessions/:id/issues - List session issues
```

### Test Results

```
POST   /api/test-results              - Create test result
GET    /api/test-results/:id          - Get test result
GET    /api/review-sessions/:id/test-results - List session test results
```

### Exports

```
GET    /api/review-sessions/:id/export/pdf  - Export as PDF
GET    /api/review-sessions/:id/export/json - Export as JSON
GET    /api/review-sessions/:id/export/csv  - Export metrics as CSV
```

---

## Success Metrics

### User Experience

- Time to complete review: < 10 minutes
- Issue reporting time: < 2 minutes
- Approval workflow completion: < 5 minutes
- User satisfaction score: > 4.5/5

### Technical Performance

- Page load time: < 2 seconds
- Interaction recording overhead: < 5%
- Screenshot capture time: < 1 second
- Export generation time: < 5 seconds

### Quality Metrics

- Bug detection rate: > 80%
- False positive rate: < 10%
- Review completion rate: > 90%
- Deployment approval rate: > 85%

---

## Future Enhancements

### Phase 2 Features (Post-MVP)

1. **AI-Powered Testing**
   - Automated test generation
   - Visual regression detection
   - Accessibility issue detection
   - Performance optimization suggestions

2. **Collaboration Features**
   - Real-time multi-user review
   - Live cursors and annotations
   - Chat integration
   - @mentions in comments

3. **Advanced Analytics**
   - Review time tracking
   - Issue trend analysis
   - Performance benchmarking
   - Quality score calculation

4. **Integration Ecosystem**
   - GitHub/GitLab integration
   - Jira/Linear issue sync
   - Slack/Teams notifications
   - CI/CD pipeline integration

5. **Mobile App**
   - Native iOS/Android apps
   - Mobile-optimized review UI
   - Push notifications
   - Offline review capability

---

## Conclusion

This plan transforms the Sandbox tab into a comprehensive pre-production review system that enables thorough testing, feedback collection, and deployment approval. The phased approach ensures steady progress while maintaining code quality and user experience.

**Total Estimated Timeline:** 18-25 days (3.5-5 weeks)

**Key Benefits:**

- ✅ Catch bugs before deployment
- ✅ Structured feedback collection
- ✅ Performance monitoring
- ✅ Approval workflow
- ✅ Review history and analytics
- ✅ Export capabilities

**Next Steps:**

1. Review and approve this plan
2. Set up development environment
3. Begin Phase 1 implementation
4. Schedule regular progress reviews
