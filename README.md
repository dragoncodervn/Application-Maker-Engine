# IBM Bob App Engine - Frontend

An AI-powered application generator with a freeform canvas interface, built for rapid prototyping and development during a 48-hour hackathon.

## 🚀 Features

- **Freeform Canvas Interface** - Drag-and-drop sticky notes to organize ideas and requirements
- **AI Chat Integration** - Powered by IBM watsonx.ai for intelligent code generation
- **Real-time Code Generation** - Watch your ideas transform into working code instantly
- **Desktop Export** - Export generated applications as standalone desktop apps
- **Monaco Editor** - Professional code editing experience with syntax highlighting
- **State Management** - Efficient state handling with Zustand

## 🛠️ Tech Stack

- **React 18** - Modern React with hooks and concurrent features
- **TypeScript** - Type-safe development experience
- **Vite** - Lightning-fast build tool and dev server
- **Zustand** - Lightweight state management
- **React DnD** - Drag-and-drop functionality
- **Monaco Editor** - VS Code's editor for the web

## 📋 Prerequisites

Before you begin, ensure you have the following installed:

- **Node.js** 18.0.0 or higher
- **npm** 9.0.0 or higher

Check your versions:

```bash
node --version
npm --version
```

## 🔧 Installation

1. Clone the repository:

```bash
git clone <repository-url>
cd TheAIAgentForAPPMaker
```

2. Install dependencies:

```bash
npm install
```

3. Set up environment variables:

```bash
# Copy the example environment file
cp .env.example .env

# Edit .env with your actual values
```

## 🚦 Getting Started

### Development Server

Start the development server with hot module replacement:

```bash
npm run dev
```

The application will be available at **http://localhost:5173**

### Build for Production

Create an optimized production build:

```bash
npm run build
```

The built files will be in the `dist/` directory.

### Preview Production Build

Preview the production build locally:

```bash
npm run preview
```

### Code Quality

Run ESLint to check for code issues:

```bash
npm run lint
```

Format code with Prettier:

```bash
npm run format
```

## ✨ New Features

### 🎯 Template Selector

Choose from 6 pre-built templates to quickly start your project:

- E-Commerce Platform
- Task Management App
- REST API Service
- Mobile Application
- Data Processing Pipeline
- Machine Learning Model

### 🔍 Live Code Preview

View generated code in a safe, isolated sandbox environment with:

- Side-by-side preview and source code view
- Copy to clipboard functionality
- Download as file
- Support for multiple programming languages

### 🤖 IBM watsonx.ai Integration

Real AI-powered features using IBM Granite models:

- Intelligent chat assistance
- Code generation
- Code explanation
- Context-aware responses

### 📦 Export Functionality

Export your projects in multiple formats:

- **JSON**: Complete project data
- **Markdown**: Human-readable documentation
- **HTML**: Styled, standalone document

**For detailed documentation, see [FEATURES.md](./FEATURES.md).**

## 📁 Project Structure

```
src/
├── components/       # Reusable React components
├── pages/           # Page-level components
├── store/           # Zustand state management stores
├── hooks/           # Custom React hooks
├── services/        # API and external service integrations
├── types/           # TypeScript type definitions
├── utils/           # Utility functions and helpers
├── styles/          # Global styles and theme
├── assets/          # Static assets (images, fonts, etc.)
└── App.tsx          # Root application component
```

## 🔐 Environment Variables

This project uses environment variables for configuration. See `.env.example` for all available options.

Required variables:

- `VITE_API_BASE_URL` - Backend API endpoint
- `VITE_WATSONX_API_KEY` - IBM watsonx.ai API key
- `VITE_WATSONX_PROJECT_ID` - IBM watsonx.ai project ID

**Important:** Never commit your `.env` file to version control. It's already included in `.gitignore`.

## 🤝 Contributing

We welcome contributions! Please see [CONTRIBUTING.md](CONTRIBUTING.md) for detailed guidelines on:

- Code style and formatting
- Branch naming conventions
- Commit message format
- Pull request process
- Component development guidelines

## 📝 Available Scripts

| Script            | Description               |
| ----------------- | ------------------------- |
| `npm run dev`     | Start development server  |
| `npm run build`   | Build for production      |
| `npm run preview` | Preview production build  |
| `npm run lint`    | Run ESLint                |
| `npm run format`  | Format code with Prettier |

## 🏗️ Development Workflow

1. Create a feature branch from `main`
2. Make your changes following the code style guidelines
3. Test your changes locally
4. Run linting and formatting
5. Commit with conventional commit messages
6. Push and create a pull request

## 🐛 Troubleshooting

### Port Already in Use

If port 5173 is already in use, Vite will automatically try the next available port. Check the terminal output for the actual URL.

### Module Not Found Errors

Try clearing the node_modules and reinstalling:

```bash
rm -rf node_modules package-lock.json
npm install
```

### TypeScript Errors

Ensure your IDE is using the workspace TypeScript version:

```bash
# In VS Code: Cmd/Ctrl + Shift + P
# Type: "TypeScript: Select TypeScript Version"
# Choose "Use Workspace Version"
```

## 📄 License

This project was created for a 48-hour hackathon. Please check with the project maintainers for licensing information.

## 🙏 Acknowledgments

- IBM watsonx.ai for AI capabilities
- The React and Vite communities
- All hackathon participants and contributors

---

**Happy Coding! 🎉**
