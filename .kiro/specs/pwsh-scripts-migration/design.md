# Design Document

## Overview

This design outlines the migration of an existing PowerShell/Bash script repository into a structured PowerShell module. The migration will transform individual scripts into proper PowerShell functions while maintaining functionality and improving usability through consistent parameter handling, error management, and intelligent tab completion.

## Architecture

### Module Structure
The migrated module will follow the established PowerShell Toolkit structure with expanded categories:

```
PowerShell-Toolkit/
├─ src/
│  ├─ functions/
│  │  ├─ git-helpers/          # Git operations (existing + migrated)
│  │  ├─ utility-helpers/      # File operations, search, system info
│  │  ├─ dev-helpers/          # Build, lint, package management
│  │  ├─ path-helpers/         # Workspace navigation, path management
│  │  ├─ theme-helpers/        # Oh My Posh theme management
│  │  └─ system-helpers/       # System utilities (existing)
│  ├─ predictors/              # Enhanced tab completion
│  ├─ private/                 # Shared helper functions
│  └─ scripts/                 # Setup and utility scripts
├─ tests/                      # Comprehensive test suite
├─ docs/                       # Organized documentation
│  ├─ usage-git-helpers.md     # Git functions documentation
│  ├─ usage-utility-helpers.md # Utility functions documentation
│  ├─ usage-dev-helpers.md     # Development functions documentation
│  ├─ usage-path-helpers.md    # Path management documentation
│  ├─ usage-theme-helpers.md   # Theme management documentation
│  ├─ migration.md             # Migration guide and script mapping
│  ├─ aliases.md               # Available aliases for backward compatibility
│  ├─ contributors.md          # Contribution guidelines
│  └─ changelog.md             # Version history
└─ PowerShell-Toolkit.psd1     # Updated module manifest
```

### Function Naming Strategy
All migrated scripts will maintain their original naming format while being converted to proper PowerShell functions:

| Original Script | New Function Name | Category |
|----------------|-------------------|----------|
| git-scripts/branch.ps1 | Git-Branch | git-helpers |
| git-scripts/commit.ps1 | Git-Commit | git-helpers |
| git-scripts/status.ps1 | Git-Status | git-helpers |
| git-scripts/switch.ps1 | Git-Switch | git-helpers |
| git-scripts/pull.ps1 | Git-Pull | git-helpers |
| git-scripts/push.ps1 | Git-Push | git-helpers |
| git-scripts/fetch.ps1 | Git-Fetch | git-helpers |
| git-scripts/log.ps1 | Git-Log | git-helpers |
| git-scripts/revert.ps1 | Git-Revert | git-helpers |
| git-scripts/working.ps1 | Git-Working | git-helpers |
| utility-scripts/search.ps1 | Search-Content | utility-helpers |
| utility-scripts/count.ps1 | Count-Items | utility-helpers |
| utility-scripts/size.ps1 | Get-Size | utility-helpers |
| utility-scripts/show-tree.ps1 | Show-Tree | utility-helpers |
| utility-scripts/greetings.ps1 | Show-Greetings | utility-helpers |
| utility-scripts/say.ps1 | Say-Text | utility-helpers |
| utility-scripts/help.ps1 | Show-Help | utility-helpers |
| dev-scripts/build.ps1 | Dev-Build | dev-helpers |
| dev-scripts/dev.ps1 | Dev-Environment | dev-helpers |
| dev-scripts/install-pkg.ps1 | Install-Package | dev-helpers |
| dev-scripts/lint-fix.ps1 | Lint-Fix | dev-helpers |
| path-scripts/ws.ps1 | Set-Workspace | path-helpers |
| path-scripts/kie.ps1 | Set-Kie | path-helpers |
| theme-scripts/oh-my-posh.ps1 | Set-Theme | theme-helpers |

## Components and Interfaces

### 1. Git Helpers Enhancement
Extend existing git-helpers with migrated functions following original naming:

