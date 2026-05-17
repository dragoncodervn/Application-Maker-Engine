# Sandbox Live Review App - Quick Start Guide

## Getting Started

This guide will help you begin implementing the Live Review App feature for the Sandbox tab.

## Prerequisites

- Node.js 18+ installed
- Familiarity with React, TypeScript, and Zustand
- Understanding of the existing codebase structure

## Step 1: Install Dependencies

```bash
npm install --save \
  html2canvas \
  jspdf \
  recharts \
  date-fns \
  lodash \
  dompurify \
  react-window

npm install --save-dev \
  @types/lodash \
  @types/dompurify
```

## Step 2: Create Type Definitions

Create [`src/types/review.ts`](src/types/review.ts:1):

```typescript
/**
 * Review system type definitions
 * @module types/review
 */

export type ReviewStatus = 'in-progress' | 'approved' | 'rejected' | 'needs-changes';
export type TestStatus = 'pass' | 'fail' | 'warning' | 'skipped';
export type IssueSeverity = 'critical' | 'major' | 'minor' | 'trivial';
export type IssueCategory = 'bug' | 'ui-issue' | 'performance' | 'accessibility' | 'security';
export type FeedbackType = 'comment' | 'suggestion' | 'praise';
export type Priority = 'low' | 'medium' | 'high';

export interface ReviewSession {
  id: string;
  projectId: string;
  version: string;
  status: ReviewStatus;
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

export interface TestResult {
  id: string;
  testName: string;
  category: 'functionality' | 'ui' | 'performance' | 'accessibility';
  status: TestStatus;
  description: string;
  timestamp: Date;
  evidence?: {
    screenshot?: string;
    recording?: string;
    logs?: string[];
  };
}

export interface Feedback {
  id: string;
  type: FeedbackType;
  content: string;
  location?: {
    element?: string;
    coordinates?: { x: number; y: number };
    screenshot?: string;
  };
  priority: Priority;
  timestamp: Date;
  resolved: boolean;
}

export interface Issue {
  id: string;
  title: string;
  description: string;
  severity: IssueSeverity;
  category: IssueCategory;
  status: 'open' | 'in-progress' | 'resolved' | 'wont-fix';
  stepsToReproduce: string[];
  expectedBehavior: string;
  actualBehavior: string;
  screenshot?: string;
  consoleErrors?: string[];
  timestamp: Date;
}

export interface PerformanceMetrics {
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

export interface ChecklistItem {
  id: string;
  category: 'functionality' | 'ui' | 'performance' | 'accessibility' | 'security';
  description: string;
  checked: boolean;
  required: boolean;
  notes?: string;
}

export interface InteractionEvent {
  id: string;
  type: 'click' | 'input' | 'scroll' | 'navigation' | 'resize';
  timestamp: number;
  target?: string;
  value?: string;
  coordinates?: { x: number; y: number };
}

export interface ConsoleMessage {
  id: string;
  type: 'log' | 'warn' | 'error' | 'info';
  message: string;
  timestamp: number;
  stack?: string;
}
```

## Step 3: Create Review Store

Create [`src/store/reviewStore.ts`](src/store/reviewStore.ts:1):

