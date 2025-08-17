function Git-Switch {
    <#
    .SYNOPSIS
    Git branch switching operations
    
    .DESCRIPTION
    Provides branch switching functionality with validation, error handling, and branch creation options.
    Migrated from git-scripts/switch.ps1 with enhanced features.
    
    .PARAMETER Branch
    The branch name to switch to
    
    .PARAMETER Create
    Create the branch if it doesn't exist
    
    .PARAMETER Force
    Force switch even with uncommitted changes
    
    .PARAMETER Track
    Set up tracking when creating a new branch
    
    .EXAMPLE
    Git-Switch -Branch main
    Switches to the main branch
    
    .EXAMPLE
    Git-Switch -Branch feature/new -Create
    Creates and switches to a new branch
    
    .EXAMPLE
    Git-Switch -Branch develop -Force
    Force switches to develop branch
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [string]$Branch,
        
        [Parameter(Mandatory = $false)]
        [switch]$Create,
        
        [Parameter(Mandatory = $false)]
        [switch]$Force,
        
        [Parameter(Mandatory = $false)]
        [switch]$Track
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
            # Validate branch name
            if ($Branch -match '[\\/:*?"<>|]') {
                Write-Error "Invalid branch name. Branch names cannot contain: \ / : * ? `" < > |"
                return
            }
            
            # Get current branch
            $currentBranch = git rev-parse --abbrev-ref HEAD 2>$null
            if ($currentBranch -eq $Branch) {
                Write-Host "Already on branch '$Branch'" -ForegroundColor Yellow
                return
            }
            
            # Get list of local branches
            $localBranches = git branch --format="%(refname:short)" 2>$null | ForEach-Object { $_.Trim() }
            
            # Check if branch exists locally
            $branchExists = $localBranches -contains $Branch
            
            if ($branchExists) {
                # Branch exists, switch to it
                if ($PSCmdlet.ShouldProcess($Branch, "Switch to branch")) {
                    Write-Host "Switching to branch '$Branch'..." -ForegroundColor Cyan
                    
                    $gitArgs = @('switch', $Branch)
                    if ($Force) {
                        $gitArgs += '--force'
                    }
                    
                    & git @gitArgs
                    
                    if ($LASTEXITCODE -eq 0) {
                        Write-Host "Successfully switched to branch '$Branch'" -ForegroundColor Green
                    }
                    else {
                        Write-Error "Failed to switch to branch '$Branch'"
                    }
                }
            }
            else {
                # Branch doesn't exist
                if ($Create) {
                    # Create and switch to new branch
                    if ($PSCmdlet.ShouldProcess($Branch, "Create and switch to branch")) {
                        Write-Host "Creating and switching to branch '$Branch'..." -ForegroundColor Cyan
                        
                        $gitArgs = @('switch', '-c', $Branch)
                        if ($Track) {
                            $gitArgs += '--track'
                        }
                        
                        & git @gitArgs
                        
                        if ($LASTEXITCODE -eq 0) {
                            Write-Host "Successfully created and switched to branch '$Branch'" -ForegroundColor Green
                        }
                        else {
                            Write-Error "Failed to create branch '$Branch'"
                        }
                    }
                }
                else {
                    # Ask user if they want to create the branch
                    $confirmation = Read-Host "Branch '$Branch' does not exist. Do you want to create it? (Y/n)"
                    if ([string]::IsNullOrWhiteSpace($confirmation) -or $confirmation -match "(?i)^y(es)?$") {
                        if ($PSCmdlet.ShouldProcess($Branch, "Create and switch to branch")) {
                            Write-Host "Creating and switching to branch '$Branch'..." -ForegroundColor Cyan
                            
                            $gitArgs = @('switch', '-c', $Branch)
                            if ($Track) {
                                $gitArgs += '--track'
                            }
                            
                            & git @gitArgs
                            
                            if ($LASTEXITCODE -eq 0) {
                                Write-Host "Successfully created and switched to branch '$Branch'" -ForegroundColor Green
                            }
                            else {
                                Write-Error "Failed to create branch '$Branch'"
                            }
                        }
                    }
                    else {
                        Write-Host "Operation canceled." -ForegroundColor Yellow
                    }
                }
            }
        }
        catch {
            Write-Error "Error switching branch: $($_.Exception.Message)"
        }
    }
}