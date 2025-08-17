# Script to Function Mapping Document

## Overview

This document provides a comprehensive mapping from existing PowerShell scripts in the pwsh-scripts repository to their corresponding functions in the PowerShell-Toolkit module structure.

## Complete Script Mapping Table

| Original Script Path | New Function Name | Module Category | Aliases | Status |
|---------------------|-------------------|-----------------|---------|---------|
| **Git Scripts** | | | | |
| `git-scripts/branch.ps1` | `Git-Branch` | git-helpers | `br`, `git-branch` | Planned |
| `git-scripts/commit.ps1` | `Git-Commit` | git-helpers | `git-commit` | Planned |
| `git-scripts/common.ps1` → add | `Git-Add` | git-helpers | `add`, `git-add` | Planned |
| `git-scripts/common.ps1` → stash | `Git-Stash` | git-helpers | `stash`, `git-stash` | Planned |
| `git-scripts/common.ps1` → apply | `Git-Apply` | git-helpers | `apply`, `git-apply` | Planned |
| `git-scripts/common.ps1` → differ | `Git-Differ` | git-helpers | `differ`, `git-differ` | Planned |
| `git-scripts/fetch.ps1` | `Git-Fetch` | git-helpers | `fetch`, `git-fetch` | Planned |
| `git-scripts/log.ps1` | `Git-Log` | git-helpers | `log`, `git-log` | Planned |
| `git-scripts/pull.ps1` | `Git-Pull` | git-helpers | `pull`, `git-pull` | Planned |
| `git-scripts/push.ps1` | `Git-Push` | git-helpers | `push`, `git-push` | Planned |
| `git-scripts/revert.ps1` | `Git-Revert` | git-helpers | `revert`, `git-revert` | Planned |
| `git-scripts/status.ps1` | `Git-Status` | git-helpers | `status`, `git-status` | Planned |
| `git-scripts/switch.ps1` | `Git-Switch` | git-helpers | `swap`, `git-switch` | Planned |
| `git-scripts/working.ps1` | `Git-Working` | git-helpers | `working`, `git-working` | Planned |
| **Utility Scripts** | | | | |
| `utility-scripts/count.ps1` | `Count-Items` | utility-helpers | `count-file`, `count` | Planned |
| `utility-scripts/greetings.ps1` | `Show-Greetings` | utility-helpers | `greetings` | Planned |
| `utility-scripts/help.ps1` | `Show-Help` | utility-helpers | `scripts`, `help` | Planned |
| `utility-scripts/say.ps1` | `Say-Text` | utility-helpers | `say` | Planned |
| `utility-scripts/search.ps1` | `Search-Content` | utility-helpers | `search`, `Search` | Planned |
| `utility-scripts/show-tree.ps1` | `Show-Tree` | utility-helpers | `show-tree`, `tree` | Planned |
| `utility-scripts/size.ps1` | `Get-Size` | utility-helpers | `size` | Planned |
| `utility-scripts/reload.ps1` | `Reload-Environment` | utility-helpers | `reload`, `Reload` | Planned |
| **Development Scripts** | | | | |
| `dev-scripts/build.ps1` | `Dev-Build` | dev-helpers | `build` | Planned |
| `dev-scripts/dev.ps1` | `Dev-Environment` | dev-helpers | `dev` | Planned |
| `dev-scripts/install-pkg.ps1` | `Install-Package` | dev-helpers | `install-pkg` | Planned |
| `dev-scripts/lint-fix.ps1` | `Lint-Fix` | dev-helpers | `lint:fix`, `lint-fix` | Planned |
| **Path Scripts** | | | | |
| `path-scripts/ws.ps1` | `Set-Workspace` | path-helpers | `ws` | Planned |
| `path-scripts/kie.ps1` | `Set-Kie` | path-helpers | `kie` | Planned |
| `path-scripts/common.ps1` | `Set-ScriptsPath` | path-helpers | `Scripts-Path` | Planned |
| **Theme Scripts** | | | | |
| `theme-scripts/oh-my-posh.ps1` | `Set-Theme` | theme-helpers | `oh-my-posh` | Planned |

## Detailed Function Specifications

