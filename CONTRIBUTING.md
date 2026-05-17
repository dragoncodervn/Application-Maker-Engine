# Contributing to IBM Bob App Engine - Frontend

Thank you for your interest in contributing to the IBM Bob App Engine! This document provides guidelines and best practices for contributing to this project.

## 🎯 Code of Conduct

- Be respectful and inclusive
- Focus on constructive feedback
- Help create a welcoming environment for all contributors

## 🚀 Getting Started

1. Fork the repository
2. Clone your fork locally
3. Install dependencies: `npm install`
4. Create a new branch for your feature or fix
5. Make your changes
6. Test thoroughly
7. Submit a pull request

## 📝 Code Style

This project follows strict code style guidelines enforced by ESLint and Prettier.

### Automatic Formatting

Before committing, always run:

```bash
npm run format  # Format code with Prettier
npm run lint    # Check for linting issues
```

### Key Style Guidelines

- **Indentation**: 2 spaces (configured in .editorconfig)
- **Quotes**: Single quotes for strings
- **Semicolons**: Required at end of statements
- **Line Length**: Maximum 100 characters
- **Trailing Commas**: Use in multi-line objects and arrays

## 🌿 Branch Naming Convention

Use descriptive branch names with the following prefixes:

- `feature/` - New features
  - Example: `feature/add-canvas-zoom`
- `bugfix/` - Bug fixes
  - Example: `bugfix/fix-sticky-note-drag`
- `hotfix/` - Urgent production fixes
  - Example: `hotfix/api-connection-error`
- `docs/` - Documentation updates
  - Example: `docs/update-readme`
- `refactor/` - Code refactoring
  - Example: `refactor/simplify-state-management`
- `test/` - Test additions or modifications
  - Example: `test/add-canvas-tests`

## 💬 Commit Message Format

