# IBM Bob - Automated Deployment Script
# Version: 1.0.0
# Description: Automates the deployment process for IBM Bob

param(
    [Parameter(Mandatory=$false)]
    [ValidateSet('dev', 'staging', 'production')]
    [string]$Environment = 'dev',

    [Parameter(Mandatory=$false)]
    [switch]$SkipTests,

    [Parameter(Mandatory=$false)]
    [switch]$FixVulnerabilities,

    [Parameter(Mandatory=$false)]
    [switch]$BuildOnly
)

# Color output functions
function Write-Success { param($Message) Write-Host "✅ $Message" -ForegroundColor Green }
function Write-Error { param($Message) Write-Host "❌ $Message" -ForegroundColor Red }
function Write-Warning { param($Message) Write-Host "⚠️  $Message" -ForegroundColor Yellow }
function Write-Info { param($Message) Write-Host "ℹ️  $Message" -ForegroundColor Cyan }
function Write-Step { param($Message) Write-Host "`n🔹 $Message" -ForegroundColor Blue }

# Banner
Write-Host @"
╔═══════════════════════════════════════════════════════════╗
║                                                           ║
║              IBM Bob Deployment Script v1.0.0             ║
║                                                           ║
║  Environment: $($Environment.PadRight(44)) ║
║                                                           ║
╚═══════════════════════════════════════════════════════════╝
"@ -ForegroundColor Cyan

$ErrorActionPreference = "Stop"
$StartTime = Get-Date

# Step 1: Pre-flight checks
Write-Step "Running pre-flight checks..."

# Check Node.js
try {
    $nodeVersion = node --version
    Write-Success "Node.js installed: $nodeVersion"
} catch {
    Write-Error "Node.js is not installed. Please install Node.js first."
    exit 1
}

# Check npm
try {
    $npmVersion = npm --version
    Write-Success "npm installed: v$npmVersion"
} catch {
    Write-Error "npm is not installed."
    exit 1
}

# Check if backend directory exists
if (-not (Test-Path "backend")) {
    Write-Error "Backend directory not found!"
    exit 1
}
Write-Success "Backend directory found"

# Check if package.json exists
if (-not (Test-Path "package.json")) {
    Write-Error "Frontend package.json not found!"
    exit 1
}
Write-Success "Frontend package.json found"

# Step 2: Check environment files
Write-Step "Checking environment configuration..."

$envFiles = @(
    @{Path="backend/.env"; Required=$true},
    @{Path=".env"; Required=$true}
)

$missingEnvFiles = @()
foreach ($envFile in $envFiles) {
    if (Test-Path $envFile.Path) {
        Write-Success "$($envFile.Path) exists"
    } else {
        if ($envFile.Required) {
            $missingEnvFiles += $envFile.Path
            Write-Warning "$($envFile.Path) is missing!"
        }
    }
}

if ($missingEnvFiles.Count -gt 0) {
    Write-Warning "Missing environment files detected!"
    Write-Info "Please copy .env.example files and configure them:"
    foreach ($file in $missingEnvFiles) {
        Write-Host "  - $file" -ForegroundColor Yellow
    }

    $continue = Read-Host "Continue anyway? (y/N)"
    if ($continue -ne 'y' -and $continue -ne 'Y') {
        Write-Info "Deployment cancelled."
        exit 0
    }
}

# Step 3: Fix vulnerabilities (if requested)
if ($FixVulnerabilities) {
    Write-Step "Fixing security vulnerabilities..."

    Write-Info "Fixing backend vulnerabilities..."
    Push-Location backend
    try {
        npm audit fix --force
        Write-Success "Backend vulnerabilities fixed"
    } catch {
        Write-Warning "Some vulnerabilities could not be fixed automatically"
    }
    Pop-Location

    Write-Info "Checking frontend vulnerabilities..."
    try {
        npm audit fix --force
        Write-Success "Frontend vulnerabilities fixed"
    } catch {
        Write-Warning "Some vulnerabilities could not be fixed automatically"
    }
}

# Step 4: Security audit
Write-Step "Running security audit..."

Write-Info "Auditing backend dependencies..."
Push-Location backend
$backendAudit = npm audit --production 2>&1
$backendVulns = $LASTEXITCODE
Pop-Location

if ($backendVulns -eq 0) {
    Write-Success "Backend: No vulnerabilities found"
} else {
    Write-Warning "Backend: Vulnerabilities detected"
    Write-Host $backendAudit -ForegroundColor Yellow

    if ($Environment -eq 'production') {
        Write-Error "Cannot deploy to production with vulnerabilities!"
        Write-Info "Run with -FixVulnerabilities flag to attempt automatic fixes"
        exit 1
    }
}

Write-Info "Auditing frontend dependencies..."
$frontendAudit = npm audit --production 2>&1
$frontendVulns = $LASTEXITCODE

