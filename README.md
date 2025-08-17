# 🛠️ PowerShell Toolkit

A comprehensive PowerShell module providing Git helpers, system utilities, and intelligent predictors for enhanced command-line productivity.

## 📋 Overview

PowerShell Toolkit is designed to streamline your PowerShell experience with:
- **Git Helper Functions** - Simplified Git operations
- **System Utilities** - System monitoring and management tools  
- **Intelligent Predictors** - Smart tab completion for commands
- **Cross-Platform Support** - Works on Windows, Linux, and macOS with PowerShell 7+

## 🚀 Installation

### From PowerShell Gallery
```powershell
Install-Module PowerShell-Toolkit -Scope CurrentUser
```

### Manual Installation
1. Clone this repository
2. Import the module:
```powershell
Import-Module .\PowerShell-Toolkit.psd1
```

## 📖 Quick Start

### Git Helpers
```powershell
# Get current branch
Get-Branch

# Switch to a branch
Switch-Branch -BranchName "feature/new-feature"

# Delete a branch
Delete-Branch -BranchName "old-feature" -Force
```

### System Utilities
```powershell
# Check disk usage
Get-DiskUsage

# Check if a process is running
Check-Process -ProcessName "notepad"
```

## 📚 Documentation

- [Git Helpers Usage](docs/usage-git-helpers.md)
- [System Helpers Usage](docs/usage-system-helpers.md)
- [Contributors Guide](docs/contributors.md)
- [Changelog](docs/changelog.md)

## 🧪 Testing

Run tests using the included test script:
```powershell
.\src\scripts\run-tests.ps1
```

## 🤝 Contributing

See [Contributors Guide](docs/contributors.md) for details on how to contribute to this project.

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🔗 References

- [PowerShell Scripts Repository](https://github.com/hishamktd/pwsh-scripts.git)
- [PowerShell Gallery](https://www.powershellgallery.com/)