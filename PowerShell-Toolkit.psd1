#
# Module manifest for module 'PowerShell-Toolkit'
#

@{
    # Script module or binary module file associated with this manifest.
    RootModule = 'PowerShell-Toolkit.psm1'

    # Version number of this module.
    ModuleVersion = '1.0.0'

    # Supported PSEditions
    CompatiblePSEditions = @('Desktop', 'Core')

    # ID used to uniquely identify this module
    GUID = 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'

    # Author of this module
    Author = 'PowerShell Toolkit Team'

    # Company or vendor of this module
    CompanyName = 'Unknown'

    # Copyright statement for this module
    Copyright = '(c) PowerShell Toolkit Team. All rights reserved.'

    # Description of the functionality provided by this module
    Description = 'A comprehensive PowerShell toolkit providing Git helpers, system utilities, development tools, path management, theme configuration, and intelligent predictors for enhanced command-line productivity.'

    # Minimum version of the PowerShell engine required by this module
    PowerShellVersion = '5.1'

    # Name of the PowerShell host required by this module
    # PowerShellHostName = ''

    # Minimum version of the PowerShell host required by this module
    # PowerShellHostVersion = ''

    # Minimum version of Microsoft .NET Framework required by this module. This prerequisite is valid for the PowerShell Desktop edition only.
    # DotNetFrameworkVersion = ''

    # Minimum version of the common language runtime (CLR) required by this module. This prerequisite is valid for the PowerShell Desktop edition only.
    # ClrVersion = ''

    # Processor architecture (None, X86, Amd64) required by this module
    # ProcessorArchitecture = ''

    # Modules that must be imported into the global environment prior to importing this module
    # RequiredModules = @()

    # Assemblies that must be loaded prior to importing this module
    # RequiredAssemblies = @()

    # Script files (.ps1) that are run in the caller's environment prior to importing this module.
    # ScriptsToProcess = @()

    # Type files (.ps1xml) to be loaded when importing this module
    # TypesToProcess = @()

    # Format files (.ps1xml) to be loaded when importing this module
    # FormatsToProcess = @()

    # Modules to import as nested modules of the module specified in RootModule/ModuleToProcess
    # NestedModules = @()

    # Functions to export from this module, for best performance, do not use wildcards and do not delete the entry, use an empty array if there are no functions to export.
    FunctionsToExport = @(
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

    # Cmdlets to export from this module, for best performance, do not use wildcards and do not delete the entry, use an empty array if there are no cmdlets to export.
    CmdletsToExport = @()

    # Variables to export from this module
    VariablesToExport = '*'

    # Aliases to export from this module, for best performance, do not use wildcards and do not delete the entry, use an empty array if there are no aliases to export.
    AliasesToExport = @()

    # DSC resources to export from this module
    # DscResourcesToExport = @()

    # List of all modules packaged with this module
    # ModuleList = @()

    # List of all files packaged with this module
    # FileList = @()

    # Private data to pass to the module specified in RootModule/ModuleToProcess. This may also contain a PSData hashtable with additional module metadata used by PowerShell.
    PrivateData = @{

        PSData = @{

            # Tags applied to this module. These help with module discovery in online galleries.
            Tags = @('Git', 'System', 'Utilities', 'Development', 'Path', 'Theme', 'Productivity', 'PowerShell', 'Cross-Platform')

            # A URL to the license for this module.
            LicenseUri = 'https://github.com/your-username/powershell-toolkit/blob/main/LICENSE'

            # A URL to the main website for this project.
            ProjectUri = 'https://github.com/your-username/powershell-toolkit'

            # A URL to an icon representing this module.
            # IconUri = ''

            # ReleaseNotes of this module
            ReleaseNotes = 'Initial release of PowerShell Toolkit with Git helpers, system utilities, and intelligent predictors.'

            # Prerelease string of this module
            # Prerelease = ''

            # Flag to indicate whether the module requires explicit user acceptance for install/update/save
            # RequireLicenseAcceptance = $false

            # External dependent modules of this module
            # ExternalModuleDependencies = @()

        } # End of PSData hashtable

    } # End of PrivateData hashtable

    # HelpInfo URI of this module
    # HelpInfoURI = ''

    # Default prefix for commands exported from this module. Override the default prefix using Import-Module -Prefix.
    # DefaultCommandPrefix = ''
}