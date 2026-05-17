# SANDBOX_PREVIEW_FE Enhancement Plan - Live Review Features

## Overview

This plan details how to enhance the existing standalone SANDBOX_PREVIEW_FE with comprehensive live review/testing capabilities before deployment. All features will be added to the existing HTML/CSS/JS structure.

## Current Structure Analysis

### Existing Files

- [`index.html`](SANDBOX_PREVIEW_FE/index.html:1) - Main HTML structure with Monaco editor
- [`main.js`](SANDBOX_PREVIEW_FE/main.js:1) - SandboxEnvironment class (883 lines)
- [`main.css`](SANDBOX_PREVIEW_FE/main.css:1) - VS Code-inspired styling (874 lines)

### Current Features

✅ Monaco code editor with syntax highlighting
✅ Live preview in sandboxed iframe
✅ File tree navigation
✅ Console output capture
✅ Responsive device preview
✅ Code formatting and download

## Enhancement Strategy

### Approach: Progressive Enhancement

We'll add review features without breaking existing functionality by:

1. Adding a **Review Mode toggle** in the toolbar
2. Creating a **collapsible Review Panel** on the right side
3. Adding a **Testing Tab** in the bottom console area
4. Implementing a **floating toolbar** overlay on the preview
5. Storing review data in **localStorage** for persistence

## New Layout Structure

```
┌─────────────────────────────────────────────────────────────────────┐
│ Toolbar: [Dev Mode | Review Mode] [Session] [Export] [Settings]    │
├─────────────────────────────────────────────────────────────────────┤
│                                                                       │
│ ┌──────┐  ┌────────────────────────┐  ┌─────────────────────────┐ │
│ │ File │  │   Code Editor          │  │  Review Panel           │ │
│ │ Tree │  │   (Monaco)             │  │  ┌───────────────────┐ │ │
│ │      │  │                        │  │  │ 📝 Comments       │ │ │
│ │ 📄   │  │                        │  │  │ 🐛 Issues         │ │ │
│ │ 📄   │  │                        │  │  │ ✅ Tests          │ │ │
│ │ 📄   │  │                        │  │  │ 📊 Metrics        │ │ │
│ └──────┘  └────────────────────────┘  │  └───────────────────┘ │ │
│           ┌────────────────────────┐  │  ┌───────────────────┐ │ │
│           │   Live Preview         │  │  │ Approval Checklist│ │ │
│           │   [Floating Toolbar]   │  │  │ ☐ Functionality   │ │ │
│           │                        │  │  │ ☐ UI/UX           │ │ │
│           │                        │  │  │ ☐ Performance     │ │ │
│           └────────────────────────┘  │  │ [Approve][Reject] │ │ │
│                                        └─────────────────────────┘ │
│ ┌───────────────────────────────────────────────────────────────┐ │
│ │ Console: [Output] [Testing] [Performance] [Network]          │ │
│ │ • Test Results: 12 passed, 2 failed, 3 warnings              │ │
│ │ • Performance: Load 1.2s | Memory 45MB | Errors 0            │ │
│ └───────────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────────────┘
```

## Implementation Plan

### Phase 1: Core Infrastructure (HTML Structure)

#### 1.1 Add Review Mode Toggle to Toolbar

**File:** [`index.html`](SANDBOX_PREVIEW_FE/index.html:44)

Add after line 56 (after "Run" button):

```html
<div class="separator"></div>
<button
  id="toggle-review-mode-btn"
  class="toolbar-btn"
  title="Toggle Review Mode"
  aria-label="Toggle Review Mode"
>
  <span class="btn-icon" aria-hidden="true">🔍</span>
  <span class="btn-text">Review Mode</span>
</button>
<span id="review-session-indicator" class="review-session-indicator hidden">
  <span class="session-dot"></span>
  <span class="session-text">Review Active</span>
</span>
```

#### 1.2 Add Review Panel Structure

**File:** [`index.html`](SANDBOX_PREVIEW_FE/index.html:250)

Add after main content section (after line 250):

