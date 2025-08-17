function Git-Working {
    <#
    .SYNOPSIS
    Working directory status and operations
    
    .DESCRIPTION
    Provides working directory status and cleanup operations.
    Migrated from git-scripts/working.ps1 with enhanced features.
    
    .PARAMETER Clean
    Clean working directory of untracked files
    
    .PARAMETER Status
    Show working directory status
    
    .PARAMETER Reset
    Reset working directory to HEAD
    
    .PARAMETER Stash
    Stash current changes
    
    .PARAMETER Force
    Force clean (removes ignored files too)
    
    .PARAMETER DryRun
    Show what would be cleaned without actually cleaning
    
    .EXAMPLE
    Git-Working -Status
    Shows working directory status
    
    .EXAMPLE
    Git-Working -Clean -DryRun
    Shows what files would be cleaned
    
    .EXAMPLE
    Git-Working -Reset
    Resets working directory to HEAD
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory = $false)]
        [switch]$Clean,
        
        [Parameter(Mandatory = $false)]
        [switch]$Status,
        
        [Parameter(Mandatory = $false)]
        [switch]$Reset,
        
        [Parameter(Mandatory = $false)]
        [switch]$Stash,
        
        [Parameter(Mandatory = $false)]
        [switch]$Force,
        
        [Parameter(Mandatory = $false)]
        [switch]$DryRun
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
            if ($Status -or (-not $Clean -and -not $Reset -and -not $Stash)) {
                # Show working directory status (default action)
                Write-Host "==== Working Directory Status ====" -ForegroundColor Blue
                
                # Show modified files
                $modifiedFiles = git diff --name-only 2>$null
                if ($modifiedFiles) {
                    Write-Host "`nModified files:" -ForegroundColor Yellow
                    $modifiedFiles | ForEach-Object { Write-Host "  M $_" -ForegroundColor Yellow }
                }
                
                # Show staged files
                $stagedFiles = git diff --cached --name-only 2>$null
                if ($stagedFiles) {
                    Write-Host "`nStaged files:" -ForegroundColor Green
                    $stagedFiles | ForEach-Object { Write-Host "  A $_" -ForegroundColor Green }
                }
                
                # Show untracked files
                $untrackedFiles = git ls-files --others --exclude-standard 2>$null
                if ($untrackedFiles) {
                    Write-Host "`nUntracked files:" -ForegroundColor Magenta
                    $untrackedFiles | ForEach-Object { Write-Host "  ? $_" -ForegroundColor Magenta }
                }
                
                if (-not $modifiedFiles -and -not $stagedFiles -and -not $untrackedFiles) {
                    Write-Host "Working directory is clean" -ForegroundColor Green
                }
            }
            
            if ($Clean) {
                # Clean untracked files
                $gitArgs = @('clean')
                
                if ($DryRun) {
                    $gitArgs += '--dry-run'
                }
                else {
                    $gitArgs += '-f'
                }
                
                if ($Force) {
                    $gitArgs += '-x'  # Remove ignored files too
                }
                
                $gitArgs += '-d'  # Remove directories
                
                if ($PSCmdlet.ShouldProcess("untracked files", "Clean")) {
                    if ($DryRun) {
                        Write-Host "Files that would be cleaned:" -ForegroundColor Cyan
                    }
                    else {
                        Write-Host "Cleaning untracked files..." -ForegroundColor Cyan
                    }
                    
                    & git @gitArgs
                    
                    if ($LASTEXITCODE -eq 0 -and -not $DryRun) {
                        Write-Host "Working directory cleaned successfully" -ForegroundColor Green
                    }
                }
            }
            
            if ($Reset) {
                # Reset working directory to HEAD
                if ($PSCmdlet.ShouldProcess("working directory", "Reset to HEAD")) {
                    Write-Host "Resetting working directory to HEAD..." -ForegroundColor Cyan
                    
                    git reset --hard HEAD
                    
                    if ($LASTEXITCODE -eq 0) {
                        Write-Host "Working directory reset successfully" -ForegroundColor Green
                    }
                    else {
                        Write-Error "Failed to reset working directory"
                    }
                }
            }
            
            if ($Stash) {
                # Stash current changes
                if ($PSCmdlet.ShouldProcess("current changes", "Stash")) {
                    Write-Host "Stashing current changes..." -ForegroundColor Cyan
                    
                    git stash push -m "Stashed by Git-Working at $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
                    
                    if ($LASTEXITCODE -eq 0) {
                        Write-Host "Changes stashed successfully" -ForegroundColor Green
                    }
                    else {
                        Write-Error "Failed to stash changes"
                    }
                }
            }
        }
        catch {
            Write-Error "Error in working directory operation: $($_.Exception.Message)"
        }
    }
}