```typescript
/**
 * Review state management
 * @module store/reviewStore
 */

import { create } from 'zustand';
import { devtools, persist } from 'zustand/middleware';
import type {
  ReviewSession,
  Feedback,
  Issue,
  TestResult,
  ChecklistItem,
  PerformanceMetrics,
  InteractionEvent,
  ConsoleMessage,
} from '../types/review';

interface ReviewState {
  // Current session
  currentSession: ReviewSession | null;

  // UI state
  mode: 'development' | 'review';
  activeTab: 'comments' | 'issues' | 'tests';
  isPanelOpen: boolean;

  // Testing state
  isRecording: boolean;
  recordedEvents: InteractionEvent[];
  performanceMetrics: PerformanceMetrics | null;
  consoleMessages: ConsoleMessage[];

  // Feedback state
  comments: Feedback[];
  issues: Issue[];
  testResults: TestResult[];

  // Approval state
  checklist: ChecklistItem[];

  // History
  sessions: ReviewSession[];

  // Actions
  setMode: (mode: 'development' | 'review') => void;
  setActiveTab: (tab: 'comments' | 'issues' | 'tests') => void;
  togglePanel: () => void;

  startSession: (projectId: string) => Promise<void>;
  endSession: () => Promise<void>;
  updateSession: (updates: Partial<ReviewSession>) => void;

  addComment: (comment: Omit<Feedback, 'id' | 'timestamp'>) => void;
  updateComment: (id: string, updates: Partial<Feedback>) => void;
  deleteComment: (id: string) => void;

  createIssue: (issue: Omit<Issue, 'id' | 'timestamp'>) => void;
  updateIssue: (id: string, updates: Partial<Issue>) => void;
  deleteIssue: (id: string) => void;

  addTestResult: (result: Omit<TestResult, 'id' | 'timestamp'>) => void;
  updateTestResult: (id: string, updates: Partial<TestResult>) => void;

  startRecording: () => void;
  stopRecording: () => void;
  addInteractionEvent: (event: Omit<InteractionEvent, 'id' | 'timestamp'>) => void;

  updatePerformanceMetrics: (metrics: PerformanceMetrics) => void;
  addConsoleMessage: (message: Omit<ConsoleMessage, 'id' | 'timestamp'>) => void;
  clearConsoleMessages: () => void;

  updateChecklist: (id: string, checked: boolean, notes?: string) => void;

  approveSession: () => Promise<void>;
  rejectSession: (reason: string) => Promise<void>;

  exportSession: (format: 'pdf' | 'json') => Promise<void>;

  loadSessions: () => Promise<void>;

  reset: () => void;
}

const initialState = {
  currentSession: null,
  mode: 'development' as const,
  activeTab: 'comments' as const,
  isPanelOpen: true,
  isRecording: false,
  recordedEvents: [],
  performanceMetrics: null,
  consoleMessages: [],
  comments: [],
  issues: [],
  testResults: [],
  checklist: [],
  sessions: [],
};

export const useReviewStore = create<ReviewState>()(
  devtools(
    persist(
      (set, get) => ({
        ...initialState,

        setMode: (mode) => set({ mode }),
        setActiveTab: (activeTab) => set({ activeTab }),
        togglePanel: () => set((state) => ({ isPanelOpen: !state.isPanelOpen })),

        startSession: async (projectId) => {
          const session: ReviewSession = {
            id: crypto.randomUUID(),
            projectId,
            version: '1.0.0',
            status: 'in-progress',
            createdAt: new Date(),
            updatedAt: new Date(),
            reviewer: {
              id: 'current-user',
              name: 'Current User',
            },
            testResults: [],
            feedback: [],
            issues: [],
            performanceMetrics: get().performanceMetrics || ({} as PerformanceMetrics),
            approvalChecklist: getDefaultChecklist(),
          };

          set({
            currentSession: session,
            mode: 'review',
            comments: [],
            issues: [],
            testResults: [],
            checklist: getDefaultChecklist(),
          });
        },

        endSession: async () => {
          const { currentSession, sessions } = get();
          if (currentSession) {
            set({
              sessions: [...sessions, currentSession],
              currentSession: null,
              mode: 'development',
            });
          }
        },

        updateSession: (updates) => {
          set((state) => ({
            currentSession: state.currentSession
              ? { ...state.currentSession, ...updates, updatedAt: new Date() }
              : null,
          }));
        },

        addComment: (comment) => {
          const newComment: Feedback = {
            ...comment,
            id: crypto.randomUUID(),
            timestamp: new Date(),
          };
          set((state) => ({ comments: [...state.comments, newComment] }));
        },

        updateComment: (id, updates) => {
          set((state) => ({
            comments: state.comments.map((c) => (c.id === id ? { ...c, ...updates } : c)),
          }));
        },

        deleteComment: (id) => {
          set((state) => ({
            comments: state.comments.filter((c) => c.id !== id),
          }));
        },

        createIssue: (issue) => {
          const newIssue: Issue = {
            ...issue,
            id: crypto.randomUUID(),
            timestamp: new Date(),
          };
          set((state) => ({ issues: [...state.issues, newIssue] }));
        },

        updateIssue: (id, updates) => {
          set((state) => ({
            issues: state.issues.map((i) => (i.id === id ? { ...i, ...updates } : i)),
          }));
        },

        deleteIssue: (id) => {
          set((state) => ({
            issues: state.issues.filter((i) => i.id !== id),
          }));
        },

        addTestResult: (result) => {
          const newResult: TestResult = {
            ...result,
            id: crypto.randomUUID(),
            timestamp: new Date(),
          };
          set((state) => ({ testResults: [...state.testResults, newResult] }));
        },

        updateTestResult: (id, updates) => {
          set((state) => ({
            testResults: state.testResults.map((r) => (r.id === id ? { ...r, ...updates } : r)),
          }));
        },

        startRecording: () => set({ isRecording: true, recordedEvents: [] }),
        stopRecording: () => set({ isRecording: false }),

        addInteractionEvent: (event) => {
          const newEvent: InteractionEvent = {
            ...event,
            id: crypto.randomUUID(),
            timestamp: Date.now(),
          };
          set((state) => ({
            recordedEvents: [...state.recordedEvents, newEvent],
          }));
        },

        updatePerformanceMetrics: (metrics) => set({ performanceMetrics: metrics }),

        addConsoleMessage: (message) => {
          const newMessage: ConsoleMessage = {
            ...message,
            id: crypto.randomUUID(),
            timestamp: Date.now(),
          };
          set((state) => ({
            consoleMessages: [...state.consoleMessages, newMessage],
          }));
        },

        clearConsoleMessages: () => set({ consoleMessages: [] }),

        updateChecklist: (id, checked, notes) => {
          set((state) => ({
            checklist: state.checklist.map((item) =>
              item.id === id ? { ...item, checked, notes } : item
            ),
          }));
        },

        approveSession: async () => {
          get().updateSession({ status: 'approved' });
          await get().endSession();
        },

        rejectSession: async (reason) => {
          get().createIssue({
            title: 'Session Rejected',
            description: reason,
            severity: 'major',
            category: 'bug',
            status: 'open',
            stepsToReproduce: [],
            expectedBehavior: '',
            actualBehavior: '',
          });
          get().updateSession({ status: 'rejected' });
          await get().endSession();
        },

        exportSession: async (format) => {
          const { currentSession } = get();
          if (!currentSession) return;

          if (format === 'json') {
            const dataStr = JSON.stringify(currentSession, null, 2);
            const dataBlob = new Blob([dataStr], { type: 'application/json' });
            const url = URL.createObjectURL(dataBlob);
            const link = document.createElement('a');
            link.href = url;
            link.download = `review-${currentSession.id}.json`;
            link.click();
            URL.revokeObjectURL(url);
          }
          // PDF export would use jspdf library
        },

        loadSessions: async () => {
          // Load from API or IndexedDB
          // For now, just use persisted state
        },

        reset: () => set(initialState),
      }),
      {
        name: 'review-storage',
        partialize: (state) => ({
          sessions: state.sessions,
        }),
      }
    )
  )
);

function getDefaultChecklist(): ChecklistItem[] {
  return [
    {
      id: '1',
      category: 'functionality',
      description: 'All features work as expected',
      checked: false,
      required: true,
    },
    {
      id: '2',
      category: 'ui',
      description: 'UI is responsive and visually correct',
      checked: false,
      required: true,
    },
    {
      id: '3',
      category: 'performance',
      description: 'Performance metrics are acceptable',
      checked: false,
      required: true,
    },
    {
      id: '4',
      category: 'accessibility',
      description: 'Accessibility standards are met',
      checked: false,
      required: false,
    },
    {
      id: '5',
      category: 'security',
      description: 'No security vulnerabilities detected',
      checked: false,
      required: true,
    },
  ];
}
```