```html
<!-- Review Panel (Right Sidebar) -->
<aside id="review-panel" class="review-panel hidden" role="complementary" aria-label="Review panel">
  <div class="review-panel-header">
    <h2 class="review-panel-title">
      <span class="panel-icon">🔍</span>
      Review Mode
    </h2>
    <button
      id="close-review-panel-btn"
      class="icon-btn"
      title="Close panel"
      aria-label="Close review panel"
    >
      <span aria-hidden="true">✖️</span>
    </button>
  </div>

  <!-- Review Tabs -->
  <div class="review-tabs" role="tablist">
    <button class="review-tab active" data-tab="comments" role="tab" aria-selected="true">
      <span aria-hidden="true">💬</span> Comments
    </button>
    <button class="review-tab" data-tab="issues" role="tab" aria-selected="false">
      <span aria-hidden="true">🐛</span> Issues
    </button>
    <button class="review-tab" data-tab="tests" role="tab" aria-selected="false">
      <span aria-hidden="true">✅</span> Tests
    </button>
    <button class="review-tab" data-tab="metrics" role="tab" aria-selected="false">
      <span aria-hidden="true">📊</span> Metrics
    </button>
  </div>

  <!-- Tab Content -->
  <div class="review-tab-content">
    <!-- Comments Tab -->
    <div id="comments-tab" class="tab-pane active" role="tabpanel">
      <div class="tab-pane-header">
        <button id="add-comment-btn" class="btn-primary">
          <span aria-hidden="true">➕</span> Add Comment
        </button>
      </div>
      <div id="comments-list" class="comments-list">
        <div class="empty-state">
          <span class="empty-icon">💬</span>
          <p>No comments yet</p>
          <small>Click "Add Comment" to start</small>
        </div>
      </div>
    </div>

    <!-- Issues Tab -->
    <div id="issues-tab" class="tab-pane" role="tabpanel">
      <div class="tab-pane-header">
        <button id="report-issue-btn" class="btn-primary">
          <span aria-hidden="true">🐛</span> Report Issue
        </button>
      </div>
      <div id="issues-list" class="issues-list">
        <div class="empty-state">
          <span class="empty-icon">🐛</span>
          <p>No issues reported</p>
          <small>Click "Report Issue" to start</small>
        </div>
      </div>
    </div>

    <!-- Tests Tab -->
    <div id="tests-tab" class="tab-pane" role="tabpanel">
      <div class="tab-pane-header">
        <button id="run-tests-btn" class="btn-primary">
          <span aria-hidden="true">▶️</span> Run Tests
        </button>
      </div>
      <div id="test-checklist" class="test-checklist">
        <!-- Will be populated by JS -->
      </div>
      <div id="test-results" class="test-results">
        <div class="empty-state">
          <span class="empty-icon">✅</span>
          <p>No tests run yet</p>
          <small>Click "Run Tests" to start</small>
        </div>
      </div>
    </div>

    <!-- Metrics Tab -->
    <div id="metrics-tab" class="tab-pane" role="tabpanel">
      <div class="metrics-cards">
        <div class="metric-card">
          <div class="metric-label">Load Time</div>
          <div class="metric-value" id="metric-load-time">--</div>
        </div>
        <div class="metric-card">
          <div class="metric-label">Memory</div>
          <div class="metric-value" id="metric-memory">--</div>
        </div>
        <div class="metric-card">
          <div class="metric-label">Errors</div>
          <div class="metric-value" id="metric-errors">0</div>
        </div>
        <div class="metric-card">
          <div class="metric-label">Warnings</div>
          <div class="metric-value" id="metric-warnings">0</div>
        </div>
      </div>
      <div class="performance-chart">
        <canvas id="performance-chart-canvas"></canvas>
      </div>
    </div>
  </div>

  <!-- Approval Section -->
  <div class="approval-section">
    <h3 class="approval-title">Deployment Approval</h3>
    <div class="approval-checklist">
      <label class="checklist-item">
        <input type="checkbox" id="check-functionality" required />
        <span>Functionality tested</span>
      </label>
      <label class="checklist-item">
        <input type="checkbox" id="check-ui" required />
        <span>UI/UX reviewed</span>
      </label>
      <label class="checklist-item">
        <input type="checkbox" id="check-performance" required />
        <span>Performance acceptable</span>
      </label>
      <label class="checklist-item">
        <input type="checkbox" id="check-accessibility" />
        <span>Accessibility checked</span>
      </label>
      <label class="checklist-item">
        <input type="checkbox" id="check-security" required />
        <span>Security verified</span>
      </label>
    </div>
    <div class="approval-actions">
      <button id="approve-btn" class="btn-approve" disabled>
        <span aria-hidden="true">✅</span> Approve
      </button>
      <button id="reject-btn" class="btn-reject"><span aria-hidden="true">❌</span> Reject</button>
      <button id="export-review-btn" class="btn-secondary">
        <span aria-hidden="true">📄</span> Export
      </button>
    </div>
  </div>
</aside>
```

