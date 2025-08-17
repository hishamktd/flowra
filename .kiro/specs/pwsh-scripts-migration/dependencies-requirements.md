# Dependencies and External Tool Requirements

## Overview

This document catalogs all external dependencies and tool requirements for each script category in the PowerShell scripts migration. Understanding these dependencies is crucial for proper function implementation, error handling, and user guidance.

## Dependency Categories

### 1. Git Scripts Dependencies

#### Core Requirements
- **Git Command-Line Tool**
  - **Required by**: All git-scripts functions
  - **Minimum Version**: Git 2.0+ (recommended: Git 2.20+)
  - **Installation Check**: `git --version`
  - **Error Handling**: Graceful degradation with clear error messages
  - **Cross-Platform**: Available on Windows, macOS, Linux

#### Git Repository Context
- **Git Repository**
  - **Required by**: All git functions except installation checks
  - **Validation**: `git rev-parse --git-dir`
  - **Error Handling**: Clear messaging when not in git repository
  - **Fallback**: Some functions can provide installation guidance

#### File System Access
- **Working Directory Access**
  - **Required by**: `working.ps1` → `Git-Working`
  - **Path**: `C:\Users\User\PowerShell\custom-scripts\git-scripts\working\` (configurable)
  - **Permissions**: Read/write access to user directory
  - **Error Handling**: Create directory if not exists, handle permission errors

#### System Clipboard
- **Clipboard Integration**
  - **Required by**: `branch.ps1` → `Git-Branch`
  - **Method**: `Set-Clipboard` cmdlet
  - **Fallback**: Function works without clipboard, just no copy feature
  - **Cross-Platform**: PowerShell Core clipboard support

#### Detailed Git Dependencies by Function

| Function | Git Commands Used | Special Requirements |
|----------|-------------------|---------------------|
| `Git-Branch` | `git branch --list`, `git branch --list -r` | Clipboard access |
| `Git-Commit` | `git add .`, `git commit`, `git status --porcelain` | Working directory write access |
| `Git-Add` | `git add .` | Working directory write access |
| `Git-Stash` | `git stash -u` | Working directory access |
| `Git-Apply` | `git stash apply` | Working directory access |
| `Git-Differ` | `git diff` | None |
| `Git-Fetch` | `git fetch`, `git fetch --all` | Network access |
| `Git-Log` | `git log` with various format options | None |
| `Git-Pull` | `git fetch origin`, `git pull origin --rebase` | Network access |
| `Git-Push` | `git push origin`, `git symbolic-ref --short HEAD` | Network access, push permissions |
| `Git-Revert` | `git revert` | Working directory write access, log file access |
| `Git-Status` | `git status`, `git diff`, `git branch -v`, `git rev-list` | None |
| `Git-Switch` | `git switch`, `git switch -c`, `git branch --format` | Working directory access |
| `Git-Working` | `git rev-parse --show-toplevel`, `git rev-parse --abbrev-ref HEAD`, `git checkout` | File system access for branch storage |

### 2. Utility Scripts Dependencies

#### PowerShell Modules
- **PSReadLine Module**
  - **Required by**: `common.ps1`, `reload.ps1` → `Reload-Environment`
  - **Installation**: Usually included with PowerShell 5.1+
  - **Import**: `Import-Module PSReadLine`
  - **Error Handling**: Graceful fallback if module unavailable

#### .NET Framework/Core Assemblies
- **System.Speech Assembly**
  - **Required by**: `say.ps1` → `Say-Text`
  - **Platform**: Windows only (System.Speech not available on Linux/macOS)
  - **Loading**: `Add-Type -AssemblyName System.Speech`
  - **Error Handling**: Platform detection, alternative TTS methods
  - **Fallback**: Text output only on unsupported platforms

#### Windows Management Instrumentation (WMI/CIM)
- **CIM Instances**
  - **Required by**: `greetings.ps1` → `Show-Greetings`
  - **Commands**: `Get-CimInstance Win32_Processor`, `Get-CimInstance Win32_ComputerSystem`
  - **Platform**: Windows (CIM available on other platforms with different providers)
  - **Error Handling**: Graceful degradation if WMI unavailable
  - **Cross-Platform**: Use alternative methods on Linux/macOS

#### Windows API Access
- **User32.dll (Screen Reader Control)**
  - **Required by**: `reload.ps1` → `Reload-Environment`
  - **Method**: P/Invoke through Add-Type
  - **Platform**: Windows only
  - **Permissions**: May require elevated privileges
  - **Error Handling**: Catch Win32 exceptions, continue without screen reader control

#### File System Access
- **Directory Traversal**
  - **Required by**: `count.ps1`, `search.ps1`, `show-tree.ps1`, `size.ps1`
  - **Permissions**: Read access to target directories
  - **Error Handling**: Skip inaccessible directories, report permission errors
  - **Performance**: Handle large directory structures efficiently

#### Detailed Utility Dependencies by Function

| Function | Primary Dependencies | Platform Limitations | Fallback Options |
|----------|---------------------|---------------------|------------------|
| `Count-Items` | File system read access | None | Error reporting for inaccessible paths |
| `Show-Greetings` | WMI/CIM, Git (optional) | WMI limited to Windows | Basic greeting without system info |
| `Show-Help` | Profile access, Git (for updates) | None | Static help without update feature |
| `Say-Text` | System.Speech assembly | Windows only | Text output only on other platforms |
| `Search-Content` | File system read access | None | Error reporting for inaccessible paths |
| `Show-Tree` | File system read access | None | Error reporting for inaccessible paths |
| `Get-Size` | File system read access | None | Error reporting for inaccessible paths |
| `Reload-Environment` | PSReadLine, Windows API | Windows API Windows-only | Continue without screen reader control |

### 3. Development Scripts Dependencies

#### Node.js Ecosystem
- **Node.js Runtime**
  - **Required by**: All dev-scripts functions
  - **Minimum Version**: Node.js 14+ (recommended: Node.js 18+)
  - **Installation Check**: `node --version`
  - **Error Handling**: Clear error messages with installation guidance

#### Package Managers
- **pnpm (Preferred)**
  - **Installation Check**: `pnpm --version`
  - **Installation**: `npm install -g pnpm` or system package manager
  - **Priority**: First choice for all operations

- **npm (Fallback)**
  - **Installation Check**: `npm --version`
  - **Availability**: Included with Node.js
  - **Priority**: Second choice

- **Yarn (Alternative)**
  - **Installation Check**: `yarn --version`
  - **Installation**: `npm install -g yarn` or system package manager
  - **Priority**: Third choice

#### Project Structure Requirements
- **package.json**
  - **Required by**: All dev-scripts functions
  - **Validation**: Must exist and be valid JSON
  - **Script Validation**: Specific scripts must exist (build, dev, lint:fix)
  - **Error Handling**: Clear messages about missing scripts

- **node_modules Directory**
  - **Required by**: `build.ps1`, `dev.ps1`, `lint-fix.ps1`
  - **Validation**: Directory must exist
  - **Error Handling**: Guidance to run `npm install` or equivalent

#### Environment Variables
- **Next.js Turbo Mode**
  - **Used by**: `dev.ps1` → `Dev-Environment`
  - **Variable**: `NEXT_EXPERIMENTAL_TURBOPACK`
  - **Scope**: Process-level, temporary
  - **Cleanup**: Automatic removal after execution

#### Detailed Development Dependencies by Function

| Function | Node.js Required | Package Manager | Project Files | Special Requirements |
|----------|------------------|-----------------|---------------|---------------------|
| `Dev-Build` | Yes | Any (pnpm/npm/yarn) | package.json, node_modules | build script in package.json |
| `Dev-Environment` | Yes | Any (pnpm/npm/yarn) | package.json, node_modules | dev script in package.json |
| `Install-Package` | Yes | Any (pnpm/npm/yarn) | package.json | None |
| `Lint-Fix` | Yes | pnpm or npm only | package.json, node_modules | lint:fix script in package.json |

### 4. Path Scripts Dependencies

#### Environment Configuration
- **.env File**
  - **Required by**: All path-scripts functions
  - **Location**: `pwsh-scripts/.env` (relative to script location)
  - **Format**: KEY="value" pairs
  - **Error Handling**: Graceful degradation with default paths
  - **Security**: Ensure .env is not committed to version control

#### File System Access
- **Directory Navigation**
  - **Required by**: All path functions
  - **Permissions**: Read access to validate paths, write access to navigate
  - **Error Handling**: Validate paths before navigation
  - **Cross-Platform**: Handle different path separators

#### Environment Variables (Required in .env)

| Variable | Purpose | Example Value | Required By |
|----------|---------|---------------|-------------|
| `WORKSPACE_PATH` | Main workspace directory | `"C:\workspace"` | `Set-Workspace` |
| `SCRIPTS_PATH` | Scripts directory | `"C:\Users\User\PowerShell\custom-scripts"` | `Set-ScriptsPath` |
| `KIE_SIT_PATH` | SIT project path | `"D:\sit-pos-web"` | `Set-Kie` |
| `KIE_BEE_PATH` | Bee project path | `"D:\beework-hrms-ui"` | `Set-Kie` |
| `KIE_HRMS_PATH` | HRMS project path | `"D:\kie-hrms-ui"` | `Set-Kie` |
| `KIE_MEDIDESK_PATH` | MediDesk project path | `"D:\medidesk-web"` | `Set-Kie` |
| `KIE_UPCODE_CLOUD_PATH` | Upcode Cloud path | `"D:\upcode-cloud"` | `Set-Kie` |
| `KIE_UPCODE_STUDENT_PATH` | Upcode Student path | `"D:\upcode-student-web"` | `Set-Kie` |

### 5. Theme Scripts Dependencies

#### Oh My Posh
- **Oh My Posh Installation**
  - **Required by**: `oh-my-posh.ps1` → `Set-Theme`
  - **Installation Check**: `oh-my-posh --version`
  - **Installation Methods**: 
    - Windows: `winget install JanDeDobbeleer.OhMyPosh`
    - macOS: `brew install jandedobbeleer/oh-my-posh/oh-my-posh`
    - Linux: Various package managers or manual installation
  - **Error Handling**: Clear installation guidance if not found

#### Theme Files
- **Theme Configuration Files**
  - **Format**: JSON theme files
  - **Location**: Configurable (currently hardcoded)
  - **Validation**: Must be valid JSON with proper Oh My Posh schema
  - **Error Handling**: Validate theme file before applying

#### PowerShell Profile Integration
- **Profile Modification**
  - **Requirement**: Ability to modify PowerShell profile
  - **Permissions**: Write access to profile location
  - **Backup**: Consider backing up existing profile

## Cross-Platform Compatibility Matrix

| Function Category | Windows | macOS | Linux | Notes |
|------------------|---------|-------|-------|-------|
| Git Scripts | ✅ Full | ✅ Full | ✅ Full | Git available on all platforms |
| Utility Scripts | ⚠️ Partial | ⚠️ Partial | ⚠️ Partial | System.Speech Windows-only, WMI limited |
| Development Scripts | ✅ Full | ✅ Full | ✅ Full | Node.js ecosystem cross-platform |
| Path Scripts | ✅ Full | ✅ Full | ✅ Full | Path handling needs platform awareness |
| Theme Scripts | ✅ Full | ✅ Full | ✅ Full | Oh My Posh cross-platform |

## Dependency Installation Guidance

### Automated Dependency Checking
```powershell
function Test-ModuleDependencies {
    param([string[]]$Categories = @("All"))
    
    $results = @{
        Git = Test-GitDependencies
        Node = Test-NodeDependencies  
        PowerShell = Test-PowerShellDependencies
        System = Test-SystemDependencies
    }
    
    return $results
}
```

### Installation Helpers
```powershell
function Install-GitIfMissing {
    # Provide platform-specific Git installation guidance
}

