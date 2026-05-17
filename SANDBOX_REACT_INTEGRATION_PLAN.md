# Sandbox Live Review - React Integration Plan

## Overview

This document outlines the plan to integrate the Live Review Mode features from the standalone SANDBOX_PREVIEW_FE into the main React application's SandboxPage component.

## Architecture

### Component Structure

```
src/components/Sandbox/
├── SandboxPage.tsx              # Main sandbox page (existing)
├── SandboxPage.scss             # Main styles (existing)
├── Sandbox.tsx                  # Modal sandbox (existing)
├── Sandbox.scss                 # Modal styles (existing)
├── ReviewPanel/                 # NEW: Review panel component
│   ├── ReviewPanel.tsx          # Main review panel
│   ├── ReviewPanel.scss         # Review panel styles
│   ├── CommentsTab.tsx          # Comments management
│   ├── IssuesTab.tsx            # Issue tracking
│   ├── TestsTab.tsx             # Testing interface
│   └── MetricsTab.tsx           # Performance metrics
├── ReviewModals/                # NEW: Modal components
│   ├── CommentModal.tsx         # Add/edit comments
│   ├── IssueModal.tsx           # Report issues
│   ├── ExportModal.tsx          # Export review data
│   └── AnnotationModal.tsx      # Screenshot annotation
└── hooks/                       # NEW: Custom hooks
    ├── useReviewManager.ts      # Review state management
    ├── usePerformanceMetrics.ts # Performance tracking
    └── useScreenshot.ts         # Screenshot capture
```

### State Management

We'll use React hooks and context for state management:

```typescript
interface ReviewState {
  isReviewMode: boolean;
  currentSession: ReviewSession | null;
  comments: Comment[];
  issues: Issue[];
  tests: Test[];
  metrics: PerformanceMetrics;
  activeTab: 'comments' | 'issues' | 'tests' | 'metrics';
}
```

### Data Models

```typescript
interface ReviewSession {
  id: string;
  startTime: string;
  endTime?: string;
  status: 'in-progress' | 'approved' | 'rejected';
  approver?: string;
  approvalNotes?: string;
}

interface Comment {
  id: string;
  type: 'comment' | 'suggestion' | 'praise';
  priority: 'low' | 'medium' | 'high';
  content: string;
  timestamp: string;
  author?: string;
  resolved: boolean;
  screenshot?: string;
}

interface Issue {
  id: string;
  title: string;
  description: string;
  severity: 'critical' | 'major' | 'minor' | 'trivial';
  category: 'bug' | 'ui-issue' | 'performance' | 'accessibility' | 'security';
  status: 'open' | 'in-progress' | 'resolved' | 'closed';
  stepsToReproduce?: string;
  expectedBehavior?: string;
  actualBehavior?: string;
  timestamp: string;
  screenshot?: string;
  consoleLogs?: string[];
}

interface Test {
  id: string;
  name: string;
  category: 'functionality' | 'ui' | 'performance' | 'accessibility' | 'security';
  status: 'pass' | 'fail' | 'warning' | 'skipped';
  description?: string;
  timestamp: string;
  duration?: number;
  error?: string;
}

interface PerformanceMetrics {
  loadTime: number;
  firstContentfulPaint: number;
  memoryUsage: number;
  errors: number;
  warnings: number;
  timestamp: string;
}
```

## Implementation Steps

### Phase 1: Core Infrastructure (Steps 1-4)

#### Step 1: Create useReviewManager Hook

- Manage review state
- Handle localStorage persistence
- Provide CRUD operations for comments, issues, tests
- Session management

#### Step 2: Create ReviewPanel Component

- Main container for review features
- Tab navigation
- Responsive layout
- Integration with SandboxPage

#### Step 3: Update SandboxPage Layout

- Add Review Mode toggle button
- Adjust grid layout for review panel
- Handle responsive behavior
- Add floating toolbar

#### Step 4: Create Base Styles

- ReviewPanel.scss for panel styles
- Update SandboxPage.scss for layout changes
- Ensure consistency with existing design

### Phase 2: Tab Components (Steps 5-8)

#### Step 5: CommentsTab Component

- Display comments list
- Add/edit/delete comments
- Filter by type and priority
- Mark as resolved
- Screenshot attachment

#### Step 6: IssuesTab Component

- Display issues list
- Report new issues
- Update issue status
- Filter by severity and category
- Attach screenshots and logs

#### Step 7: TestsTab Component

- Display test results
- Run tests button
- Test checklist
- Visual status indicators
- Test history

#### Step 8: MetricsTab Component

- Display performance metrics
- Real-time updates
- Charts/graphs (optional)
- Export metrics

### Phase 3: Modals & Features (Steps 9-12)

#### Step 9: Create Modal Components

- CommentModal for adding comments
- IssueModal for reporting issues
- ExportModal for exporting data
- AnnotationModal for screenshots

#### Step 10: Implement Screenshot Feature

- useScreenshot hook
- html2canvas integration
- Annotation tools
- Save to comments/issues

#### Step 11: Implement Performance Tracking

- usePerformanceMetrics hook
- Performance API integration
- Console error tracking
- Real-time updates