Follow the [Conventional Commits](https://www.conventionalcommits.org/) specification:

```
<type>(<scope>): <subject>

<body>

<footer>
```

### Types

- `feat:` - New feature
- `fix:` - Bug fix
- `docs:` - Documentation changes
- `style:` - Code style changes (formatting, missing semicolons, etc.)
- `refactor:` - Code refactoring without changing functionality
- `perf:` - Performance improvements
- `test:` - Adding or updating tests
- `chore:` - Maintenance tasks, dependency updates

### Examples

```bash
feat(canvas): add zoom controls to canvas interface

fix(chat): resolve message duplication issue

docs(readme): update installation instructions

refactor(store): simplify sticky note state management
```

## 🔄 Pull Request Process

1. **Create a Pull Request**
   - Use a clear, descriptive title
   - Reference any related issues (e.g., "Fixes #123")
   - Provide a detailed description of changes

2. **PR Description Template**
   ```markdown
   ## Description
   Brief description of what this PR does

   ## Type of Change
   - [ ] Bug fix
   - [ ] New feature
   - [ ] Breaking change
   - [ ] Documentation update

   ## Testing
   Describe how you tested these changes

   ## Screenshots (if applicable)
   Add screenshots for UI changes

   ## Checklist
   - [ ] Code follows project style guidelines
   - [ ] Self-review completed
   - [ ] Comments added for complex code
   - [ ] Documentation updated
   - [ ] No new warnings generated
   ```

3. **Review Process**
   - Ensure all CI checks pass
   - Address reviewer feedback promptly
   - Keep PR scope focused and manageable
   - Squash commits if requested

4. **Merging**
   - PRs require at least one approval
   - Maintainers will merge approved PRs
   - Delete branch after merge

## 🧩 Component Development Guidelines

### Functional Components

Always use functional components with hooks:

```typescript
// ✅ Good
import React, { useState } from 'react';

interface ButtonProps {
  label: string;
  onClick: () => void;
  disabled?: boolean;
}

export const Button: React.FC<ButtonProps> = ({ label, onClick, disabled = false }) => {
  const [isHovered, setIsHovered] = useState(false);

  return (
    <button
      onClick={onClick}
      disabled={disabled}
      onMouseEnter={() => setIsHovered(true)}
      onMouseLeave={() => setIsHovered(false)}
    >
      {label}
    </button>
  );
};
```

### TypeScript Interfaces

Define clear interfaces for all props and data structures:

```typescript
// ✅ Good - Clear interface definition
interface StickyNote {
  id: string;
  content: string;
  position: { x: number; y: number };
  color: string;
  createdAt: Date;
}

// ❌ Bad - Using 'any'
interface StickyNote {
  id: string;
  content: any;
  position: any;
}
```

### Prop Types

Always define prop types explicitly:

```typescript
// ✅ Good
interface CardProps {
  title: string;
  description?: string;
  onClose: () => void;
  children: React.ReactNode;
}

export const Card: React.FC<CardProps> = ({ title, description, onClose, children }) => {
  // Component implementation
};
```

## 🗄️ State Management

### Zustand Stores

Store files should be placed in `src/store/` and follow this pattern:

```typescript
// src/store/canvasStore.ts
import { create } from 'zustand';

interface CanvasState {
  zoom: number;
  pan: { x: number; y: number };
  setZoom: (zoom: number) => void;
  setPan: (pan: { x: number; y: number }) => void;
  resetView: () => void;
}

export const useCanvasStore = create<CanvasState>((set) => ({
  zoom: 1,
  pan: { x: 0, y: 0 },
  setZoom: (zoom) => set({ zoom }),
  setPan: (pan) => set({ pan }),
  resetView: () => set({ zoom: 1, pan: { x: 0, y: 0 } }),
}));
```

### Using Stores in Components

```typescript
import { useCanvasStore } from '@/store/canvasStore';

export const CanvasControls: React.FC = () => {
  const { zoom, setZoom, resetView } = useCanvasStore();

  return (
    <div>
      <button onClick={() => setZoom(zoom + 0.1)}>Zoom In</button>
      <button onClick={() => setZoom(zoom - 0.1)}>Zoom Out</button>
      <button onClick={resetView}>Reset</button>
    </div>
  );
};
```

## 📂 File Organization

### Directory Structure

Group files by feature, not by type:

```
✅ Good - Feature-based
src/
├── features/
│   ├── canvas/
│   │   ├── components/
│   │   │   ├── Canvas.tsx
│   │   │   ├── CanvasControls.tsx
│   │   │   └── index.ts
│   │   ├── hooks/
│   │   │   ├── useCanvasDrag.ts
│   │   │   └── index.ts
│   │   └── types.ts
│   └── chat/
│       ├── components/
│       ├── hooks/
│       └── types.ts

❌ Bad - Type-based
src/
├── components/
│   ├── Canvas.tsx
│   ├── CanvasControls.tsx
│   └── ChatWindow.tsx
├── hooks/
│   ├── useCanvasDrag.ts
│   └── useChatMessages.ts
```

### Index Files

Use `index.ts` files to export public APIs:

```typescript
// src/features/canvas/components/index.ts
export { Canvas } from './Canvas';
export { CanvasControls } from './CanvasControls';
export type { CanvasProps } from './Canvas';
```

### Import Order

Organize imports in this order:

1. External libraries (React, third-party packages)
2. Internal absolute imports (using @/ alias)
3. Relative imports
4. Type imports
5. Styles

```typescript
// ✅ Good
import React, { useState, useEffect } from 'react';
import { DndProvider } from 'react-dnd';

import { useCanvasStore } from '@/store/canvasStore';
import { Button } from '@/components/Button';

import { CanvasControls } from './CanvasControls';
import { calculatePosition } from './utils';

import type { CanvasProps } from './types';

import './Canvas.css';
```

## 🧪 Testing Guidelines

- Write tests for new features
- Maintain or improve code coverage
- Test edge cases and error scenarios
- Use descriptive test names

```typescript
describe('StickyNote', () => {
  it('should render with provided content', () => {
    // Test implementation
  });

  it('should call onDelete when delete button is clicked', () => {
    // Test implementation
  });

  it('should update position when dragged', () => {
    // Test implementation
  });
});
```

## 📚 Documentation

- Add JSDoc comments for complex functions
- Update README.md for new features
- Document breaking changes
- Include code examples where helpful

```typescript
/**
 * Calculates the optimal position for a new sticky note
 * to avoid overlapping with existing notes
 *
 * @param existingNotes - Array of existing sticky notes
 * @param preferredPosition - Desired position for the new note
 * @returns Adjusted position that avoids overlaps
 */
export function calculateOptimalPosition(
  existingNotes: StickyNote[],
  preferredPosition: Position
): Position {
  // Implementation
}
```

## ❓ Questions?

If you have questions or need help:

1. Check existing issues and discussions
2. Review the README.md and documentation
3. Ask in the project's communication channels
4. Create a new issue with the "question" label

## 🎉 Thank You!

Your contributions make this project better for everyone. We appreciate your time and effort!

---

**Happy Contributing! 🚀**