## Step 4: Create Basic LiveReviewApp Component

Create [`src/components/Sandbox/LiveReview/LiveReviewApp.tsx`](src/components/Sandbox/LiveReview/LiveReviewApp.tsx:1):

```typescript
/**
 * Live Review App - Main Component
 * @module components/Sandbox/LiveReview
 */

import React, { useEffect } from 'react';
import { useReviewStore } from '../../../store/reviewStore';
import type { GeneratedCode } from '../../../types';
import './LiveReviewApp.scss';

interface LiveReviewAppProps {
  code: GeneratedCode;
  projectId: string;
  onExit: () => void;
}

const LiveReviewApp: React.FC<LiveReviewAppProps> = ({ code, projectId, onExit }) => {
  const {
    currentSession,
    startSession,
    endSession,
    isPanelOpen,
    togglePanel,
  } = useReviewStore();

  useEffect(() => {
    if (!currentSession) {
      startSession(projectId);
    }
  }, [currentSession, projectId, startSession]);

  const handleExit = async () => {
    await endSession();
    onExit();
  };

  return (
    <div className="live-review-app">
      <header className="live-review-app__header">
        <div className="live-review-app__header-left">
          <h1>Live Review Mode</h1>
          {currentSession && (
            <span className="session-id">Session: {currentSession.id.slice(0, 8)}</span>
          )}
        </div>
        <div className="live-review-app__header-right">
          <button onClick={togglePanel}>
            {isPanelOpen ? 'Hide' : 'Show'} Panel
          </button>
          <button onClick={handleExit}>Exit Review</button>
        </div>
      </header>

      <main className="live-review-app__content">
        <div className="live-review-app__preview">
          {/* TestingEnvironment will go here */}
          <p>Preview Area - Coming Soon</p>
        </div>

        {isPanelOpen && (
          <aside className="live-review-app__panel">
            {/* FeedbackPanel will go here */}
            <p>Feedback Panel - Coming Soon</p>
          </aside>
        )}
      </main>

      <footer className="live-review-app__footer">
        {/* TestResultsDashboard will go here */}
        <p>Dashboard - Coming Soon</p>
      </footer>
    </div>
  );
};

export default LiveReviewApp;
```

