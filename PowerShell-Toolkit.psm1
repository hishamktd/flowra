# PowerShell Toolkit Module Loader
# This file automatically imports all functions and sets up predictors

# Get the module root path
$ModuleRoot = $PSScriptRoot

# Import private functions first
$privateFunctions = Get-ChildItem -Path "$ModuleRoot\src\private\*.ps1" -Recurse -ErrorAction SilentlyContinue
foreach ($function in $privateFunctions) {
    try {
        . $function.FullName
    }
    catch {
        Write-Warning "Failed to import private function $($function.Name): $_"
    }
}

# Import all public functions from subdirectories
$publicFunctions = Get-ChildItem -Path "$ModuleRoot\src\functions\*\*.ps1" -Recurse -ErrorAction SilentlyContinue
foreach ($function in $publicFunctions) {
    try {
        . $function.FullName
    }
    catch {
        Write-Warning "Failed to import function $($function.Name): $_"
    }
}

# Load predictors if PowerShell version supports them
if ($PSVersionTable.PSVersion.Major -ge 7) {
    $predictors = Get-ChildItem -Path "$ModuleRoot\src\predictors\*.ps1" -ErrorAction SilentlyContinue
    foreach ($predictor in $predictors) {
        try {
            . $predictor.FullName
        }
        catch {
            Write-Warning "Failed to load predictor $($predictor.Name): $_"
        }
    }
}

# Export module members
Export-ModuleMember -Function @(
    # Existing Git helpers
    'Get-Branch',
    'Switch-Branch', 
    'Delete-Branch',
    
    # New Git helpers (migrated from git-scripts)
    'Git-Branch',
    'Git-Commit',
    'Git-Status',
    'Git-Switch',
    'Git-Pull',
    'Git-Push',
    'Git-Fetch',
    'Git-Log',
    'Git-Revert',
    'Git-Working',
    
    # Existing System helpers
    'Get-DiskUsage',
    'Check-Process',
    
    # Utility helpers (migrated from utility-scripts)
    'Search-Content',
    'Count-Items',
    'Get-Size',
    'Show-Tree',
    'Show-Greetings',
    'Say-Text',
    'Show-Help',
    
    # Development helpers (migrated from dev-scripts)
    'Dev-Build',
    'Dev-Environment',
    'Install-Package',
    'Lint-Fix',
    
    # Path helpers (migrated from path-scripts)
    'Set-Workspace',
    'Set-Kie',
    'Get-WorkspaceList',
    'Add-WorkspacePath',
    
    # Theme helpers (migrated from theme-scripts)
    'Set-Theme',
    'Get-Theme',
    'Get-AvailableThemes',
    'Import-ThemeConfiguration'
)