function Install-NodeIfMissing {
    # Provide Node.js installation guidance
}

function Install-OhMyPoshIfMissing {
    # Provide Oh My Posh installation guidance
}
```

## Error Handling Strategy

### Dependency Missing Patterns
1. **Graceful Degradation**: Function works with reduced features
2. **Clear Error Messages**: Specific guidance on what's missing and how to install
3. **Installation Guidance**: Direct users to appropriate installation methods
4. **Fallback Options**: Alternative implementations where possible

### Example Error Messages
```powershell
# Git missing
"Git is not installed or not found in PATH. Please install Git from https://git-scm.com/"

# Node.js missing  
"Node.js is required for development functions. Install from https://nodejs.org/"

# Package manager missing
"No package manager found. Please install npm (included with Node.js), pnpm, or yarn."

# Oh My Posh missing
"Oh My Posh is required for theme management. Install with: winget install JanDeDobbeleer.OhMyPosh"
```

## Performance Considerations

### Dependency Caching
- Cache dependency check results during session
- Avoid repeated command existence checks
- Cache system information for performance

### Lazy Loading
- Check dependencies only when functions are first used
- Avoid startup performance impact
- Progressive enhancement based on available tools

## Security Considerations

### Environment File Security
- Ensure .env files are not committed to version control
- Validate environment file contents
- Handle sensitive path information appropriately

### External Command Execution
- Validate all external command inputs
- Use proper escaping for command arguments
- Avoid command injection vulnerabilities

### File System Access
- Validate all file paths before access
- Handle permission errors gracefully
- Avoid directory traversal vulnerabilities

This comprehensive dependency analysis ensures that all migrated functions will have proper dependency management, clear error handling, and appropriate fallback mechanisms for missing dependencies.