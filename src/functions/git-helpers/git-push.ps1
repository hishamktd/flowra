function Git-Push {
    <#
    .SYNOPSIS
    Git push operations
    
    .DESCRIPTION
    Provides git push functionality with enhanced options and error handling.
    Migrated from git-scripts/push.ps1 with enhanced features.
    
    .PARAMETER Remote
    The remote to push to
    
    .PARAMETER Branch
    The branch to push
    
    .PARAMETER Force
    Force push (use with caution)
    
    .PARAMETER SetUpstream
    Set upstream tracking for the branch
    
    .PARAMETER All
    Push all branches
    
    .PARAMETER Tags
    Push tags along with commits
    
    .EXAMPLE
    Git-Push
    Pushes to default remote and branch
    
    .EXAMPLE
    Git-Push -Remote origin -Branch main
    Pushes to origin/main
    
    .EXAMPLE
    Git-Push -SetUpstream
    Pushes and sets upstream tracking
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory = $false)]
        [string]$Remote,
        
        [Parameter(Mandatory = $false)]
        [string]$Branch,
        
        [Parameter(Mandatory = $false)]
        [switch]$Force,
        
        [Parameter(Mandatory = $false)]
        [switch]$SetUpstream,
        
        [Parameter(Mandatory = $false)]
        [switch]$All,
        
        [Parameter(Mandatory = $false)]
        [switch]$Tags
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
            # Build git push command
            $gitArgs = @('push')
            
            if ($Force) {
                # Warn about force push
                Write-Warning "Force push can overwrite remote history. Use with caution!"
                $gitArgs += '--force'
            }
            
            if ($SetUpstream) {
                $gitArgs += '--set-upstream'
            }
            
            if ($All) {
                $gitArgs += '--all'
            }
            
            if ($Tags) {
                $gitArgs += '--tags'
            }
            
            if ($Remote) {
                $gitArgs += $Remote
                if ($Branch) {
                    $gitArgs += $Branch
                }
            }
            
            $pushTarget = if ($Remote -and $Branch) { "$Remote/$Branch" } 
                         elseif ($Remote) { $Remote }
                         else { "default remote" }
            
            if ($PSCmdlet.ShouldProcess($pushTarget, "Push to")) {
                Write-Host "Pushing to $pushTarget..." -ForegroundColor Cyan
                
                & git @gitArgs
                
                if ($LASTEXITCODE -eq 0) {
                    Write-Host "Push completed successfully" -ForegroundColor Green
                }
                else {
                    Write-Error "Push failed"
                }
            }
        }
        catch {
            Write-Error "Error during push: $($_.Exception.Message)"
        }
    }
}