function Git-Status {
    <#
    .SYNOPSIS
    Enhanced git status with formatting
    
    .DESCRIPTION
    Provides enhanced git status display with improved formatting and filtering options.
    Migrated from git-scripts/status.ps1 with enhanced features.
    
    .PARAMETER Short
    Display short status format
    
    .PARAMETER Porcelain
    Display porcelain (machine-readable) format
    
    .PARAMETER ShowDiff
    Show diff for unstaged and staged changes
    
    .PARAMETER ShowBranch
    Show branch and remote status information
    
    .EXAMPLE
    Git-Status
    Shows detailed git status with all sections
    
    .EXAMPLE
    Git-Status -Short
    Shows short status format
    
    .EXAMPLE
    Git-Status -ShowDiff
    Shows status with diff information
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $false)]
        [switch]$Short,
        
        [Parameter(Mandatory = $false)]
        [switch]$Porcelain,
        
        [Parameter(Mandatory = $false)]
        [switch]$ShowDiff,
        
        [Parameter(Mandatory = $false)]
        [switch]$ShowBranch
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
            if ($Porcelain) {
                # Machine-readable format
                git status --porcelain
                return
            }
            
            if ($Short) {
                # Short format
                Write-Host "Git Status (Short):" -ForegroundColor Cyan
                $status = git status -s
                if ($status) {
                    $status | ForEach-Object {
                        $line = $_.ToString()
                        if ($line -match '^M ') {
                            Write-Host $line -ForegroundColor Yellow
                        }
                        elseif ($line -match '^A ') {
                            Write-Host $line -ForegroundColor Green
                        }
                        elseif ($line -match '^D ') {
                            Write-Host $line -ForegroundColor Red
                        }
                        elseif ($line -match '^\?\?') {
                            Write-Host $line -ForegroundColor Magenta
                        }
                        else {
                            Write-Host $line -ForegroundColor White
                        }
                    }
                }
                else {
                    Write-Host "Clean working directory (no changes)." -ForegroundColor Green
                }
                return
            }
            
            # Detailed status (default)
            Write-Host "==== Git Status ====" -ForegroundColor Blue
            
            # Get basic status
            $gitStatus = git status -s
            if ($gitStatus) {
                $gitStatus | ForEach-Object {
                    $line = $_.ToString()
                    if ($line -match '^M ') {
                        Write-Host $line -ForegroundColor Yellow
                    }
                    elseif ($line -match '^A ') {
                        Write-Host $line -ForegroundColor Green
                    }
                    elseif ($line -match '^D ') {
                        Write-Host $line -ForegroundColor Red
                    }
                    elseif ($line -match '^\?\?') {
                        Write-Host $line -ForegroundColor Magenta
                    }
                    else {
                        Write-Host $line -ForegroundColor White
                    }
                }
            }
            else {
                Write-Host "Clean working directory (no changes)." -ForegroundColor Green
            }
            
            # Show diffs if requested
            if ($ShowDiff) {
                # Unstaged changes
                Write-Host "`n==== Unstaged Changes ====" -ForegroundColor Blue
                $unstagedDiff = git diff --stat 2>$null
                if ($unstagedDiff) {
                    git diff --color=always
                }
                else {
                    Write-Host "No unstaged changes found." -ForegroundColor Green
                }
                
                # Staged changes
                Write-Host "`n==== Staged Changes ====" -ForegroundColor Blue
                $stagedDiff = git diff --cached --stat 2>$null
                if ($stagedDiff) {
                    git diff --cached --color=always
                }
                else {
                    Write-Host "No staged changes found." -ForegroundColor Green
                }
            }
            
            # Show branch information if requested or by default
            if ($ShowBranch -or (-not $Short -and -not $Porcelain)) {
                Write-Host "`n==== Branch and Remote Status ====" -ForegroundColor Blue
                
                # Current branch
                $currentBranch = git rev-parse --abbrev-ref HEAD 2>$null
                if ($currentBranch) {
                    Write-Host "Current branch: " -NoNewline
                    Write-Host $currentBranch -ForegroundColor Yellow
                }
                
                # Branch list with colors
                $branches = git branch -v 2>$null
                if ($branches) {
                    $branches | ForEach-Object {
                        $line = $_.ToString()
                        if ($line -match '^\*') {
                            Write-Host $line -ForegroundColor Yellow
                        }
                        else {
                            Write-Host $line -ForegroundColor Cyan
                        }
                    }
                }
                
                # Ahead/Behind status
                try {
                    $defaultBranch = git symbolic-ref refs/remotes/origin/HEAD 2>$null
                    if ($defaultBranch) {
                        $defaultBranch = $defaultBranch -replace 'refs/remotes/origin/', ''
                    }
                    else {
                        $defaultBranch = "main"
                    }
                    
                    $aheadBehind = git rev-list --left-right --count "$defaultBranch...HEAD" 2>$null
                    if ($aheadBehind -and $aheadBehind -match "(\d+)\s+(\d+)") {
                        $behindCount = $matches[1]
                        $aheadCount = $matches[2]
                        
                        if ($aheadCount -gt 0 -or $behindCount -gt 0) {
                            Write-Host "Branch status: " -NoNewline
                            if ($aheadCount -gt 0) {
                                Write-Host "ahead by $aheadCount" -NoNewline -ForegroundColor Green
                            }
                            if ($aheadCount -gt 0 -and $behindCount -gt 0) {
                                Write-Host ", " -NoNewline
                            }
                            if ($behindCount -gt 0) {
                                Write-Host "behind by $behindCount" -NoNewline -ForegroundColor Red
                            }
                            Write-Host " commits relative to '$defaultBranch'"
                        }
                        else {
                            Write-Host "Branch is up to date with '$defaultBranch'" -ForegroundColor Green
                        }
                    }
                }
                catch {
                    Write-Host "Could not determine ahead/behind status" -ForegroundColor Yellow
                }
            }
        }
        catch {
            Write-Error "Error getting git status: $($_.Exception.Message)"
        }
    }
}