#### 1.3 Add Floating Toolbar on Preview

**File:** [`index.html`](SANDBOX_PREVIEW_FE/index.html:230)

Add inside preview container (after line 230):

```html
<!-- Floating Review Toolbar -->
<div id="preview-review-toolbar" class="preview-review-toolbar hidden">
  <button class="preview-tool-btn" id="capture-screenshot-btn" title="Capture Screenshot">
    <span aria-hidden="true">📸</span>
  </button>
  <button class="preview-tool-btn" id="quick-comment-btn" title="Add Comment">
    <span aria-hidden="true">💬</span>
  </button>
  <button class="preview-tool-btn" id="quick-issue-btn" title="Report Issue">
    <span aria-hidden="true">🐛</span>
  </button>
  <button class="preview-tool-btn" id="start-recording-btn" title="Start Recording">
    <span aria-hidden="true">⏺️</span>
  </button>
  <div class="toolbar-divider"></div>
  <button
    class="preview-tool-btn"
    id="toggle-interaction-overlay-btn"
    title="Toggle Interaction Overlay"
  >
    <span aria-hidden="true">🎯</span>
  </button>
</div>

<!-- Interaction Overlay -->
<div id="interaction-overlay" class="interaction-overlay hidden"></div>
```

#### 1.4 Add Testing Tab to Console

**File:** [`index.html`](SANDBOX_PREVIEW_FE/index.html:260)

Update console tabs section (around line 260):

```html
<div class="console-tabs">
  <button class="console-tab active" data-tab="output">
    <span aria-hidden="true">💻</span> Output
  </button>
  <button class="console-tab" data-tab="testing"><span aria-hidden="true">🧪</span> Testing</button>
  <button class="console-tab" data-tab="performance">
    <span aria-hidden="true">⚡</span> Performance
  </button>
  <button class="console-tab" data-tab="network"><span aria-hidden="true">🌐</span> Network</button>
</div>
```

#### 1.5 Add Modal Templates

**File:** [`index.html`](SANDBOX_PREVIEW_FE/index.html:334)

Add before closing body tag (after settings modal):

