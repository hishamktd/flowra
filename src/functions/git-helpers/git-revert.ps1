function Git-Revert {
    <#
    .SYNOPSIS
    Git revert operations
    
    .DESCRIPTION
    Provides git revert functionality with enhanced options and safety checks.
    Migrated from git-scripts/revert.ps1 with enhanced features.
    
    .PARAMETER Commit
    The commit hash to revert
    
    .PARAMETER NoCommit
    Don't automatically commit the revert
    
    .PARAMETER NoEdit
    Don't open editor for commit message
    
    .PARAMETER Mainline
    Specify mainline parent for merge commits
    
    .EXAMPLE
    Git-Revert -Commit abc123
    Reverts the specified commit
    
    .EXAMPLE
    Git-Revert -Commit abc123 -NoCommit
    Reverts the commit but doesn't create a commit
    
    .EXAMPLE
    Git-Revert -Commit abc123 -Mainline 1
    Reverts a merge commit using mainline 1
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [string]$Commit,
        
        [Parameter(Mandatory = $false)]
        [switch]$NoCommit,
        
        [Parameter(Mandatory = $false)]
        [switch]$NoEdit,
        
        [Parameter(Mandatory = $false)]
        [int]$Mainline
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
            # Validate commit hash
            $commitInfo = git rev-parse --verify "$Commit^{commit}" 2>$null
            if ($LASTEXITCODE -ne 0) {
                Write-Error "Invalid commit hash: $Commit"
                return
            }
            
            # Get commit information
            $commitMessage = git log -1 --pretty=format:"%s" $Commit 2>$null
            if ($commitMessage) {
                Write-Host "Commit to revert: $Commit - $commitMessage" -ForegroundColor Yellow
            }
            
            # Build git revert command
            $gitArgs = @('revert')
            
            if ($NoCommit) {
                $gitArgs += '--no-commit'
            }
            
            if ($NoEdit) {
                $gitArgs += '--no-edit'
            }
            
            if ($Mainline) {
                $gitArgs += "--mainline=$Mainline"
            }
            
            $gitArgs += $Commit
            
            if ($PSCmdlet.ShouldProcess($Commit, "Revert commit")) {
                Write-Host "Reverting commit $Commit..." -ForegroundColor Cyan
                
                & git @gitArgs
                
                if ($LASTEXITCODE -eq 0) {
                    if ($NoCommit) {
                        Write-Host "Revert changes staged successfully (not committed)" -ForegroundColor Green
                        Write-Host "Review changes and commit manually when ready" -ForegroundColor Yellow
                    }
                    else {
                        Write-Host "Commit reverted successfully" -ForegroundColor Green
                    }
                }
                else {
                    Write-Error "Revert failed. There may be conflicts to resolve."
                }
            }
        }
        catch {
            Write-Error "Error during revert: $($_.Exception.Message)"
        }
    }
}