### Git Helpers Category

#### Git-Branch
- **Original**: `git-scripts/branch.ps1`
- **Function Name**: `Git-Branch`
- **Parameters**:
  - `[switch]$List` (replaces `-ls`)
  - `[switch]$Remote` (replaces `-r`)
- **Features**: Branch listing with clipboard integration, current branch highlighting
- **Aliases**: `br`, `git-branch`

#### Git-Commit
- **Original**: `git-scripts/commit.ps1`
- **Function Name**: `Git-Commit`
- **Parameters**:
  - `[string]$Message`
  - `[string]$Flags`
- **Features**: Auto-staging, interactive message prompting, status validation
- **Aliases**: `git-commit`

#### Git-Add
- **Original**: `git-scripts/common.ps1` (add function)
- **Function Name**: `Git-Add`
- **Parameters**: None
- **Features**: Stage all changes (`git add .`)
- **Aliases**: `add`, `git-add`

#### Git-Stash
- **Original**: `git-scripts/common.ps1` (stash function)
- **Function Name**: `Git-Stash`
- **Parameters**: None
- **Features**: Stash with untracked files (`git stash -u`)
- **Aliases**: `stash`, `git-stash`

#### Git-Apply
- **Original**: `git-scripts/common.ps1` (apply function)
- **Function Name**: `Git-Apply`
- **Parameters**: None
- **Features**: Apply most recent stash
- **Aliases**: `apply`, `git-apply`

#### Git-Differ
- **Original**: `git-scripts/common.ps1` (differ function)
- **Function Name**: `Git-Differ`
- **Parameters**:
  - `[string]$Branch = "main"`
- **Features**: Compare current branch with specified branch
- **Aliases**: `differ`, `git-differ`

#### Git-Fetch
- **Original**: `git-scripts/fetch.ps1`
- **Function Name**: `Git-Fetch`
- **Parameters**:
  - `[switch]$All`
- **Features**: Async fetch with progress indication
- **Aliases**: `fetch`, `git-fetch`

#### Git-Log
- **Original**: `git-scripts/log.ps1`
- **Function Name**: `Git-Log`
- **Parameters**:
  - `[string]$LogFormat = "oneline"`
  - `[int]$MaxCommits = 10`
  - `[switch]$Detailed`
  - `[switch]$Graph`
- **Features**: Customizable log formats, usage help
- **Aliases**: `log`, `git-log`

#### Git-Pull
- **Original**: `git-scripts/pull.ps1`
- **Function Name**: `Git-Pull`
- **Parameters**:
  - `[string]$Branch = "main"`
- **Features**: Fetch and rebase pull
- **Aliases**: `pull`, `git-pull`

#### Git-Push
- **Original**: `git-scripts/push.ps1`
- **Function Name**: `Git-Push`
- **Parameters**:
  - `[string[]]$Flags`
- **Features**: Safe push with confirmation, current branch detection
- **Aliases**: `push`, `git-push`

#### Git-Revert
- **Original**: `git-scripts/revert.ps1`
- **Function Name**: `Git-Revert`
- **Parameters**:
  - `[string]$CommitHash = "HEAD"`
  - `[switch]$NoEdit`
  - `[switch]$Force`
- **Features**: Comprehensive logging, flexible revert options
- **Aliases**: `revert`, `git-revert`

#### Git-Status
- **Original**: `git-scripts/status.ps1`
- **Function Name**: `Git-Status`
- **Parameters**: None
- **Features**: Enhanced status with sections, ANSI colors, paging
- **Aliases**: `status`, `git-status`

#### Git-Switch
- **Original**: `git-scripts/switch.ps1`
- **Function Name**: `Git-Switch`
- **Parameters**:
  - `[string]$Branch = "main"`
- **Features**: Branch switching with creation option, validation
- **Aliases**: `swap`, `git-switch`

#### Git-Working
- **Original**: `git-scripts/working.ps1`
- **Function Name**: `Git-Working`
- **Parameters**:
  - `[string]$Command`
  - `[string]$Index` (for switch command)
- **Features**: Project-based branch management, file persistence
- **Aliases**: `working`, `git-working`