#### Step 12: Approval Workflow

- Approval checklist
- Approve/Reject actions
- Session completion
- Export final report

### Phase 4: Polish & Testing (Steps 13-15)

#### Step 13: Add Floating Toolbar

- Overlay on preview iframe
- Quick action buttons
- Toggle visibility
- Responsive positioning

#### Step 14: Export Functionality

- JSON export
- HTML report generation
- Selective data inclusion
- Download handling

#### Step 15: Testing & Documentation

- Test all features
- Fix bugs
- Update documentation
- Create usage guide

## Integration Points

### SandboxPage.tsx Changes

1. **Add Review Mode State**

```typescript
const [isReviewMode, setIsReviewMode] = useState(false);
```

2. **Add Review Mode Toggle**

```tsx
<button onClick={() => setIsReviewMode(!isReviewMode)}>
  {isReviewMode ? '💻 Dev Mode' : '🔍 Review Mode'}
</button>
```

3. **Update Layout**

```tsx
<div className={`sandbox-page__content ${isReviewMode ? 'review-mode' : ''}`}>
  <div className="sandbox-page__editor">...</div>
  <div className="sandbox-page__preview">...</div>
  {isReviewMode && <ReviewPanel />}
</div>
```

4. **Add Floating Toolbar**

```tsx
{
  isReviewMode && (
    <FloatingToolbar
      onScreenshot={handleScreenshot}
      onComment={handleQuickComment}
      onIssue={handleQuickIssue}
    />
  );
}
```

### CSS Changes

1. **Update Grid Layout**

```scss
.sandbox-page__content {
  &.review-mode {
    grid-template-columns: 1fr 1fr 400px; // Add review panel column
  }
}
```

2. **Add Review Panel Styles**

```scss
.review-panel {
  background: var(--color-surface);
  border-left: 1px solid var(--color-border);
  display: flex;
  flex-direction: column;
  overflow: hidden;
}
```

## File Creation Order

1. `src/types/review.ts` - Type definitions
2. `src/hooks/useReviewManager.ts` - Core state management
3. `src/components/Sandbox/ReviewPanel/ReviewPanel.tsx` - Main panel
4. `src/components/Sandbox/ReviewPanel/ReviewPanel.scss` - Panel styles
5. `src/components/Sandbox/ReviewPanel/CommentsTab.tsx` - Comments
6. `src/components/Sandbox/ReviewPanel/IssuesTab.tsx` - Issues
7. `src/components/Sandbox/ReviewPanel/TestsTab.tsx` - Tests
8. `src/components/Sandbox/ReviewPanel/MetricsTab.tsx` - Metrics
9. `src/components/Sandbox/ReviewModals/CommentModal.tsx` - Comment modal
10. `src/components/Sandbox/ReviewModals/IssueModal.tsx` - Issue modal
11. `src/components/Sandbox/ReviewModals/ExportModal.tsx` - Export modal
12. `src/hooks/usePerformanceMetrics.ts` - Performance tracking
13. `src/hooks/useScreenshot.ts` - Screenshot capture
14. Update `src/components/Sandbox/SandboxPage.tsx` - Integration
15. Update `src/components/Sandbox/SandboxPage.scss` - Layout changes

## Dependencies

### Required

- React 18+
- TypeScript
- Zustand or Context API (for state management)

### Optional

- html2canvas - For screenshot capture
- chart.js / recharts - For metrics visualization
- react-markdown - For rich text in comments

## Benefits of React Integration

1. **Type Safety**: Full TypeScript support
2. **Component Reusability**: Modular components
3. **State Management**: React hooks and context
4. **Performance**: Virtual DOM optimization
5. **Testing**: Jest and React Testing Library
6. **Developer Experience**: Hot reload, debugging tools
7. **Maintainability**: Better code organization
8. **Scalability**: Easy to extend features

## Migration from Standalone

The standalone SANDBOX_PREVIEW_FE will remain as:

- Quick testing environment
- Standalone demo
- Reference implementation
- Fallback option

The React integration will be the primary implementation for:

- Production use
- Main application
- Full feature set
- Better UX

## Timeline Estimate

- Phase 1 (Core Infrastructure): 2-3 hours
- Phase 2 (Tab Components): 3-4 hours
- Phase 3 (Modals & Features): 2-3 hours
- Phase 4 (Polish & Testing): 1-2 hours

**Total: 8-12 hours**

## Success Criteria

- [ ] Review Mode toggle works
- [ ] All tabs render correctly
- [ ] Comments CRUD operations work
- [ ] Issues can be reported and tracked
- [ ] Tests can be run and results displayed
- [ ] Performance metrics are collected
- [ ] Screenshots can be captured
- [ ] Approval workflow functions
- [ ] Export generates correct files
- [ ] Responsive design works
- [ ] No console errors
- [ ] Data persists in localStorage
- [ ] All TypeScript types are correct

## Next Steps

1. Create type definitions file
2. Implement useReviewManager hook
3. Create ReviewPanel component
4. Integrate into SandboxPage
5. Test and iterate

---

**Version:** 1.0.0
**Last Updated:** 2026-05-16
**Author:** Bob
