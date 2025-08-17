# Test Runner Script
# Runs all Pester tests for the PowerShell module

param(
    [string]$TestPath = "tests",
    [switch]$Coverage,
    [string]$OutputFormat = "NUnitXml"
)

Write-Host "Running PowerShell module tests..." -ForegroundColor Green

# Import Pester module
Import-Module Pester -Force

# Configure Pester
$pesterConfig = New-PesterConfiguration
$pesterConfig.Run.Path = $TestPath
$pesterConfig.Output.Verbosity = 'Detailed'

if ($Coverage) {
    $pesterConfig.CodeCoverage.Enabled = $true
    $pesterConfig.CodeCoverage.Path = "src/functions/**/*.ps1"
}

if ($OutputFormat -eq "NUnitXml") {
    $pesterConfig.TestResult.Enabled = $true
    $pesterConfig.TestResult.OutputFormat = 'NUnitXml'
    $pesterConfig.TestResult.OutputPath = 'TestResults.xml'
}

# Run tests
$result = Invoke-Pester -Configuration $pesterConfig

# Display results
Write-Host "`nTest Results:" -ForegroundColor Yellow
Write-Host "Passed: $($result.PassedCount)" -ForegroundColor Green
Write-Host "Failed: $($result.FailedCount)" -ForegroundColor Red
Write-Host "Skipped: $($result.SkippedCount)" -ForegroundColor Yellow

if ($result.FailedCount -gt 0) {
    exit 1
}