```powershell
# Git operations (maintaining original script naming)
function Git-Branch { }              # Branch operations (list, create, delete)
function Git-Commit { }              # Commit operations with enhanced options
function Git-Status { }              # Enhanced status with formatting
function Git-Switch { }              # Branch switching operations
function Git-Pull { }                # Pull operations
function Git-Push { }                # Push operations
function Git-Fetch { }               # Fetch operations
function Git-Log { }                 # Formatted log display
function Git-Revert { }              # Revert operations
function Git-Working { }             # Working directory status

# Keep existing functions with current naming
function Get-Branch { }              # Existing function
function Switch-Branch { }           # Existing function
function Delete-Branch { }           # Existing function
```

### 2. Utility Helpers
New category for file and system utilities following original naming:

```powershell
function Search-Content { }          # Enhanced search functionality
function Count-Items { }             # Count files/directories
function Get-Size { }                # Directory/file size calculation
function Show-Tree { }               # Tree view display
function Show-Greetings { }          # Greeting functionality
function Say-Text { }                # Text-to-speech functionality
function Show-Help { }               # Enhanced help system
```

### 3. Development Helpers
New category for development workflow following original naming:

```powershell
function Dev-Build { }               # Build process management
function Dev-Environment { }         # Development environment setup
function Install-Package { }         # Package installation wrapper
function Lint-Fix { }                # Code linting and fixing
```

### 4. Path Helpers
New category for navigation and path management following original naming:

```powershell
function Set-Workspace { }           # Workspace navigation (ws)
function Set-Kie { }                 # Kie-specific navigation
function Get-WorkspaceList { }       # Available workspaces
function Add-WorkspacePath { }       # Add new workspace paths
```

### 5. Theme Helpers
New category for terminal theming following original naming:

```powershell
function Set-Theme { }               # Theme switching (oh-my-posh)
function Get-Theme { }               # Current theme info
function Get-AvailableThemes { }     # List available themes
function Import-ThemeConfiguration { } # Theme configuration management
```

### 6. Enhanced Predictors
Expand predictor functionality:

```powershell
# GitPredictor (enhanced)
# BranchPredictor (enhanced)
# WorkspacePredictor (new)
# ThemePredictor (new)
# DevToolPredictor (new)
```

## Data Models

### Configuration Management
```powershell
# Module configuration structure
$ModuleConfig = @{
    Workspaces = @{
        Default = "C:\Projects"
        Paths = @("C:\Projects", "D:\Development")
    }
    Git = @{
        DefaultBranch = "main"
        AutoFetch = $true
    }
    Themes = @{
        Current = "amro"
        ThemePath = "$env:POSH_THEMES_PATH"
    }
    Development = @{
        DefaultLinter = "PSScriptAnalyzer"
        BuildTools = @("dotnet", "npm", "gradle")
    }
}
```

### Script Mapping Data
```powershell
# Migration mapping for backward compatibility
$ScriptMapping = @{
    "git-scripts/branch.ps1" = "Git-Branch"
    "git-scripts/commit.ps1" = "Git-Commit"
    "git-scripts/status.ps1" = "Git-Status"
    "git-scripts/switch.ps1" = "Git-Switch"
    "utility-scripts/search.ps1" = "Search-Content"
    "utility-scripts/count.ps1" = "Count-Items"
    "utility-scripts/size.ps1" = "Get-Size"
    "dev-scripts/build.ps1" = "Dev-Build"
    "path-scripts/ws.ps1" = "Set-Workspace"
    "theme-scripts/oh-my-posh.ps1" = "Set-Theme"
    # ... complete mapping
}
```

## Error Handling

### Centralized Error Management
```powershell
# Private helper for consistent error handling
function Write-ModuleError {
    param(
        [string]$Message,
        [string]$Category,
        [Exception]$Exception
    )
    
    $errorRecord = [System.Management.Automation.ErrorRecord]::new(
        $Exception,
        "$Category.Error",
        [System.Management.Automation.ErrorCategory]::InvalidOperation,
        $null
    )
    
    Write-Error $errorRecord
}
```

### Category-Specific Error Handling
- **Git Operations**: Handle repository not found, branch conflicts, merge issues
- **File Operations**: Handle permission errors, path not found, access denied
- **Development Tools**: Handle missing dependencies, build failures, linting errors
- **Path Management**: Handle invalid paths, permission issues, drive not available
- **Theme Management**: Handle missing themes, configuration errors, Oh My Posh not installed

