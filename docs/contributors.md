# Contributors Guide

Thank you for your interest in contributing to PowerShell Toolkit! This guide will help you get started with contributing to the project.

## 🚀 Getting Started

### Prerequisites
- PowerShell 7.0 or later
- Git
- Pester module for testing
- PSScriptAnalyzer for code quality

### Setting Up Development Environment

1. **Clone the repository**
   ```bash
   git clone https://github.com/your-username/powershell-toolkit.git
   cd powershell-toolkit
   ```

2. **Run the setup script**
   ```powershell
   .\src\scripts\setup-env.ps1
   ```

3. **Import the module for testing**
   ```powershell
   Import-Module .\PowerShell-Toolkit.psd1 -Force
   ```

## 📋 Project Structure

Understanding the project structure is crucial for contributing:

```
project-root/
├─ src/
│  ├─ functions/           # Exported functions grouped by domain
│  ├─ scripts/            # Utility scripts (not exported)
│  ├─ predictors/         # Custom predictors for tab completion
│  └─ private/            # Private helper functions
├─ tests/                 # Pester tests mirroring function structure
├─ docs/                  # Documentation files
├─ PowerShell-Toolkit.psd1 # Module manifest
└─ PowerShell-Toolkit.psm1 # Module loader
```

## 🎯 Contributing Guidelines

### Code Standards

#### Naming Conventions
- **Files**: Use kebab-case (e.g., `get-branch.ps1`)
- **Functions**: Use PascalCase with approved PowerShell verbs (e.g., `Get-Branch`)
- **Variables**: Use camelCase (e.g., `$branchName`)
- **Parameters**: Use PascalCase (e.g., `-BranchName`)

#### Function Structure
Every function should follow this template:

```powershell
function Verb-Noun {
    <#
    .SYNOPSIS
        Brief description of what the function does.
    
    .DESCRIPTION
        Detailed description of the function's purpose and behavior.
    
    .PARAMETER ParameterName
        Description of the parameter.
    
    .EXAMPLE
        Verb-Noun -ParameterName "value"
        Description of what this example does.
    
    .EXAMPLE
        Verb-Noun -ParameterName "value" -Switch
        Description of this example with additional parameters.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]$ParameterName,
        
        [switch]$Switch
    )
    
    try {
        # Function implementation
    }
    catch {
        Write-Error "Error message: $_"
    }
}
```

### Testing Requirements

#### Test Structure
- Every function must have corresponding Pester tests
- Test files should mirror the function structure: `src/functions/category/function.ps1` → `tests/category/function.Tests.ps1`
- Use descriptive test names and organize with `Describe`, `Context`, and `It` blocks

#### Test Template
```powershell
BeforeAll {
    Import-Module "$PSScriptRoot\..\..\PowerShell-Toolkit.psd1" -Force
}

Describe "Function-Name" {
    Context "When condition is met" {
        BeforeAll {
            # Setup mocks and test data
        }

        It "Should perform expected behavior" {
            # Test implementation
            $result = Function-Name -Parameter "value"
            $result | Should -Be "expected"
        }
    }

    Context "When error condition occurs" {
        BeforeAll {
            # Setup error conditions
        }

        It "Should handle errors gracefully" {
            { Function-Name -Parameter "invalid" } | Should -Not -Throw
        }
    }
}
```

#### Running Tests
```powershell
# Run all tests
.\src\scripts\run-tests.ps1

# Run tests with coverage
.\src\scripts\run-tests.ps1 -Coverage

# Run specific test file
Invoke-Pester tests/git-helpers/get-branch.Tests.ps1
```

### Documentation Requirements

#### Function Documentation
- Every function must have complete help documentation using comment-based help
- Include `.SYNOPSIS`, `.DESCRIPTION`, `.PARAMETER`, and `.EXAMPLE` sections
- Provide multiple examples showing different use cases

#### Usage Documentation
- Add examples to the appropriate usage guide in `docs/`
- Update the main README.md if adding new categories or major features
- Keep documentation up-to-date with code changes

## 🔄 Development Workflow

### 1. Create a Feature Branch
```bash
git checkout -b feature/your-feature-name
```

### 2. Implement Your Changes
- Add your function to the appropriate category in `src/functions/`
- Write comprehensive tests in the corresponding `tests/` directory
- Update documentation as needed

### 3. Test Your Changes
```powershell
# Run tests
.\src\scripts\run-tests.ps1

# Test your function manually
Import-Module .\PowerShell-Toolkit.psd1 -Force
Your-Function -Parameter "test"
```

### 4. Code Quality Checks
```powershell
# Run PSScriptAnalyzer
Invoke-ScriptAnalyzer -Path src/ -Recurse
```

### 5. Update Module Manifest
If adding new functions, update the `FunctionsToExport` array in `PowerShell-Toolkit.psd1`:

```powershell
FunctionsToExport = @(
    'Get-Branch',
    'Switch-Branch',
    'Delete-Branch',
    'Get-DiskUsage',
    'Check-Process',
    'Your-New-Function'  # Add your function here
)
```

### 6. Commit and Push
```bash
git add .
git commit -m "feat: add Your-Function with comprehensive tests"
git push origin feature/your-feature-name
```

### 7. Create Pull Request
- Create a pull request with a clear description of your changes
- Include examples of how to use your new functionality
- Reference any related issues

## 📝 Types of Contributions

### New Functions
- Git helpers for common Git operations
- System utilities for monitoring and management
- Cross-platform compatible functions
- Functions that enhance productivity

### Predictors
- Tab completion for existing functions
- Smart suggestions based on context
- Integration with external tools

### Bug Fixes
- Fix existing functionality
- Improve error handling
- Performance optimizations

### Documentation
- Improve existing documentation
- Add usage examples
- Fix typos and formatting

### Tests
- Add missing test coverage
- Improve existing tests
- Add integration tests

## 🐛 Reporting Issues

When reporting issues, please include:
- PowerShell version (`$PSVersionTable`)
- Operating system
- Steps to reproduce
- Expected vs actual behavior
- Error messages (if any)

## 💡 Feature Requests

For feature requests, please provide:
- Clear description of the desired functionality
- Use cases and examples
- How it fits with the existing module structure

## 🏆 Recognition

Contributors will be recognized in:
- This contributors file
- Release notes
- Module metadata (for significant contributions)

## 📞 Getting Help

- Create an issue for questions about contributing
- Check existing issues and pull requests
- Review the documentation thoroughly

## 🎉 Thank You!

Every contribution, no matter how small, helps make PowerShell Toolkit better for everyone. We appreciate your time and effort in improving this project!