```html
<!-- Comment Modal -->
<div
  id="comment-modal"
  class="modal hidden"
  role="dialog"
  aria-labelledby="comment-modal-title"
  aria-modal="true"
>
  <div class="modal-content">
    <div class="modal-header">
      <h2 id="comment-modal-title">Add Comment</h2>
      <button class="modal-close" aria-label="Close">✖️</button>
    </div>
    <div class="modal-body">
      <div class="form-group">
        <label for="comment-type">Type</label>
        <select id="comment-type">
          <option value="comment">Comment</option>
          <option value="suggestion">Suggestion</option>
          <option value="praise">Praise</option>
        </select>
      </div>
      <div class="form-group">
        <label for="comment-priority">Priority</label>
        <select id="comment-priority">
          <option value="low">Low</option>
          <option value="medium" selected>Medium</option>
          <option value="high">High</option>
        </select>
      </div>
      <div class="form-group">
        <label for="comment-content">Comment</label>
        <textarea id="comment-content" rows="4" placeholder="Enter your comment..."></textarea>
      </div>
      <div class="form-group">
        <label>
          <input type="checkbox" id="comment-attach-screenshot" />
          Attach screenshot
        </label>
      </div>
    </div>
    <div class="modal-footer">
      <button class="btn-secondary modal-cancel">Cancel</button>
      <button class="btn-primary" id="save-comment-btn">Save Comment</button>
    </div>
  </div>
</div>

<!-- Issue Modal -->
<div
  id="issue-modal"
  class="modal hidden"
  role="dialog"
  aria-labelledby="issue-modal-title"
  aria-modal="true"
>
  <div class="modal-content modal-large">
    <div class="modal-header">
      <h2 id="issue-modal-title">Report Issue</h2>
      <button class="modal-close" aria-label="Close">✖️</button>
    </div>
    <div class="modal-body">
      <div class="form-group">
        <label for="issue-title">Title *</label>
        <input type="text" id="issue-title" placeholder="Brief description of the issue" required />
      </div>
      <div class="form-row">
        <div class="form-group">
          <label for="issue-severity">Severity *</label>
          <select id="issue-severity" required>
            <option value="trivial">Trivial</option>
            <option value="minor">Minor</option>
            <option value="major" selected>Major</option>
            <option value="critical">Critical</option>
          </select>
        </div>
        <div class="form-group">
          <label for="issue-category">Category *</label>
          <select id="issue-category" required>
            <option value="bug" selected>Bug</option>
            <option value="ui-issue">UI Issue</option>
            <option value="performance">Performance</option>
            <option value="accessibility">Accessibility</option>
            <option value="security">Security</option>
          </select>
        </div>
      </div>
      <div class="form-group">
        <label for="issue-description">Description *</label>
        <textarea
          id="issue-description"
          rows="3"
          placeholder="Detailed description..."
          required
        ></textarea>
      </div>
      <div class="form-group">
        <label for="issue-steps">Steps to Reproduce</label>
        <textarea
          id="issue-steps"
          rows="3"
          placeholder="1. Go to...&#10;2. Click on...&#10;3. See error"
        ></textarea>
      </div>
      <div class="form-row">
        <div class="form-group">
          <label for="issue-expected">Expected Behavior</label>
          <input type="text" id="issue-expected" placeholder="What should happen" />
        </div>
        <div class="form-group">
          <label for="issue-actual">Actual Behavior</label>
          <input type="text" id="issue-actual" placeholder="What actually happens" />
        </div>
      </div>
      <div class="form-group">
        <label>
          <input type="checkbox" id="issue-attach-screenshot" checked />
          Attach screenshot
        </label>
        <label>
          <input type="checkbox" id="issue-attach-console" />
          Attach console logs
        </label>
      </div>
    </div>
    <div class="modal-footer">
      <button class="btn-secondary modal-cancel">Cancel</button>
      <button class="btn-primary" id="save-issue-btn">Report Issue</button>
    </div>
  </div>
</div>

<!-- Export Review Modal -->
<div
  id="export-modal"
  class="modal hidden"
  role="dialog"
  aria-labelledby="export-modal-title"
  aria-modal="true"
>
  <div class="modal-content">
    <div class="modal-header">
      <h2 id="export-modal-title">Export Review</h2>
      <button class="modal-close" aria-label="Close">✖️</button>
    </div>
    <div class="modal-body">
      <div class="form-group">
        <label>Export Format</label>
        <div class="radio-group">
          <label>
            <input type="radio" name="export-format" value="json" checked />
            JSON (Data)
          </label>
          <label>
            <input type="radio" name="export-format" value="pdf" />
            PDF (Report)
          </label>
          <label>
            <input type="radio" name="export-format" value="html" />
            HTML (Report)
          </label>
        </div>
      </div>
      <div class="form-group">
        <label>Include</label>
        <label>
          <input type="checkbox" id="export-comments" checked />
          Comments
        </label>
        <label>
          <input type="checkbox" id="export-issues" checked />
          Issues
        </label>
        <label>
          <input type="checkbox" id="export-tests" checked />
          Test Results
        </label>
        <label>
          <input type="checkbox" id="export-metrics" checked />
          Performance Metrics
        </label>
        <label>
          <input type="checkbox" id="export-screenshots" />
          Screenshots
        </label>
      </div>
    </div>
    <div class="modal-footer">
      <button class="btn-secondary modal-cancel">Cancel</button>
      <button class="btn-primary" id="export-download-btn">Download</button>
    </div>
  </div>
</div>

<!-- Screenshot Annotation Modal -->
<div
  id="annotation-modal"
  class="modal hidden modal-fullscreen"
  role="dialog"
  aria-labelledby="annotation-modal-title"
  aria-modal="true"
>
  <div class="modal-content">
    <div class="modal-header">
      <h2 id="annotation-modal-title">Annotate Screenshot</h2>
      <div class="annotation-tools">
        <button class="tool-btn active" data-tool="arrow" title="Arrow">➡️</button>
        <button class="tool-btn" data-tool="text" title="Text">T</button>
        <button class="tool-btn" data-tool="highlight" title="Highlight">🖍️</button>
        <button class="tool-btn" data-tool="blur" title="Blur">🌫️</button>
        <div class="color-picker">
          <input type="color" id="annotation-color" value="#ff0000" />
        </div>
      </div>
      <button class="modal-close" aria-label="Close">✖️</button>
    </div>
    <div class="modal-body">
      <canvas id="annotation-canvas"></canvas>
    </div>
    <div class="modal-footer">
      <button class="btn-secondary" id="annotation-clear">Clear</button>
      <button class="btn-secondary modal-cancel">Cancel</button>
      <button class="btn-primary" id="annotation-save">Save</button>
    </div>
  </div>
</div>
```

