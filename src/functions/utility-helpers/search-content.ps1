function Search-Content {
    <#
    .SYNOPSIS
        Search for files and folders by name with enhanced filtering capabilities.
    
    .DESCRIPTION
        Enhanced search function that supports multiple search patterns, file type filtering,
        recursive search, regex patterns, and case-sensitive/insensitive matching.
    
    .PARAMETER Pattern
        The search pattern(s) to match against file/folder names. Supports multiple patterns.
    
    .PARAMETER Path
        The path to search in. Defaults to current directory.
    
    .PARAMETER Type
        Specifies what to search for: File, Directory, or Both (default).
    
    .PARAMETER Recurse
        Enable recursive search through subdirectories.
    
    .PARAMETER CaseSensitive
        Enable case-sensitive pattern matching.
    
    .PARAMETER UseRegex
        Treat the pattern as a regular expression.
    
    .PARAMETER FullWord
        Match only full words (adds word boundaries to pattern).
    
    .PARAMETER Include
        File extensions to include (e.g., "*.ps1", "*.txt").
    
    .PARAMETER Exclude
        File extensions or patterns to exclude.
    
    .PARAMETER MaxDepth
        Maximum depth for recursive search.
    
    .EXAMPLE
        Search-Content -Pattern "test" -Path "C:\Projects"
        Search for files and folders containing "test" in C:\Projects
    
    .EXAMPLE
        Search-Content -Pattern "\.ps1$" -UseRegex -Type File -Recurse
        Search for PowerShell files using regex pattern
    
    .EXAMPLE
        Search-Content -Pattern @("config", "settings") -Include "*.json" -Recurse
        Search for JSON files containing "config" or "settings" in their names
    #>
    
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [string[]]$Pattern,
        
        [Parameter(Position = 1)]
        [string]$Path = ".",
        
        [ValidateSet("File", "Directory", "Both")]
        [string]$Type = "Both",
        
        [switch]$Recurse,
        
        [switch]$CaseSensitive,
        
        [switch]$UseRegex,
        
        [switch]$FullWord,
        
        [string[]]$Include = @(),
        
        [string[]]$Exclude = @(),
        
        [int]$MaxDepth = [int]::MaxValue
    )
    
    begin {
        # Validate path
        if (-not (Test-Path -Path $Path)) {
            Write-Error "Path not found: $Path"
            return
        }
        
        # Resolve path to full path
        $ResolvedPath = Resolve-Path -Path $Path
        
        # Set up regex options
        $regexOptions = if ($CaseSensitive) { 
            [System.Text.RegularExpressions.RegexOptions]::None 
        } else { 
            [System.Text.RegularExpressions.RegexOptions]::IgnoreCase 
        }
        
        # Process patterns
        $processedPatterns = @()
        foreach ($p in $Pattern) {
            if ($UseRegex) {
                $processedPatterns += $p
            } else {
                $escapedPattern = [Regex]::Escape($p)
                if ($FullWord) {
                    $processedPatterns += "\b$escapedPattern\b"
                } else {
                    $processedPatterns += $escapedPattern
                }
            }
        }
        
        # Combine patterns with OR logic
        $combinedPattern = "(" + ($processedPatterns -join "|") + ")"
        $regex = [System.Text.RegularExpressions.Regex]::new($combinedPattern, $regexOptions)
    }
    
    process {
        try {
            # Set up Get-ChildItem parameters
            $getChildItemParams = @{
                Path = $ResolvedPath
                Force = $true
                ErrorAction = 'SilentlyContinue'
            }
            
            if ($Recurse) {
                $getChildItemParams.Recurse = $true
                if ($MaxDepth -ne [int]::MaxValue) {
                    $getChildItemParams.Depth = $MaxDepth
                }
            }
            
            # Filter by type
            switch ($Type) {
                "File" { $getChildItemParams.File = $true }
                "Directory" { $getChildItemParams.Directory = $true }
                "Both" { } # No filter needed
            }
            
            # Get items
            $items = Get-ChildItem @getChildItemParams
            
            # Apply include/exclude filters
            if ($Include.Count -gt 0) {
                $items = $items | Where-Object {
                    $item = $_
                    $Include | ForEach-Object {
                        if ($item.Name -like $_) { return $true }
                    }
                    return $false
                }
            }
            
            if ($Exclude.Count -gt 0) {
                $items = $items | Where-Object {
                    $item = $_
                    $shouldExclude = $false
                    $Exclude | ForEach-Object {
                        if ($item.Name -like $_) { $shouldExclude = $true }
                    }
                    return -not $shouldExclude
                }
            }
            
            # Apply pattern matching
            $matchedItems = $items | Where-Object {
                $regex.IsMatch($_.Name)
            }
            
            # Output results
            $matchedItems | ForEach-Object {
                [PSCustomObject]@{
                    Name = $_.Name
                    FullName = $_.FullName
                    Type = if ($_.PSIsContainer) { "Directory" } else { "File" }
                    Size = if (-not $_.PSIsContainer) { $_.Length } else { $null }
                    LastWriteTime = $_.LastWriteTime
                    RelativePath = $_.FullName.Replace($ResolvedPath.Path, "").TrimStart('\', '/')
                }
            }
        }
        catch {
            Write-Error "Error during search: $($_.Exception.Message)"
        }
    }
}