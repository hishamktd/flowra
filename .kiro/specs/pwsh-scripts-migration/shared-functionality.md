# Shared Functionality Extraction Plan

## Overview

This document identifies common functionality across the PowerShell scripts that can be extracted into private helper functions to reduce code duplication and improve maintainability.

## Identified Shared Functionality

### 1. Environment File Parsing (`EnvironmentHelpers.ps1`)

**Used by**: `ws.ps1`, `kie.ps1`, `common.ps1` (path-scripts)

**Common Pattern**:
```powershell
$envFile = Join-Path $PSScriptRoot "../.env"
if (Test-Path $envFile) {
    $envContent = Get-Content $envFile | Where-Object { $_ -notmatch '^\s*#' -and $_ -match '=' }
    $envVars = @{}
    foreach ($line in $envContent) {
        if ($line -match '^\s*([^=]+?)\s*=\s*"(.*)"\s*$') {
            $envVars[$Matches[1]] = $Matches[2]
        }
    }
}
```

**Proposed Helper Functions**:
```powershell
function Get-EnvironmentVariables {
    param(
        [string]$EnvFilePath,
        [string[]]$RequiredVariables = @()
    )
    # Parse .env file and return hashtable
    # Validate required variables exist
    # Handle quoted and unquoted values
    # Skip comments and empty lines
}

function Test-EnvironmentFile {
    param([string]$EnvFilePath)
    # Validate .env file exists and is readable
}
```

### 2. Package Manager Detection (`PackageManagerHelpers.ps1`)

**Used by**: `build.ps1`, `dev.ps1`, `install-pkg.ps1`, `lint-fix.ps1`

**Common Pattern**:
```powershell
$pnpmCmd = Get-Command "pnpm" -ErrorAction SilentlyContinue
$npmCmd = Get-Command "npm" -ErrorAction SilentlyContinue
$yarnCmd = Get-Command "yarn" -ErrorAction SilentlyContinue

if ($pnpmCmd) {
    # Use pnpm
} elseif ($npmCmd) {
    # Use npm
} elseif ($yarnCmd) {
    # Use yarn
}
```

**Proposed Helper Functions**:
```powershell
function Get-AvailablePackageManager {
    param([string[]]$PreferredOrder = @("pnpm", "npm", "yarn"))
    # Return the first available package manager from preferred order
    # Return object with Name, Command, and IsAvailable properties
}

function Invoke-PackageManagerCommand {
    param(
        [string]$Command,
        [string[]]$Arguments = @(),
        [string]$PackageManager = $null
    )
    # Execute package manager command with proper argument handling
    # Auto-detect package manager if not specified
    # Handle different argument patterns for different managers
}

function Test-NodeProject {
    param([string]$Path = ".")
    # Validate package.json exists
    # Check for node_modules directory
    # Validate specific scripts exist in package.json
}
```

### 3. Git Command Execution (`GitHelpers.ps1`)

**Used by**: All git-scripts

**Common Patterns**:
```powershell
# Git command execution with error handling
git <command> <args>
if ($?) {
    # Success handling
} else {
    # Error handling
}

# Current branch detection
$currentBranch = git rev-parse --abbrev-ref HEAD
$currentBranch = git symbolic-ref --short HEAD

# Repository validation
$gitDir = git rev-parse --git-dir 2>$null
if ($LASTEXITCODE -eq 0) {
    # In git repository
}
```

**Proposed Helper Functions**:
```powershell
function Invoke-GitCommand {
    param(
        [string]$Command,
        [string[]]$Arguments = @(),
        [switch]$SuppressOutput,
        [switch]$ReturnExitCode
    )
    # Execute git command with consistent error handling
    # Return output, exit code, or both
    # Handle different output requirements
}

function Get-GitCurrentBranch {
    # Get current branch name with error handling
    # Return null if not in git repository
}

function Test-GitRepository {
    param([string]$Path = ".")
    # Check if path is within a git repository
    # Return repository root path if found
}

function Get-GitBranches {
    param(
        [switch]$Local,
        [switch]$Remote,
        [switch]$All
    )
    # Get branch list with consistent formatting
    # Handle different branch listing options
}

function Test-GitInstallation {
    # Verify git is installed and accessible
    # Return version information
}
```

### 4. Colored Output and Formatting (`OutputHelpers.ps1`)

**Used by**: Multiple scripts across all categories