### Phase 2: CSS Styling

Create new file or append to [`main.css`](SANDBOX_PREVIEW_FE/main.css:874):

```css
/* ===== REVIEW MODE STYLES ===== */

/* Review Session Indicator */
.review-session-indicator {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  padding: 4px 10px;
  background: var(--success-dim);
  border: 1px solid var(--success);
  border-radius: var(--radius);
  font-size: 11px;
  color: var(--success);
  margin-left: 8px;
}

.review-session-indicator.hidden {
  display: none;
}

.session-dot {
  width: 6px;
  height: 6px;
  border-radius: 50%;
  background: var(--success);
  animation: pulse 2s infinite;
}

/* Review Panel */
.review-panel {
  width: 380px;
  min-width: 380px;
  background: var(--bg-2);
  border-left: 1px solid var(--border);
  display: flex;
  flex-direction: column;
  overflow: hidden;
  transition: transform 0.3s ease;
}

.review-panel.hidden {
  transform: translateX(100%);
  position: absolute;
  right: 0;
  top: 0;
  bottom: 0;
}

.review-panel-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 12px 14px;
  border-bottom: 1px solid var(--border);
  background: var(--bg-3);
}

.review-panel-title {
  font-size: 13px;
  font-weight: 600;
  color: var(--text-1);
  display: flex;
  align-items: center;
  gap: 8px;
  margin: 0;
}

/* Review Tabs */
.review-tabs {
  display: flex;
  background: var(--bg-2);
  border-bottom: 1px solid var(--border);
}

.review-tab {
  flex: 1;
  padding: 10px 8px;
  background: none;
  border: none;
  border-bottom: 2px solid transparent;
  color: var(--text-3);
  cursor: pointer;
  font-size: 11px;
  font-weight: 500;
  transition: all 0.15s;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 4px;
}

.review-tab:hover {
  color: var(--text-1);
  background: var(--bg-3);
}

.review-tab.active {
  color: var(--primary);
  border-bottom-color: var(--primary);
}

/* Tab Content */
.review-tab-content {
  flex: 1;
  overflow-y: auto;
  padding: 12px;
}

.tab-pane {
  display: none;
}

.tab-pane.active {
  display: block;
}

.tab-pane-header {
  margin-bottom: 12px;
}

/* Empty State */
.empty-state {
  text-align: center;
  padding: 40px 20px;
  color: var(--text-3);
}

.empty-icon {
  font-size: 48px;
  display: block;
  margin-bottom: 12px;
  opacity: 0.5;
}

.empty-state p {
  font-size: 13px;
  margin: 8px 0 4px;
}

.empty-state small {
  font-size: 11px;
  color: var(--text-4);
}

/* Comments List */
.comments-list,
.issues-list {
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.comment-item,
.issue-item {
  background: var(--bg-3);
  border: 1px solid var(--border);
  border-radius: var(--radius);
  padding: 10px 12px;
  transition: border-color 0.15s;
}

.comment-item:hover,
.issue-item:hover {
  border-color: var(--border-light);
}

.comment-header,
.issue-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 8px;
}

.comment-type,
.issue-severity {
  font-size: 10px;
  font-weight: 600;
  padding: 2px 6px;
  border-radius: 3px;
  text-transform: uppercase;
  letter-spacing: 0.5px;
}

.comment-type.comment {
  background: var(--info-dim);
  color: var(--info);
}
.comment-type.suggestion {
  background: var(--warning-dim);
  color: var(--warning);
}
.comment-type.praise {
  background: var(--success-dim);
  color: var(--success);
}

.issue-severity.critical {
  background: var(--error-dim);
  color: var(--error);
}
.issue-severity.major {
  background: rgba(255, 165, 0, 0.15);
  color: #ffa500;
}
.issue-severity.minor {
  background: var(--warning-dim);
  color: var(--warning);
}
.issue-severity.trivial {
  background: var(--info-dim);
  color: var(--info);
}

.comment-content,
.issue-description {
  font-size: 12px;
  line-height: 1.5;
  color: var(--text-1);
  margin-bottom: 8px;
}

.comment-footer,
.issue-footer {
  display: flex;
  align-items: center;
  justify-content: space-between;
  font-size: 10px;
  color: var(--text-3);
}

.comment-actions,
.issue-actions {
  display: flex;
  gap: 6px;
}

.action-btn {
  background: none;
  border: none;
  color: var(--text-3);
  cursor: pointer;
  padding: 2px 6px;
  border-radius: 3px;
  font-size: 11px;
  transition: all 0.15s;
}

.action-btn:hover {
  background: var(--bg-4);
  color: var(--text-1);
}

/* Test Checklist */
.test-checklist {
  margin-bottom: 16px;
}

.checklist-item {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 8px 10px;
  background: var(--bg-3);
  border: 1px solid var(--border);
  border-radius: var(--radius);
  margin-bottom: 6px;
  cursor: pointer;
  transition: all 0.15s;
}

.checklist-item:hover {
  background: var(--bg-4);
}

.checklist-item input[type='checkbox'] {
  width: 16px;
  height: 16px;
  cursor: pointer;
}

.checklist-item span {
  flex: 1;
  font-size: 12px;
  color: var(--text-1);
}

.checklist-item.required span::after {
  content: ' *';
  color: var(--error);
}

/* Test Results */
.test-results {
  display: flex;
  flex-direction: column;
  gap: 8px;
}

.test-result-item {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 8px 10px;
  background: var(--bg-3);
  border-left: 3px solid transparent;
  border-radius: var(--radius);
}

.test-result-item.pass {
  border-left-color: var(--success);
}
.test-result-item.fail {
  border-left-color: var(--error);
}
.test-result-item.warning {
  border-left-color: var(--warning);
}
.test-result-item.skipped {
  border-left-color: var(--text-4);
}

.test-status-icon {
  font-size: 16px;
}

.test-info {
  flex: 1;
}

.test-name {
  font-size: 12px;
  font-weight: 500;
  color: var(--text-1);
  margin-bottom: 2px;
}

.test-description {
  font-size: 11px;
  color: var(--text-3);
}

/* Metrics Cards */
.metrics-cards {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: 10px;
  margin-bottom: 16px;
}

.metric-card {
  background: var(--bg-3);
  border: 1px solid var(--border);
  border-radius: var(--radius);
  padding: 12px;
  text-align: center;
}

.metric-label {
  font-size: 10px;
  font-weight: 600;
  text-transform: uppercase;
  letter-spacing: 0.5px;
  color: var(--text-3);
  margin-bottom: 6px;
}

.metric-value {
  font-size: 20px;
  font-weight: 700;
  color: var(--primary);
  font-family: var(--font-mono);
}

.performance-chart {
  background: var(--bg-3);
  border: 1px solid var(--border);
  border-radius: var(--radius);
  padding: 12px;
  height: 200px;
}

/* Approval Section */
.approval-section {
  border-top: 1px solid var(--border);
  padding: 14px;
  background: var(--bg-3);
}

.approval-title {
  font-size: 12px;
  font-weight: 600;
  color: var(--text-1);
  margin-bottom: 10px;
}

.approval-checklist {
  margin-bottom: 12px;
}

.approval-checklist .checklist-item {
  background: var(--bg-2);
}

.approval-actions {
  display: flex;
  gap: 8px;
}

.btn-approve,
.btn-reject,
.btn-secondary {
  flex: 1;
  padding: 8px 12px;
  border: none;
  border-radius: var(--radius);
  font-size: 12px;
  font-weight: 600;
  cursor: pointer;
  transition: all 0.15s;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 6px;
}

.btn-approve {
  background: var(--success);
  color: white;
}

.btn-approve:hover:not(:disabled) {
  background: #5ed4b7;
}

.btn-approve:disabled {
  opacity: 0.5;
  cursor: not-allowed;
}

.btn-reject {
  background: var(--error);
  color: white;
}

.btn-reject:hover {
  background: #f59a87;
}

.btn-secondary {
  background: var(--bg-4);
  color: var(--text-1);
  border: 1px solid var(--border);
}

.btn-secondary:hover {
  background: var(--bg-5);
}

/* Floating Preview Toolbar */
.preview-review-toolbar {
  position: absolute;
  top: 10px;
  right: 10px;
  background: var(--bg-2);
  border: 1px solid var(--border);
  border-radius: var(--radius-lg);
  padding: 6px;
  display: flex;
  gap: 4px;
  box-shadow: var(--shadow-lg);
  z-index: 100;
  transition: opacity 0.3s;
}

.preview-review-toolbar.hidden {
  opacity: 0;
  pointer-events: none;
}

.preview-tool-btn {
  width: 32px;
  height: 32px;
  background: none;
  border: none;
  border-radius: var(--radius);
  color: var(--text-2);
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 16px;
  transition: all 0.15s;
}

.preview-tool-btn:hover {
  background: var(--bg-3);
  color: var(--text-1);
}

.preview-tool-btn.active {
  background: var(--primary-dim);
  color: var(--primary);
}

.toolbar-divider {
  width: 1px;
  height: 24px;
  background: var(--border);
  margin: 0 2px;
}

/* Interaction Overlay */
.interaction-overlay {
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  pointer-events: none;
  z-index: 99;
}

.interaction-overlay.hidden {
  display: none;
}

.interaction-marker {
  position: absolute;
  width: 12px;
  height: 12px;
  background: var(--primary);
  border: 2px solid white;
  border-radius: 50%;
  transform: translate(-50%, -50%);
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.3);
  animation: markerPulse 1s ease-out;
}

@keyframes markerPulse {
  0% {
    transform: translate(-50%, -50%) scale(0);
    opacity: 0;
  }
  50% {
    transform: translate(-50%, -50%) scale(1.5);
    opacity: 1;
  }
  100% {
    transform: translate(-50%, -50%) scale(1);
    opacity: 1;
  }
}

/* Modal Enhancements */
.modal-large .modal-content {
  max-width: 600px;
}

.modal-fullscreen {
  padding: 20px;
}

.modal-fullscreen .modal-content {
  max-width: none;
  width: 100%;
  height: 100%;
  display: flex;
  flex-direction: column;
}

.modal-fullscreen .modal-body {
  flex: 1;
  overflow: hidden;
  padding: 0;
}

.form-row {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: 12px;
}

.form-group {
  margin-bottom: 14px;
}

.form-group label {
  display: block;
  font-size: 12px;
  font-weight: 500;
  color: var(--text-2);
  margin-bottom: 6px;
}

.form-group input[type='text'],
.form-group input[type='email'],
.form-group textarea,
.form-group select {
  width: 100%;
  background: var(--bg-1);
  border: 1px solid var(--border);
  border-radius: var(--radius);
  color: var(--text-1);
  font-family: var(--font-ui);
  font-size: 12px;
  padding: 8px 10px;
  outline: none;
  transition: border-color 0.15s;
}

.form-group input:focus,
.form-group textarea:focus,
.form-group select:focus {
  border-color: var(--primary);
}

.form-group textarea {
  resize: vertical;
  font-family: var(--font-mono);
  line-height: 1.5;
}

.radio-group {
  display: flex;
  flex-direction: column;
  gap: 8px;
}

.radio-group label {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 12px;
  color: var(--text-1);
  cursor: pointer;
}

/* Annotation Tools */
.annotation-tools {
  display: flex;
  gap: 6px;
  align-items: center;
}

.tool-btn {
  width: 32px;
  height: 32px;
  background: var(--bg-3);
  border: 1px solid var(--border);
  border-radius: var(--radius);
  color: var(--text-2);
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 14px;
  font-weight: 600;
  transition: all 0.15s;
}

.tool-btn:hover {
  background: var(--bg-4);
  color: var(--text-1);
}

.tool-btn.active {
  background: var(--primary);
  border-color: var(--primary);
  color: white;
}

.color-picker {
  margin-left: 8px;
}

.color-picker input[type='color'] {
  width: 32px;
  height: 32px;
  border: 1px solid var(--border);
  border-radius: var(--radius);
  cursor: pointer;
}

#annotation-canvas {
  width: 100%;
  height: 100%;
  background: var(--bg-1);
  cursor: crosshair;
}

/* Responsive Adjustments */
@media (max-width: 1200px) {
  .review-panel {
    width: 320px;
    min-width: 320px;
  }
}

@media (max-width: 768px) {
  .review-panel {
    position: fixed;
    width: 100%;
    max-width: 100%;
    right: 0;
    top: var(--toolbar-h);
    bottom: 0;
    z-index: 1000;
  }

  .metrics-cards {
    grid-template-columns: 1fr;
  }

  .form-row {
    grid-template-columns: 1fr;
  }
}
```

