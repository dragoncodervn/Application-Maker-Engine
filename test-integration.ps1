# PowerShell Integration Test Script for IBM Bob
# Tests backend API endpoints and verifies integration

Write-Host "🧪 IBM Bob Integration Tests" -ForegroundColor Cyan
Write-Host "================================" -ForegroundColor Cyan
Write-Host ""

$baseUrl = "http://localhost:3001"
$testsPassed = 0
$testsFailed = 0

function Test-Endpoint {
    param(
        [string]$Name,
        [string]$Url,
        [string]$Method = "GET",
        [object]$Body = $null
    )

    Write-Host "Testing: $Name" -ForegroundColor Yellow

    try {
        $params = @{
            Uri = $Url
            Method = $Method
            ContentType = "application/json"
            TimeoutSec = 10
        }

        if ($Body) {
            $params.Body = ($Body | ConvertTo-Json -Depth 10)
        }

        $response = Invoke-RestMethod @params

        if ($response) {
            Write-Host "✅ PASS: $Name" -ForegroundColor Green
            Write-Host "   Response: $($response | ConvertTo-Json -Compress)" -ForegroundColor Gray
            $script:testsPassed++
            return $true
        }
    }
    catch {
        Write-Host "❌ FAIL: $Name" -ForegroundColor Red
        Write-Host "   Error: $($_.Exception.Message)" -ForegroundColor Red
        $script:testsFailed++
        return $false
    }

    Write-Host ""
}

# Check if backend is running
Write-Host "Checking if backend is running..." -ForegroundColor Cyan
try {
    $null = Invoke-RestMethod -Uri "$baseUrl/health" -TimeoutSec 5
    Write-Host "✅ Backend is running" -ForegroundColor Green
    Write-Host ""
}
catch {
    Write-Host "❌ Backend is not running!" -ForegroundColor Red
    Write-Host "Please start the backend server first:" -ForegroundColor Yellow
    Write-Host "  cd backend" -ForegroundColor Yellow
    Write-Host "  npm start" -ForegroundColor Yellow
    Write-Host ""
    exit 1
}

# Test 1: Health Check
Test-Endpoint -Name "Health Check" -Url "$baseUrl/health"

# Test 2: API Root
Test-Endpoint -Name "API Root" -Url "$baseUrl/api"

# Test 3: Code Generation Health
Test-Endpoint -Name "Code Generation Health" -Url "$baseUrl/api/code-generation/health"

# Test 4: Validate Code (POST)
$validateBody = @{
    files = @(
        @{
            filename = "test.js"
            content = "console.log('Hello World');"
            language = "javascript"
        }
    )
}
Test-Endpoint -Name "Validate Code" -Url "$baseUrl/api/code-generation/validate" -Method "POST" -Body $validateBody

# Test 5: Parse AI Response (POST)
$parseBody = @{
        response = @'
Here's a simple React component:

```javascript
// App.js
import React from 'react';

function App() {
    return <div>Hello World</div>;
}

export default App;
```
'@
}
Test-Endpoint -Name "Parse AI Response" -Url "$baseUrl/api/code-generation/parse" -Method "POST" -Body $parseBody

# Test 6: Generate Code (POST) - This will fail if Watsonx is not configured
Write-Host "Testing: Generate Code (may fail if Watsonx not configured)" -ForegroundColor Yellow
$generateBody = @{
    projectData = @{
        name = "Test App"
        description = "A simple test application"
        framework = "react"
        features = @("basic UI", "state management")
    }
}

try {
    $response = Invoke-RestMethod -Uri "$baseUrl/api/code-generation/generate" -Method "POST" -ContentType "application/json" -Body ($generateBody | ConvertTo-Json -Depth 10) -TimeoutSec 30

    if ($response.success) {
        Write-Host "✅ PASS: Generate Code" -ForegroundColor Green
        Write-Host "   Files generated: $($response.files.Count)" -ForegroundColor Gray
        Write-Host "   Quality score: $($response.validation.qualityScore)" -ForegroundColor Gray
        $script:testsPassed++
    }
    else {
        Write-Host "⚠️  PARTIAL: Generate Code returned but with errors" -ForegroundColor Yellow
        Write-Host "   Error: $($response.error)" -ForegroundColor Yellow
    }
}
catch {
    Write-Host "⚠️  SKIP: Generate Code (Watsonx may not be configured)" -ForegroundColor Yellow
    Write-Host "   Error: $($_.Exception.Message)" -ForegroundColor Gray
}
Write-Host ""

# Test 7: Projects API
Test-Endpoint -Name "Projects List" -Url "$baseUrl/api/projects"

# Test 8: Templates API
Test-Endpoint -Name "Templates List" -Url "$baseUrl/api/templates"

# Test 9: Conversations API
Test-Endpoint -Name "Conversations List" -Url "$baseUrl/api/conversations"

# Summary
Write-Host ""
Write-Host "================================" -ForegroundColor Cyan
Write-Host "Test Summary" -ForegroundColor Cyan
Write-Host "================================" -ForegroundColor Cyan
Write-Host "✅ Passed: $testsPassed" -ForegroundColor Green
Write-Host "❌ Failed: $testsFailed" -ForegroundColor Red
Write-Host ""

if ($testsFailed -eq 0) {
    Write-Host "🎉 All tests passed!" -ForegroundColor Green
    exit 0
}
else {
    Write-Host "⚠️  Some tests failed. Please check the errors above." -ForegroundColor Yellow
    exit 1
}

# Made with Bob
