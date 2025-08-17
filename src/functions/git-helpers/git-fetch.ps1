function Git-Fetch {
    <#
    .SYNOPSIS
    Git fetch operations
    
    .DESCRIPTION
    Provides git fetch functionality with enhanced options.
    Migrated from git-scripts/fetch.ps1 with enhanced features.
    
    .PARAMETER Remote
    The remote to fetch from
    
    .PARAMETER All
    Fetch from all remotes
    
    .PARAMETER Prune
    Remove remote-tracking references that no longer exist on the remote
    
    .PARAMETER Tags
    Fetch tags along with commits
    
    .PARAMETER Verbose
    Show verbose output
    
    .EXAMPLE
    Git-Fetch
    Fetches from default remote
    
    .EXAMPLE
    Git-Fetch -All -Prune
    Fetches from all remotes and prunes deleted branches
    
    .EXAMPLE
    Git-Fetch -Remote origin -Tags
    Fetches from origin including tags
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory = $false)]
        [string]$Remote,
        
        [Parameter(Mandatory = $false)]
        [switch]$All,
        
        [Parameter(Mandatory = $false)]
        [switch]$Prune,
        
        [Parameter(Mandatory = $false)]
        [switch]$Tags,
        
        [Parameter(Mandatory = $false)]
        [switch]$Verbose
    )
    
    begin {
        # Verify we're in a git repository
        try {
            $null = git rev-parse --git-dir 2>$null
        }
        catch {
            Write-Error "Not in a git repository"
            return
        }
    }
    
    process {
        try {
            # Build git fetch command
            $gitArgs = @('fetch')
            
            if ($All) {
                $gitArgs += '--all'
            }
            
            if ($Prune) {
                $gitArgs += '--prune'
            }
            
            if ($Tags) {
                $gitArgs += '--tags'
            }
            
            if ($Verbose) {
                $gitArgs += '--verbose'
            }
            
            if ($Remote -and -not $All) {
                $gitArgs += $Remote
            }
            
            $fetchTarget = if ($All) { "all remotes" }
                          elseif ($Remote) { $Remote }
                          else { "default remote" }
            
            if ($PSCmdlet.ShouldProcess($fetchTarget, "Fetch from")) {
                Write-Host "Fetching from $fetchTarget..." -ForegroundColor Cyan
                
                & git @gitArgs
                
                if ($LASTEXITCODE -eq 0) {
                    Write-Host "Fetch completed successfully" -ForegroundColor Green
                }
                else {
                    Write-Error "Fetch failed"
                }
            }
        }
        catch {
            Write-Error "Error during fetch: $($_.Exception.Message)"
        }
    }
}