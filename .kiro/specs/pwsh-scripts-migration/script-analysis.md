# PowerShell Scripts Migration Analysis

## Overview

This document provides a comprehensive analysis of all PowerShell scripts in the pwsh-scripts repository that need to be migrated to the PowerShell-Toolkit module structure. The analysis includes functionality mapping, parameter identification, shared functionality extraction, and dependency documentation.

## Script Categories and Analysis

### 1. Git Scripts (git-scripts/)

#### 1.1 branch.ps1 → Git-Branch
- **Functionality**: Branch management with listing and current branch display
- **Parameters**: 
  - `-ls` (switch): List all branches
  - `-r` (switch): List remote branches
- **Features**:
  - Numbered branch listing with clipboard integration
  - Current branch highlighting in green
  - Lazy loading pattern
- **Dependencies**: git command-line tool
- **Shared Functionality**: Clipboard operations, colored output

#### 1.2 commit.ps1 → Git-Commit
- **Functionality**: Simplified commit workflow with staging and message prompting
- **Parameters**:
  - `-message` (string): Commit message (optional)
  - `-flags` (string): Additional git commit flags (optional)
- **Features**:
  - Automatic staging with `git add .`
  - Interactive message prompting
  - Status checking before commit
- **Dependencies**: git command-line tool
- **Shared Functionality**: User input prompting, status validation

#### 1.3 common.ps1 → Multiple Functions
Contains several utility functions:
- **add** → Git-Add: Simple `git add .` wrapper
- **stash** → Git-Stash: Stash with untracked files (`git stash -u`)
- **apply** → Git-Apply: Apply most recent stash
- **differ** → Git-Differ: Compare branches with default "main"
- **Dependencies**: git command-line tool
- **Shared Functionality**: Git command execution, error handling

#### 1.4 fetch.ps1 → Git-Fetch
- **Functionality**: Fetch with visual progress feedback
- **Parameters**:
  - `-All` (switch): Fetch from all remotes
- **Features**:
  - Asynchronous execution with progress dots
  - Colored output feedback
- **Dependencies**: git command-line tool
- **Shared Functionality**: Progress indication, async operations

#### 1.5 log.ps1 → Git-Log
- **Functionality**: Customizable git log display
- **Parameters**:
  - `-LogFormat` (string): Output format (oneline, short, full, custom)
  - `-MaxCommits` (int): Number of commits to show (default: 10)
  - `-Detailed` (switch): Show detailed commit info
  - `-Graph` (switch): Show ASCII graph
- **Features**:
  - Multiple format options
  - Usage help display
- **Dependencies**: git command-line tool
- **Shared Functionality**: Format string handling, help display

#### 1.6 pull.ps1 → Git-Pull
- **Functionality**: Pull with rebase from specified branch
- **Parameters**:
  - `-branch` (string): Branch to pull from (default: "main")
- **Features**:
  - Automatic fetch before pull
  - Rebase by default
- **Dependencies**: git command-line tool
- **Shared Functionality**: Branch validation

#### 1.7 push.ps1 → Git-Push
- **Functionality**: Safe push with confirmation for flags
- **Parameters**:
  - Variable arguments for git push flags
- **Features**:
  - Current branch detection
  - Confirmation prompts for flags
  - Colored output
- **Dependencies**: git command-line tool
- **Shared Functionality**: User confirmation, branch detection

#### 1.8 revert.ps1 → Git-Revert
- **Functionality**: Revert commits with logging
- **Parameters**:
  - `-CommitHash` (string): Commit to revert (default: HEAD)
  - `-NoEdit` (switch): Skip commit message edit
  - `-Force` (switch): Force revert with --no-commit
- **Features**:
  - Comprehensive logging to file
  - Flexible revert options
- **Dependencies**: git command-line tool
- **Shared Functionality**: File logging, timestamp generation

#### 1.9 status.ps1 → Git-Status
- **Functionality**: Enhanced git status with detailed sections
- **Parameters**: None
- **Features**:
  - Colored output with ANSI escape codes
  - Multiple status sections (unstaged, staged, branch info)
  - Ahead/behind tracking
  - Paged output for long diffs