### Utility Helpers Category

#### Count-Items
- **Original**: `utility-scripts/count.ps1`
- **Function Name**: `Count-Items`
- **Parameters**:
  - `[switch]$Help`
  - `[string[]]$AvoidFolder`
  - `[string[]]$AvoidFile`
  - `[string[]]$OnlyFolder`
  - `[string[]]$OnlyFile`
- **Features**: Flexible file counting with filtering
- **Aliases**: `count-file`, `count`

#### Show-Greetings
- **Original**: `utility-scripts/greetings.ps1`
- **Function Name**: `Show-Greetings`
- **Parameters**: None
- **Features**: Time-based greetings, system info, git branch detection
- **Aliases**: `greetings`

#### Show-Help
- **Original**: `utility-scripts/help.ps1`
- **Function Name**: `Show-Help`
- **Parameters**:
  - `[string]$Command`
- **Features**: Comprehensive help system, script management
- **Aliases**: `scripts`, `help`

#### Say-Text
- **Original**: `utility-scripts/say.ps1`
- **Function Name**: `Say-Text`
- **Parameters**:
  - `[string]$Message = "Hi"`
- **Features**: Text-to-speech with System.Speech
- **Aliases**: `say`

#### Search-Content
- **Original**: `utility-scripts/search.ps1`
- **Function Name**: `Search-Content`
- **Parameters**:
  - `[string]$Name` (required)
  - `[string]$Path = "."`
  - `[switch]$CaseSensitive`
  - `[switch]$FullWord`
  - `[ValidateSet("File", "Folder", "Both")][string]$Type = "Both"`
- **Features**: Advanced search with regex, type filtering
- **Aliases**: `search`, `Search`

#### Show-Tree
- **Original**: `utility-scripts/show-tree.ps1`
- **Function Name**: `Show-Tree`
- **Parameters**:
  - `[string]$Path = "."`
  - `[string[]]$Exclude`
  - `[int]$Indent = 0`
- **Features**: Directory tree with Unicode characters, exclusion
- **Aliases**: `show-tree`, `tree`

#### Get-Size
- **Original**: `utility-scripts/size.ps1`
- **Function Name**: `Get-Size`
- **Parameters**:
  - `[string]$Path = "./"`
  - `[ValidateSet("bytes", "kb", "mb", "gb", "tb")][string]$Unit = "mb"`
  - `[switch]$List`
- **Features**: Size calculation with multiple units, listing mode
- **Aliases**: `size`

#### Reload-Environment
- **Original**: `utility-scripts/reload.ps1`
- **Function Name**: `Reload-Environment`
- **Parameters**: None
- **Features**: Screen reader control, PSReadLine reload
- **Aliases**: `reload`, `Reload`

### Development Helpers Category

#### Dev-Build
- **Original**: `dev-scripts/build.ps1`
- **Function Name**: `Dev-Build`
- **Parameters**: None
- **Features**: Multi-package manager build support, validation
- **Aliases**: `build`

#### Dev-Environment
- **Original**: `dev-scripts/dev.ps1`
- **Function Name**: `Dev-Environment`
- **Parameters**:
  - `[switch]$Turbo`
- **Features**: Development server with Turbo mode, environment management
- **Aliases**: `dev`

#### Install-Package
- **Original**: `dev-scripts/install-pkg.ps1`
- **Function Name**: `Install-Package`
- **Parameters**:
  - `[string[]]$PackageNames`
- **Features**: Multi-package manager installation, dependency handling
- **Aliases**: `install-pkg`

#### Lint-Fix
- **Original**: `dev-scripts/lint-fix.ps1`
- **Function Name**: `Lint-Fix`
- **Parameters**: None
- **Features**: Linting wrapper with package manager detection
- **Aliases**: `lint:fix`, `lint-fix`

### Path Helpers Category

#### Set-Workspace
- **Original**: `path-scripts/ws.ps1`
- **Function Name**: `Set-Workspace`
- **Parameters**: None
- **Features**: Environment file parsing, workspace navigation
- **Aliases**: `ws`