## Testing Strategy

### Test Organization
```
tests/
├─ git-helpers/
│  ├─ Get-GitBranch.Tests.ps1
│  ├─ New-GitCommit.Tests.ps1
│  └─ ...
├─ utility-helpers/
│  ├─ Find-Content.Tests.ps1
│  ├─ Get-ItemCount.Tests.ps1
│  └─ ...
├─ dev-helpers/
├─ path-helpers/
└─ theme-helpers/
```

### Testing Approach
1. **Unit Tests**: Individual function testing with mocked dependencies
2. **Integration Tests**: Cross-function interaction testing
3. **Migration Tests**: Verify migrated functionality matches original behavior
4. **Cross-Platform Tests**: Ensure compatibility across Windows, Linux, macOS
5. **Performance Tests**: Validate performance improvements over original scripts

### Mock Strategy
- Mock external tools (git, npm, dotnet, etc.)
- Mock file system operations for consistent testing
- Mock network operations for build and package management
- Mock Oh My Posh for theme testing

## Migration Process

### Phase 1: Analysis and Preparation
1. Analyze existing scripts for functionality and dependencies
2. Create function specifications for each script
3. Identify shared functionality for private helpers
4. Plan backward compatibility approach

### Phase 2: Core Function Migration
1. Migrate Git helpers (extend existing)
2. Create utility helpers
3. Implement development helpers
4. Add path management helpers
5. Create theme management helpers

### Phase 3: Enhancement and Integration
1. Implement enhanced predictors
2. Create comprehensive test suite
3. Add configuration management
4. Implement error handling
5. Create documentation structure

### Phase 4: Validation and Documentation
1. Validate all migrated functionality
2. Create comprehensive documentation
3. Implement backward compatibility features
4. Performance testing and optimization
5. Final integration testing

## Backward Compatibility

### Alias Strategy
Create aliases for common script names to maintain backward compatibility:
```powershell
# In module loader - maintain original script names as aliases
Set-Alias -Name "git-branch" -Value "Git-Branch"
Set-Alias -Name "git-commit" -Value "Git-Commit"
Set-Alias -Name "git-status" -Value "Git-Status"
Set-Alias -Name "search" -Value "Search-Content"
Set-Alias -Name "count" -Value "Count-Items"
Set-Alias -Name "size" -Value "Get-Size"
Set-Alias -Name "show-tree" -Value "Show-Tree"
Set-Alias -Name "ws" -Value "Set-Workspace"
Set-Alias -Name "kie" -Value "Set-Kie"
# ... additional aliases for all migrated scripts
```

### Migration Helper Functions
```powershell
function Get-ScriptMapping {
    # Returns mapping of old script names to new functions
}

function Invoke-LegacyScript {
    # Wrapper to call new functions with old script syntax
}
```

## Performance Considerations

### Optimization Strategies
1. **Lazy Loading**: Load category-specific functions only when needed
2. **Caching**: Cache frequently accessed data (git status, workspace paths)
3. **Parallel Processing**: Use PowerShell jobs for long-running operations
4. **Native PowerShell**: Leverage PowerShell cmdlets over external tool calls where possible

### Memory Management
- Minimize global variables
- Proper disposal of objects and streams
- Efficient string handling for large outputs

## Security Considerations

### Input Validation
- Validate all file paths and prevent directory traversal
- Sanitize git commands to prevent injection
- Validate theme files before loading

### Execution Safety
- Use -WhatIf parameters for destructive operations
- Implement confirmation prompts for dangerous actions
- Secure handling of credentials and sensitive data

## Cross-Platform Compatibility

### Platform Detection
```powershell
function Get-PlatformInfo {
    return @{
        IsWindows = $IsWindows
        IsLinux = $IsLinux
        IsMacOS = $IsMacOS
        PathSeparator = [System.IO.Path]::DirectorySeparatorChar
    }
}
```

### Platform-Specific Implementations
- File system operations adapted for different path formats
- Tool detection and execution (git, npm, dotnet) across platforms
- Theme path handling for different Oh My Posh installations