- **Dependencies**: git command-line tool
- **Shared Functionality**: ANSI color handling, paging

#### 1.10 switch.ps1 → Git-Switch
- **Functionality**: Branch switching with creation option
- **Parameters**:
  - `-branch` (string): Branch to switch to (default: "main")
- **Features**:
  - Branch existence checking
  - Interactive branch creation
  - Clean branch listing
- **Dependencies**: git command-line tool
- **Shared Functionality**: Branch validation, user confirmation

#### 1.11 working.ps1 → Git-Working
- **Functionality**: Project-based working branch management
- **Parameters**:
  - Subcommands: add, remove, clear, list, switch, view, help
  - `-index` (for switch command): Branch number to switch to
- **Features**:
  - Project-specific branch storage
  - File-based persistence
  - Numbered branch switching
  - Multiple project support
- **Dependencies**: git command-line tool, file system access
- **Shared Functionality**: File I/O operations, project detection

### 2. Utility Scripts (utility-scripts/)

#### 2.1 count.ps1 → Count-Items
- **Functionality**: File counting with flexible filtering
- **Parameters**:
  - `-Help` (switch): Show help
  - `-avoidFolder` (string[]): Exclude folders
  - `-avoidFile` (string[]): Exclude file extensions
  - `-onlyFolder` (string[]): Include only specific folders
  - `-onlyFile` (string[]): Include only specific extensions
- **Features**:
  - Recursive directory scanning
  - Case-insensitive filtering
  - Multiple filter combinations
- **Dependencies**: File system access
- **Shared Functionality**: Directory traversal, pattern matching

#### 2.2 greetings.ps1 → Show-Greetings
- **Functionality**: Time-based greeting with system info
- **Parameters**: None
- **Features**:
  - Time-based greeting messages
  - System information display (CPU, RAM)
  - Git branch detection
  - Emoji and colored output
- **Dependencies**: WMI/CIM access, git (optional)
- **Shared Functionality**: System information retrieval, time handling

#### 2.3 help.ps1 → Show-Help
- **Functionality**: Comprehensive help system with script management
- **Parameters**:
  - `-command` (string): Specific command (help, path, update)
- **Features**:
  - Color-coded help display
  - Script updating functionality
  - Path management
- **Dependencies**: git (for updates), profile access
- **Shared Functionality**: Color theming, profile management

#### 2.4 say.ps1 → Say-Text
- **Functionality**: Text-to-speech functionality
- **Parameters**:
  - `-message` (string): Text to speak (default: "Hi")
- **Features**:
  - System.Speech integration
  - Asynchronous speech
  - Console output with speech
- **Dependencies**: .NET System.Speech assembly
- **Shared Functionality**: .NET assembly loading

#### 2.5 search.ps1 → Search-Content
- **Functionality**: Advanced file and folder search
- **Parameters**:
  - `-Name` (string): Search pattern (required)
  - `-Path` (string): Search directory (default: current)
  - `-C` (switch): Case-sensitive search
  - `-F` (switch): Full word matching
  - `-Type` (string): File, Folder, or Both
- **Features**:
  - Regex pattern matching
  - Recursive search
  - Type filtering
  - Case sensitivity options
- **Dependencies**: File system access
- **Shared Functionality**: Regex operations, directory traversal

#### 2.6 show-tree.ps1 → Show-Tree
- **Functionality**: Directory tree visualization
- **Parameters**:
  - `-Path` (string): Starting directory (default: current)
  - `-Exclude` (string[]): Directories to exclude
  - `-Indent` (int): Indentation level
- **Features**:
  - Unicode box-drawing characters
  - Recursive directory display
  - Exclusion filtering
- **Dependencies**: File system access
- **Shared Functionality**: Directory traversal, Unicode output

#### 2.7 size.ps1 → Get-Size
- **Functionality**: Directory and file size calculation
- **Parameters**:
  - `-Path` (string): Target path (default: current)
  - `-Unit` (string): Size unit (bytes, kb, mb, gb, tb)
  - `-List` (switch): List individual items
