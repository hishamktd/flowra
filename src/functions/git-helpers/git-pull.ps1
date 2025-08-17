function Git-Pull {
    <#
    .SYNOPSIS
    Git pull operations
    
    .DESCRIPTION
    Provides git pull functionality with enhanced error handling and options.
    Migrated from git-scripts/pull.ps1 with enhanced features.
    
    .PARAMETER Remote
    The remote to pull from
    
    .PARAMETER Branch
    The branch to pull
    
    .PARAMETER Rebase
    Use rebase instead of merge
    
    .PARAMETER Force
    Force pull (use with caution)
    
    .PARAMETER All
    Pull all branches
    
    .EXAMPLE
    Git-Pull
    Pulls from default remote and branch
    
    .EXAMPLE
    Git-Pull -Remote origin -Branch main
    Pulls from origin/main
    
    .EXAMPLE
    Git-Pull -Rebase
    Pulls with rebase instead of merge
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory = $false)]
        [string]$Remote,
        
        [Parameter(Mandatory = $false)]
        [string]$Branch,
        
        [Parameter(Mandatory = $false)]
        [switch]$Rebase,
        
        [Parameter(Mandatory = $false)]
        [switch]$Force,
        
        [Parameter(Mandatory = $false)]
        [switch]$All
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
            # Build git pull command
            $gitArgs = @('pull')
            
            if ($Rebase) {
                $gitArgs += '--rebase'
            }
            
            if ($Force) {
                $gitArgs += '--force'
            }
            
            if ($All) {
                $gitArgs += '--all'
            }
            
            if ($Remote) {
                $gitArgs += $Remote
                if ($Branch) {
                    $gitArgs += $Branch
                }
            }
            
            $pullTarget = if ($Remote -and $Branch) { "$Remote/$Branch" } 
                         elseif ($Remote) { $Remote }
                         else { "default remote" }
            
            if ($PSCmdlet.ShouldProcess($pullTarget, "Pull from")) {
                Write-Host "Pulling from $pullTarget..." -ForegroundColor Cyan
                
                & git @gitArgs
                
                if ($LASTEXITCODE -eq 0) {
                    Write-Host "Pull completed successfully" -ForegroundColor Green
                }
                else {
                    Write-Error "Pull failed"
                }
            }
        }
        catch {
            Write-Error "Error during pull: $($_.Exception.Message)"
        }
    }
}