#### Set-Kie
- **Original**: `path-scripts/kie.ps1`
- **Function Name**: `Set-Kie`
- **Parameters**:
  - `[string]$Project`
- **Features**: Project-specific navigation, environment integration
- **Aliases**: `kie`

#### Set-ScriptsPath
- **Original**: `path-scripts/common.ps1`
- **Function Name**: `Set-ScriptsPath`
- **Parameters**: None
- **Features**: Scripts directory navigation
- **Aliases**: `Scripts-Path`

### Theme Helpers Category

#### Set-Theme
- **Original**: `theme-scripts/oh-my-posh.ps1`
- **Function Name**: `Set-Theme`
- **Parameters**:
  - `[string]$ThemePath` (to be parameterized from hardcoded path)
- **Features**: Oh My Posh theme initialization, theme validation
- **Aliases**: `oh-my-posh`

## Backward Compatibility Strategy

### Alias Implementation
All original script names will be available as aliases to maintain backward compatibility:

```powershell
# Git aliases
Set-Alias -Name "git-branch" -Value "Git-Branch"
Set-Alias -Name "git-commit" -Value "Git-Commit"
Set-Alias -Name "add" -Value "Git-Add"
Set-Alias -Name "stash" -Value "Git-Stash"
Set-Alias -Name "apply" -Value "Git-Apply"
Set-Alias -Name "differ" -Value "Git-Differ"
Set-Alias -Name "fetch" -Value "Git-Fetch"
Set-Alias -Name "log" -Value "Git-Log"
Set-Alias -Name "pull" -Value "Git-Pull"
Set-Alias -Name "push" -Value "Git-Push"
Set-Alias -Name "revert" -Value "Git-Revert"
Set-Alias -Name "status" -Value "Git-Status"
Set-Alias -Name "swap" -Value "Git-Switch"
Set-Alias -Name "working" -Value "Git-Working"

# Utility aliases
Set-Alias -Name "count-file" -Value "Count-Items"
Set-Alias -Name "greetings" -Value "Show-Greetings"
Set-Alias -Name "scripts" -Value "Show-Help"
Set-Alias -Name "say" -Value "Say-Text"
Set-Alias -Name "search" -Value "Search-Content"
Set-Alias -Name "show-tree" -Value "Show-Tree"
Set-Alias -Name "size" -Value "Get-Size"
Set-Alias -Name "reload" -Value "Reload-Environment"

# Development aliases
Set-Alias -Name "build" -Value "Dev-Build"
Set-Alias -Name "dev" -Value "Dev-Environment"
Set-Alias -Name "install-pkg" -Value "Install-Package"
Set-Alias -Name "lint:fix" -Value "Lint-Fix"

# Path aliases
Set-Alias -Name "ws" -Value "Set-Workspace"
Set-Alias -Name "kie" -Value "Set-Kie"

# Theme aliases
Set-Alias -Name "oh-my-posh" -Value "Set-Theme"
```

### Migration Helper Functions

#### Get-ScriptMapping
Returns the complete mapping of old script names to new function names.

#### Invoke-LegacyScript
Wrapper function that can execute new functions using old script syntax for complex migration scenarios.

## Implementation Priority

### Phase 1: Core Infrastructure
1. Shared functionality (private helpers)
2. Module structure setup
3. Basic function templates

### Phase 2: Simple Migrations
1. Say-Text, Show-Greetings, Reload-Environment
2. Set-Theme, Set-Workspace, Set-ScriptsPath
3. Git-Pull, Git-Add, Git-Stash, Git-Apply

### Phase 3: Medium Complexity
1. Count-Items, Search-Content, Show-Tree, Get-Size
2. Git-Branch, Git-Commit, Git-Fetch, Git-Log
3. Dev-Build, Dev-Environment, Install-Package, Lint-Fix

### Phase 4: Complex Migrations
1. Git-Status, Git-Switch, Git-Revert
2. Git-Working, Show-Help
3. Set-Kie (with project management)

### Phase 5: Integration and Testing
1. Comprehensive testing
2. Documentation updates
3. Backward compatibility validation

This mapping provides a clear roadmap for migrating all existing PowerShell scripts to the new module structure while maintaining full functionality and backward compatibility.