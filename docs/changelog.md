# Changelog

All notable changes to PowerShell Toolkit will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- Initial project structure and documentation

### Changed
- N/A

### Deprecated
- N/A

### Removed
- N/A

### Fixed
- N/A

### Security
- N/A

---

## [1.0.0] - 2024-01-15

### Added
- **Git Helper Functions**
  - `Get-Branch` - Get current branch or list all branches
  - `Switch-Branch` - Switch to specified Git branch with optional creation
  - `Delete-Branch` - Delete Git branches locally and remotely with force option
  
- **System Utility Functions**
  - `Get-DiskUsage` - Get disk usage information with multiple output formats
  - `Check-Process` - Check if processes are running with detailed information option
  
- **Intelligent Predictors**
  - `GitPredictor` - Tab completion for Git commands and branch names
  - `BranchPredictor` - Smart suggestions for Switch-Branch and Delete-Branch functions
  
- **Module Infrastructure**
  - Module manifest (PowerShell-Toolkit.psd1) with proper metadata
  - Module loader (PowerShell-Toolkit.psm1) with automatic function importing
  - Private helper functions for consistent formatting and messaging
  
- **Testing Framework**
  - Comprehensive Pester tests for all functions
  - Test runner script with coverage support
  - Mocking for external dependencies (Git, WMI)
  
- **Documentation**
  - Complete README with installation and usage instructions
  - Detailed usage guides for Git helpers and system utilities
  - Contributors guide with development workflow
  - This changelog file
  
- **Development Tools**
  - Environment setup script for development dependencies
  - Test execution script with multiple output formats
  - Proper folder structure following PowerShell best practices

### Technical Details
- **Cross-Platform Support**: Compatible with PowerShell 7+ on Windows, Linux, and macOS
- **Error Handling**: Comprehensive error handling in all functions
- **Performance**: Optimized for performance with efficient cmdlet usage
- **Standards Compliance**: Follows PowerShell naming conventions and best practices
- **Modularity**: Clean separation of concerns with organized folder structure

### Dependencies
- PowerShell 5.1+ (PowerShell 7+ recommended for full feature support)
- Git (for Git helper functions)
- Pester (for testing, automatically installed by setup script)
- PSScriptAnalyzer (for code quality, automatically installed by setup script)

---

## Version History Summary

- **v1.0.0** - Initial release with core Git helpers, system utilities, and intelligent predictors

---

## Contributing

See [Contributors Guide](contributors.md) for information on how to contribute to this project.

## License

This project is licensed under the MIT License - see the [LICENSE](../LICENSE) file for details.