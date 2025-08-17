# Setup Environment Script
# This script sets up the development environment for the PowerShell module

param(
    [switch]$Force
)

Write-Host "Setting up PowerShell module development environment..." -ForegroundColor Green

# Check if required modules are installed
$requiredModules = @('Pester', 'PSScriptAnalyzer')

foreach ($module in $requiredModules) {
    if (-not (Get-Module -ListAvailable -Name $module)) {
        Write-Host "Installing $module..." -ForegroundColor Yellow
        Install-Module -Name $module -Scope CurrentUser -Force:$Force
    } else {
        Write-Host "$module is already installed." -ForegroundColor Green
    }
}

# Create test directories if they don't exist
$testDirs = @('tests/git-helpers', 'tests/system-helpers')
foreach ($dir in $testDirs) {
    if (-not (Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir -Force
        Write-Host "Created directory: $dir" -ForegroundColor Green
    }
}

Write-Host "Environment setup complete!" -ForegroundColor Green