## Step 5: Update SandboxPage

Update [`src/components/Sandbox/SandboxPage.tsx`](src/components/Sandbox/SandboxPage.tsx:18):

```typescript
// Add at the top
import { lazy, Suspense } from 'react';
import { useReviewStore } from '../../store/reviewStore';

const LiveReviewApp = lazy(() => import('./LiveReview/LiveReviewApp'));

// Inside component
const { mode, setMode } = useReviewStore();

// Add mode toggle in header
<div className="sandbox-page__header-controls">
  <button
    className={`mode-toggle ${mode === 'review' ? 'active' : ''}`}
    onClick={() => setMode(mode === 'development' ? 'review' : 'development')}
  >
    {mode === 'development' ? '🔧 Development' : '🔍 Review'}
  </button>
</div>

// Conditional rendering
{mode === 'development' ? (
  <DevelopmentMode />
) : (
  <Suspense fallback={<div>Loading Review Mode...</div>}>
    <LiveReviewApp
      code={{ language, code, filename: 'app.html' }}
      projectId="current-project"
      onExit={() => setMode('development')}
    />
  </Suspense>
)}
```

## Step 6: Create Basic Styles

Create [`src/components/Sandbox/LiveReview/LiveReviewApp.scss`](src/components/Sandbox/LiveReview/LiveReviewApp.scss:1):

```scss
.live-review-app {
  display: flex;
  flex-direction: column;
  height: 100vh;
  background: var(--bg-1, #1e1e1e);
  color: var(--text-1, #d4d4d4);

  &__header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    padding: 12px 16px;
    background: var(--bg-2, #252526);
    border-bottom: 1px solid var(--border, #3e3e42);

    h1 {
      font-size: 16px;
      font-weight: 600;
      margin: 0;
    }

    .session-id {
      font-size: 12px;
      color: var(--text-3, #6e6e6e);
      margin-left: 12px;
    }

    button {
      padding: 6px 12px;
      margin-left: 8px;
      background: var(--primary, #007acc);
      color: white;
      border: none;
      border-radius: 4px;
      cursor: pointer;
      font-size: 13px;

      &:hover {
        background: var(--primary-hover, #1a8ad4);
      }
    }
  }

  &__content {
    display: flex;
    flex: 1;
    min-height: 0;
  }

  &__preview {
    flex: 1;
    background: white;
    display: flex;
    align-items: center;
    justify-content: center;
  }

  &__panel {
    width: 400px;
    background: var(--bg-2, #252526);
    border-left: 1px solid var(--border, #3e3e42);
    padding: 16px;
    overflow-y: auto;
  }

  &__footer {
    height: 200px;
    background: var(--bg-2, #252526);
    border-top: 1px solid var(--border, #3e3e42);
    padding: 16px;
    overflow-y: auto;
  }
}
```

## Next Steps

1. **Test the basic setup:**

   ```bash
   npm run dev
   ```

2. **Verify mode switching works** in SandboxPage

3. **Begin implementing components** in this order:
   - TestingEnvironment (Phase 2)
   - FeedbackPanel (Phase 3)
   - TestResultsDashboard (Phase 4)
   - DeploymentApproval (Phase 5)

4. **Follow the implementation phases** outlined in [`SANDBOX_LIVE_REVIEW_PLAN.md`](SANDBOX_LIVE_REVIEW_PLAN.md:1)

## Useful Commands

```bash
# Run development server
npm run dev

# Run tests
npm test

# Build for production
npm run build

# Type check
npm run type-check

# Lint code
npm run lint
```

## Resources

- [Main Plan Document](SANDBOX_LIVE_REVIEW_PLAN.md)
- [Architecture Diagram](SANDBOX_REVIEW_ARCHITECTURE.md)
- [Zustand Documentation](https://docs.pmnd.rs/zustand)
- [React TypeScript Cheatsheet](https://react-typescript-cheatsheet.netlify.app/)

## Troubleshooting

### Issue: Mode toggle not working

- Check that `useReviewStore` is properly imported
- Verify Zustand store is configured correctly

### Issue: Types not found

- Run `npm install` to ensure all dependencies are installed
- Check that `tsconfig.json` includes the types directory

### Issue: Styles not applying

- Verify SCSS files are imported in components
- Check that CSS variables are defined in global styles

## Support

For questions or issues during implementation, refer to:

- The detailed plan in `SANDBOX_LIVE_REVIEW_PLAN.md`
- The architecture document in `SANDBOX_REVIEW_ARCHITECTURE.md`
- Existing codebase patterns in `src/components/`

Happy coding! 🚀