- **Features**:
  - Multiple size units
  - Individual item listing
  - Recursive size calculation
  - Formatted output
- **Dependencies**: File system access
- **Shared Functionality**: Size calculation, formatting

#### 2.8 reload.ps1 → Reload-Environment
- **Functionality**: Environment and module reloading
- **Parameters**: None
- **Features**:
  - Screen reader control via Windows API
  - PSReadLine module reloading
  - Error handling and feedback
- **Dependencies**: Windows API access, PSReadLine module
- **Shared Functionality**: Windows API integration, module management

#### 2.9 common.ps1 → PSReadLine Configuration
- **Functionality**: PowerShell command line enhancements
- **Parameters**: None (configuration only)
- **Features**:
  - Tab completion menu
  - History search with arrows
  - Prediction and tooltips
- **Dependencies**: PSReadLine module
- **Shared Functionality**: PSReadLine configuration

### 3. Development Scripts (dev-scripts/)

#### 3.1 build.ps1 → Dev-Build
- **Functionality**: Multi-package manager build support
- **Parameters**: None
- **Features**:
  - Package manager detection (pnpm, npm, yarn)
  - package.json validation
  - node_modules checking
  - Colored output
- **Dependencies**: Node.js, package managers, package.json
- **Shared Functionality**: Package manager detection, project validation

#### 3.2 dev.ps1 → Dev-Environment
- **Functionality**: Development server with Turbo mode
- **Parameters**:
  - `-Turbo` (switch): Enable Next.js Turbo mode
- **Features**:
  - Environment variable management
  - Package manager detection
  - Turbo mode support
- **Dependencies**: Node.js, package managers, package.json
- **Shared Functionality**: Environment variable handling, package manager detection

#### 3.3 install-pkg.ps1 → Install-Package
- **Functionality**: Package installation wrapper
- **Parameters**:
  - `-PackageNames` (string[]): Packages to install
- **Features**:
  - Multi-package manager support
  - Dependency vs specific package installation
  - Automatic package manager detection
- **Dependencies**: Node.js, package managers, package.json
- **Shared Functionality**: Package manager detection, argument handling

#### 3.4 lint-fix.ps1 → Lint-Fix
- **Functionality**: Linting and fixing wrapper
- **Parameters**: None
- **Features**:
  - Package manager detection (pnpm, npm)
  - Script validation in package.json
  - Error handling
- **Dependencies**: Node.js, package managers, linting tools
- **Shared Functionality**: Package manager detection, script validation

### 4. Path Scripts (path-scripts/)

#### 4.1 ws.ps1 → Set-Workspace
- **Functionality**: Workspace navigation
- **Parameters**: None
- **Features**:
  - Environment file parsing
  - Path validation
  - Colored feedback
- **Dependencies**: .env file, file system access
- **Shared Functionality**: Environment file parsing, path validation

#### 4.2 kie.ps1 → Set-Kie
- **Functionality**: Project-specific navigation
- **Parameters**:
  - `-project` (string): Project identifier
- **Features**:
  - Multiple predefined project paths
  - Dynamic path resolution
  - Environment file integration
  - Fallback path handling
- **Dependencies**: .env file, file system access
- **Shared Functionality**: Environment file parsing, path validation

#### 4.3 common.ps1 → Scripts-Path
- **Functionality**: Scripts directory navigation
- **Parameters**: None
- **Features**:
  - Environment file parsing
  - Path switching
- **Dependencies**: .env file, file system access
- **Shared Functionality**: Environment file parsing

### 5. Theme Scripts (theme-scripts/)

#### 5.1 oh-my-posh.ps1 → Set-Theme
- **Functionality**: Oh My Posh theme initialization
- **Parameters**: None (hardcoded theme path)
- **Features**:
  - Theme file loading
  - Oh My Posh integration
- **Dependencies**: Oh My Posh, theme files
- **Shared Functionality**: Theme file validation, Oh My Posh integration

## Shared Functionality Analysis

### 1. Environment File Parsing
**Used by**: ws.ps1, kie.ps1, common.ps1 (path-scripts)
**Functionality**: Parse .env files with key=value pairs, handle quoted values
**Proposed Location**: src/private/EnvironmentHelpers.ps1