**Common Patterns**:
```powershell
Write-Host "Message" -ForegroundColor Green
Write-Host "Error" -ForegroundColor Red
Write-Host "`e[1;34mBlue Text`e[0m"  # ANSI codes
```

**Proposed Helper Functions**:
```powershell
function Write-ColoredOutput {
    param(
        [string]$Message,
        [ValidateSet("Success", "Error", "Warning", "Info", "Highlight")]
        [string]$Type = "Info",
        [switch]$NoNewline
    )
    # Consistent color theming across all functions
    # Support for different message types
}

function Write-ProgressDots {
    param(
        [string]$Message = "Processing",
        [scriptblock]$ScriptBlock,
        [int]$DotInterval = 1000
    )
    # Show progress dots while executing long-running operations
    # Used by fetch.ps1 and potentially other operations
}

function Format-TableOutput {
    param(
        [object[]]$Data,
        [string[]]$Properties,
        [hashtable]$ColorMap = @{}
    )
    # Format tabular data with optional coloring
    # Used by various listing functions
}

function Write-SectionHeader {
    param(
        [string]$Title,
        [string]$Color = "Cyan"
    )
    # Consistent section headers across functions
    # Used by status.ps1 and help.ps1
}
```

### 5. File System Operations (`FileSystemHelpers.ps1`)

**Used by**: `count.ps1`, `search.ps1`, `show-tree.ps1`, `size.ps1`, `working.ps1`

**Common Patterns**:
```powershell
# Recursive directory traversal
Get-ChildItem -Path $Path -Recurse -File
Get-ChildItem -Path $Path -Recurse -Directory

# Path validation
if (Test-Path $path) { }
Resolve-Path $path -ErrorAction SilentlyContinue

# File filtering
$files | Where-Object { $_.Extension -eq ".ps1" }
```

**Proposed Helper Functions**:
```powershell
function Get-FilteredFiles {
    param(
        [string]$Path = ".",
        [string[]]$IncludeExtensions = @(),
        [string[]]$ExcludeExtensions = @(),
        [string[]]$IncludeFolders = @(),
        [string[]]$ExcludeFolders = @(),
        [switch]$Recursive = $true
    )
    # Unified file filtering logic
    # Support for multiple filter types
    # Case-insensitive matching
}

function Get-DirectorySize {
    param(
        [string]$Path,
        [switch]$Recursive = $true
    )
    # Calculate directory size with caching
    # Handle permission errors gracefully
}

function Test-PathSafely {
    param(
        [string]$Path,
        [switch]$IsDirectory,
        [switch]$IsFile
    )
    # Safe path testing with detailed error information
    # Handle different path types and permissions
}

function New-DirectoryIfNotExists {
    param([string]$Path)
    # Create directory structure if it doesn't exist
    # Handle permission errors
}
```

### 6. User Input and Confirmation (`InteractionHelpers.ps1`)

**Used by**: `commit.ps1`, `push.ps1`, `switch.ps1`, `revert.ps1`

**Common Patterns**:
```powershell
$message = Read-Host "Please enter a commit message"
$confirm = Read-Host "Are you sure? (y/n)"
if ($confirm -notmatch '^[yY]$') { return }
```

**Proposed Helper Functions**:
```powershell
function Get-UserInput {
    param(
        [string]$Prompt,
        [string]$DefaultValue = "",
        [switch]$Required,
        [string[]]$ValidValues = @()
    )
    # Standardized user input with validation
    # Support for default values and validation
}

function Get-UserConfirmation {
    param(
        [string]$Message,
        [string]$DefaultChoice = "N",
        [switch]$RequireExplicitYes
    )
    # Consistent confirmation prompts
    # Support for different default behaviors
}

function Show-SelectionMenu {
    param(
        [string]$Title,
        [string[]]$Options,
        [switch]$AllowMultiple
    )
    # Interactive selection menus
    # Used for branch selection, option choosing
}
```

### 7. Configuration Management (`ConfigurationHelpers.ps1`)

**Used by**: `working.ps1`, `help.ps1`, path scripts, theme scripts

**Common Patterns**:
```powershell
# File-based configuration storage
$configPath = "$env:USERPROFILE\config.txt"
$config | Out-File -FilePath $configPath
$config = Get-Content $configPath
```

**Proposed Helper Functions**:
```powershell
function Get-ModuleConfiguration {
    param(
        [string]$ConfigName,
        [hashtable]$DefaultValues = @{}
    )
    # Centralized configuration management
    # Support for user and system-level configs
}

function Set-ModuleConfiguration {
    param(
        [string]$ConfigName,
        [hashtable]$Configuration,
        [switch]$UserLevel,
        [switch]$SystemLevel
    )
    # Save configuration with proper error handling
    # Support for different configuration scopes
}

function Get-ConfigurationPath {
    param(
        [string]$ConfigName,
        [switch]$UserLevel = $true
    )
    # Standardized configuration file paths
    # Handle different operating systems
}
```

### 8. Project Detection and Validation (`ProjectHelpers.ps1`)

**Used by**: All dev-scripts, `working.ps1`

**Common Patterns**:
```powershell
# Project type detection
if (Test-Path "package.json") { }
if (Test-Path "*.csproj") { }

# Project name extraction
$projectName = (Get-Item (git rev-parse --show-toplevel)).Name
```

**Proposed Helper Functions**:
```powershell
function Get-ProjectInfo {
    param([string]$Path = ".")
    # Detect project type, name, and characteristics
    # Return structured project information
}

function Test-ProjectRequirements {
    param(
        [string]$ProjectType,
        [string[]]$RequiredFiles = @(),
        [string[]]$RequiredCommands = @()
    )
    # Validate project meets requirements for specific operations
    # Return detailed validation results
}

function Get-ProjectName {
    param([string]$Path = ".")
    # Extract project name from various sources
    # Git repository, package.json, directory name, etc.
}
```

### 9. Logging and Diagnostics (`LoggingHelpers.ps1`)

**Used by**: `revert.ps1`, potentially others for debugging

**Common Patterns**:
```powershell
$logFilePath = "$env:USERPROFILE\scripts_log.txt"
$timestamp = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
"$timestamp - $message" | Out-File -Append -FilePath $logFilePath
```

**Proposed Helper Functions**:
```powershell
function Write-ModuleLog {
    param(
        [string]$Message,
        [ValidateSet("Info", "Warning", "Error", "Debug")]
        [string]$Level = "Info",
        [string]$Category = "General"
    )
    # Centralized logging with levels and categories
    # Configurable log destinations
}

function Get-ModuleLogPath {
    param([string]$LogName = "PowerShell-Toolkit")
    # Standardized log file locations
    # Handle different operating systems
}

function Clear-ModuleLog {
    param(
        [string]$LogName = "PowerShell-Toolkit",
        [int]$KeepDays = 30
    )
    # Log rotation and cleanup
}
```

### 10. System Information (`SystemHelpers.ps1`)

**Used by**: `greetings.ps1`, potentially others

**Common Patterns**:
```powershell
$cpu = Get-CimInstance Win32_Processor | Select-Object -ExpandProperty Name
$ram = [Math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB, 2)
```

**Proposed Helper Functions**:
```powershell
function Get-SystemInfo {
    param([string[]]$Properties = @("CPU", "RAM", "OS"))
    # Cross-platform system information retrieval
    # Cached results for performance
}

function Get-TimeBasedGreeting {
    param([datetime]$CurrentTime = (Get-Date))
    # Generate time-appropriate greetings
    # Support for different cultures/languages
}
```

## Implementation Strategy

### Phase 1: Core Infrastructure Helpers
1. `OutputHelpers.ps1` - Essential for all functions
2. `FileSystemHelpers.ps1` - Used by many utility functions
3. `InteractionHelpers.ps1` - Used by interactive functions

### Phase 2: Domain-Specific Helpers
1. `GitHelpers.ps1` - For all git functions
2. `PackageManagerHelpers.ps1` - For all dev functions
3. `EnvironmentHelpers.ps1` - For path management functions

### Phase 3: Advanced Features
1. `ConfigurationHelpers.ps1` - For persistent settings
2. `ProjectHelpers.ps1` - For project detection
3. `LoggingHelpers.ps1` - For diagnostics
4. `SystemHelpers.ps1` - For system information

### Phase 4: Integration and Optimization
1. Cross-helper dependencies
2. Performance optimization
3. Error handling standardization
4. Documentation and examples

## File Organization

```
src/private/
├── OutputHelpers.ps1          # Colored output, formatting, progress
├── FileSystemHelpers.ps1      # File operations, path handling
├── InteractionHelpers.ps1     # User input, confirmations, menus
├── GitHelpers.ps1             # Git command execution, repository operations
├── PackageManagerHelpers.ps1  # Node.js package manager detection and execution
├── EnvironmentHelpers.ps1     # .env file parsing, environment management
├── ConfigurationHelpers.ps1   # Module configuration management
├── ProjectHelpers.ps1         # Project detection and validation
├── LoggingHelpers.ps1         # Centralized logging and diagnostics
└── SystemHelpers.ps1          # System information and utilities
```

## Benefits of Extraction

1. **Code Reuse**: Eliminate duplicate code across functions
2. **Consistency**: Standardized behavior across all functions
3. **Maintainability**: Single location for common functionality updates
4. **Testing**: Easier to test shared functionality in isolation
5. **Performance**: Optimized implementations with caching where appropriate
6. **Error Handling**: Consistent error handling patterns
7. **Cross-Platform**: Centralized platform-specific logic

## Migration Approach

1. **Extract First**: Create helper functions before migrating main functions
2. **Test Independently**: Unit test each helper function
3. **Gradual Adoption**: Migrate functions to use helpers incrementally
4. **Validate Behavior**: Ensure migrated functions maintain original behavior
5. **Optimize**: Improve performance and add features to helpers
6. **Document**: Comprehensive documentation for all helper functions

This shared functionality extraction will significantly improve the quality, maintainability, and consistency of the migrated PowerShell module while reducing code duplication and development time.