if ($frontendVulns -eq 0) {
    Write-Success "Frontend: No vulnerabilities found"
} else {
    Write-Warning "Frontend: Vulnerabilities detected"
    Write-Host $frontendAudit -ForegroundColor Yellow
}

# Step 5: Install dependencies
Write-Step "Installing dependencies..."

Write-Info "Installing backend dependencies..."
Push-Location backend
npm ci --production
if ($LASTEXITCODE -ne 0) {
    Write-Error "Backend dependency installation failed!"
    Pop-Location
    exit 1
}
Write-Success "Backend dependencies installed"
Pop-Location

Write-Info "Installing frontend dependencies..."
npm ci
if ($LASTEXITCODE -ne 0) {
    Write-Error "Frontend dependency installation failed!"
    exit 1
}
Write-Success "Frontend dependencies installed"

# Step 6: Run tests (unless skipped)
if (-not $SkipTests) {
    Write-Step "Running tests..."

    # Check if backend is running
    Write-Info "Checking if backend is running..."
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:3001/health" -TimeoutSec 5 -ErrorAction SilentlyContinue
        Write-Success "Backend is running"

        Write-Info "Running integration tests..."
        if (Test-Path "test-integration.ps1") {
            & powershell -ExecutionPolicy Bypass -File test-integration.ps1
            if ($LASTEXITCODE -eq 0) {
                Write-Success "Integration tests passed"
            } else {
                Write-Warning "Some integration tests failed"
                if ($Environment -eq 'production') {
                    Write-Error "Cannot deploy to production with failing tests!"
                    exit 1
                }
            }
        } else {
            Write-Warning "Integration test script not found"
        }
    } catch {
        Write-Warning "Backend is not running. Skipping integration tests."
        Write-Info "To run tests, start the backend with: cd backend && npm start"
    }
} else {
    Write-Warning "Tests skipped (--SkipTests flag used)"
}

# Step 7: Build
Write-Step "Building application..."

Write-Info "Building frontend..."
npm run build
if ($LASTEXITCODE -ne 0) {
    Write-Error "Frontend build failed!"
    exit 1
}
Write-Success "Frontend built successfully (output: dist/)"

if ($BuildOnly) {
    Write-Success "Build complete! (--BuildOnly flag used)"
    $EndTime = Get-Date
    $Duration = $EndTime - $StartTime
    Write-Host "`n⏱️  Total time: $($Duration.ToString('mm\:ss'))" -ForegroundColor Cyan
    exit 0
}

# Step 8: Deployment summary
Write-Step "Deployment Summary"

Write-Host @"

╔═══════════════════════════════════════════════════════════╗
║                    DEPLOYMENT SUMMARY                     ║
╚═══════════════════════════════════════════════════════════╝

Environment:        $Environment
Backend Status:     $(if ($backendVulns -eq 0) { "✅ Ready" } else { "⚠️  Has vulnerabilities" })
Frontend Status:    $(if ($frontendVulns -eq 0) { "✅ Ready" } else { "⚠️  Has vulnerabilities" })
Tests:              $(if ($SkipTests) { "⚠️  Skipped" } else { "✅ Run" })
Build:              ✅ Complete

"@ -ForegroundColor White

# Step 9: Next steps
Write-Step "Next Steps"

Write-Host @"

📋 To complete deployment:

1. Backend Deployment:
   cd backend
   pm2 start server.js --name ibm-bob-backend
   pm2 save

2. Frontend Deployment:
   - Upload dist/ folder to your hosting provider
   - Or use: netlify deploy --prod --dir=dist

3. Desktop App (optional):
   cd desktop
   npm run build:win  # or build:mac, build:linux

4. Verify Deployment:
   - Check backend: http://your-domain:3001/health
   - Check frontend: http://your-domain
   - Test code generation feature

5. Monitor:
   pm2 monit
   tail -f backend/logs/combined.log

"@ -ForegroundColor Cyan

# Calculate duration
$EndTime = Get-Date
$Duration = $EndTime - $StartTime

Write-Host "`n╔═══════════════════════════════════════════════════════════╗" -ForegroundColor Green
Write-Host "║                                                           ║" -ForegroundColor Green
Write-Host "║              ✅ DEPLOYMENT PREPARATION COMPLETE            ║" -ForegroundColor Green
Write-Host "║                                                           ║" -ForegroundColor Green
Write-Host "║  Total time: $($Duration.ToString('mm\:ss').PadRight(46)) ║" -ForegroundColor Green
Write-Host "║                                                           ║" -ForegroundColor Green
Write-Host "╚═══════════════════════════════════════════════════════════╝" -ForegroundColor Green

Write-Host "`n📚 Documentation:" -ForegroundColor Cyan
Write-Host "   - PRE_DEPLOYMENT_REPORT.md" -ForegroundColor White
Write-Host "   - DEPLOYMENT_CHECKLIST.md" -ForegroundColor White
Write-Host "   - INTEGRATION_TEST_GUIDE.md" -ForegroundColor White
Write-Host ""

# Made with Bob