### 2. Package Manager Detection
**Used by**: build.ps1, dev.ps1, install-pkg.ps1, lint-fix.ps1
**Functionality**: Detect available package managers (pnpm, npm, yarn) in priority order
**Proposed Location**: src/private/PackageManagerHelpers.ps1

### 3. Git Command Execution
**Used by**: All git-scripts
**Functionality**: Execute git commands with error handling and output formatting
**Proposed Location**: src/private/GitHelpers.ps1

### 4. Colored Output and ANSI Handling
**Used by**: Multiple scripts across categories
**Functionality**: Consistent color theming and ANSI escape code handling
**Proposed Location**: src/private/OutputHelpers.ps1

### 5. File System Operations
**Used by**: count.ps1, search.ps1, show-tree.ps1, size.ps1, working.ps1
**Functionality**: Directory traversal, file filtering, path validation
**Proposed Location**: src/private/FileSystemHelpers.ps1

### 6. User Input and Confirmation
**Used by**: commit.ps1, push.ps1, switch.ps1, revert.ps1
**Functionality**: Interactive prompts, confirmation dialogs
**Proposed Location**: src/private/InteractionHelpers.ps1

### 7. Lazy Loading Pattern
**Used by**: Most scripts
**Functionality**: Self-removing function pattern for performance
**Proposed Location**: Built into module loader pattern

### 8. Project Detection and Validation
**Used by**: All dev-scripts, working.ps1
**Functionality**: Detect project type, validate requirements (package.json, node_modules, etc.)
**Proposed Location**: src/private/ProjectHelpers.ps1

## External Dependencies by Category

### Git Scripts
- **git**: Command-line Git tool (required for all functions)
- **File System**: For working.ps1 branch storage
- **Clipboard**: For branch.ps1 clipboard integration

### Utility Scripts
- **File System**: Directory traversal and file operations
- **WMI/CIM**: System information retrieval (greetings.ps1)
- **.NET System.Speech**: Text-to-speech functionality (say.ps1)
- **PSReadLine**: Command line enhancements (common.ps1, reload.ps1)
- **Windows API**: Screen reader control (reload.ps1)

### Development Scripts
- **Node.js**: JavaScript runtime
- **Package Managers**: pnpm, npm, yarn (at least one required)
- **package.json**: Project configuration file
- **node_modules**: Installed dependencies

### Path Scripts
- **.env file**: Environment configuration
- **File System**: Path validation and navigation

### Theme Scripts
- **Oh My Posh**: Terminal theming tool
- **Theme Files**: JSON theme configurations

## Migration Complexity Assessment

### Low Complexity (Direct Migration)
- pull.ps1, say.ps1, greetings.ps1, reload.ps1, oh-my-posh.ps1
- Simple parameter mapping, minimal shared functionality

### Medium Complexity (Moderate Refactoring)
- branch.ps1, commit.ps1, fetch.ps1, log.ps1, count.ps1, search.ps1, show-tree.ps1, size.ps1
- Some shared functionality extraction needed, parameter validation enhancement

### High Complexity (Significant Refactoring)
- working.ps1, status.ps1, switch.ps1, revert.ps1, help.ps1
- Complex state management, file I/O, extensive shared functionality

### Development Scripts (Medium-High Complexity)
- build.ps1, dev.ps1, install-pkg.ps1, lint-fix.ps1
- Package manager abstraction layer needed, project validation framework

### Path Scripts (Medium Complexity)
- ws.ps1, kie.ps1, common.ps1
- Environment file parsing abstraction needed

## Recommended Migration Order

1. **Phase 1**: Shared functionality and private helpers
2. **Phase 2**: Low complexity scripts (direct migrations)
3. **Phase 3**: Medium complexity scripts with shared functionality integration
4. **Phase 4**: High complexity scripts with full feature parity
5. **Phase 5**: Integration testing and documentation

This analysis provides the foundation for the systematic migration of all PowerShell scripts to the module structure while maintaining functionality and improving maintainability.