### Phase 3: JavaScript Implementation

This is the most complex part. I'll create a detailed plan for extending [`main.js`](SANDBOX_PREVIEW_FE/main.js:1):

**Key additions to SandboxEnvironment class:**

1. **Review Mode State**
2. **Review Session Management**
3. **Comments System**
4. **Issues Tracker**
5. **Test Runner**
6. **Performance Monitor**
7. **Screenshot Capture**
8. **Session Recording**
9. **Export Functionality**

Due to length constraints, I'll create a separate detailed JavaScript implementation plan.

## Summary

This plan provides a comprehensive roadmap to enhance SANDBOX_PREVIEW_FE with:

✅ **Review Mode Toggle** - Switch between development and review modes
✅ **Review Panel** - Collapsible sidebar with tabs for comments, issues, tests, metrics
✅ **Floating Toolbar** - Quick access tools on preview iframe
✅ **Testing Tab** - Dedicated console tab for test results
✅ **Modals** - Comment, issue, export, and annotation modals
✅ **Approval Workflow** - Checklist-based deployment approval
✅ **Performance Monitoring** - Real-time metrics collection
✅ **Export Functionality** - JSON/PDF/HTML export options

## Next Steps

1. Review this plan and approve the approach
2. Switch to **Code mode** to begin implementation
3. Start with Phase 1 (HTML structure updates)
4. Continue with Phase 2 (CSS styling)
5. Complete with Phase 3 (JavaScript functionality)

**Estimated Implementation Time:** 5-7 days for full feature set
