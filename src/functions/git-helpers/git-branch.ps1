function Git-Branch {
    <#
    .SYNOPSIS
    Git branch operations (list, create, delete)
    
    .DESCRIPTION
    Provides comprehensive branch management functionality including listing, creating, and deleting branches.
    Migrated from git-scripts/branch.ps1 with enhanced features.
    
    .PARAMETER Action
    The action to perform: list, create, or delete
    
    .PARAMETER Name
    The name of the branch for create/delete operations
    
    .PARAMETER Remote
    Show remote branches when listing
    
    .PARAMETER All
    Show all branches (local and remote) when listing
    
    .PARAMETER Force
    Force delete branch (use with delete action)
    
    .PARAMETER CopyToClipboard
    Copy branch information to clipboard
    
    .EXAMPLE
    Git-Branch
    Lists local branches and shows current branch
    
    .EXAMPLE
    Git-Branch -Action list -Remote
    Lists remote branches
    
    .EXAMPLE
    Git-Branch -Action create -Name feature/new-feature
    Creates a new branch
    
    .EXAMPLE
    Git-Branch -Action delete -Name feature/old-feature
    Deletes a branch
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory = $false)]
        [ValidateSet('list', 'create', 'delete')]
        [string]$Action = 'list',
        
        [Parameter(Mandatory = $false)]
        [string]$Name,
        
        [Parameter(Mandatory = $false)]
        [switch]$Remote,
        
        [Parameter(Mandatory = $false)]
        [switch]$All,
        
        [Parameter(Mandatory = $false)]
        [switch]$Force,
        
        [Parameter(Mandatory = $false)]
        [switch]$CopyToClipboard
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
        switch ($Action) {
            'list' {
                try {
                    if ($All) {
                        $branches = git branch -a
                    }
                    elseif ($Remote) {
                        $branches = git branch -r
                    }
                    else {
                        $branches = git branch
                    }
                    
                    if ($LASTEXITCODE -ne 0) {
                        Write-Error "Failed to list branches"
                        return
                    }
                    
                    Write-Host "`nBranches:" -ForegroundColor Cyan
                    $branchList = ""
                    
                    # Convert to string and split properly
                    $branchString = $branches | Out-String
                    $branchLines = $branchString -split "`r?`n" | Where-Object { $_.Trim() -ne "" }
                    
                    for ($i = 0; $i -lt $branchLines.Count; $i++) {
                        $branchName = $branchLines[$i].ToString().Trim()
                        $lineNumber = $i + 1
                        $branchList += "$lineNumber. $branchName`n"
                        
                        if ($branchName -match '^\*') {
                            Write-Host "$lineNumber. $branchName" -ForegroundColor Green
                        }
                        else {
                            Write-Host "$lineNumber. $branchName" -ForegroundColor White
                        }
                    }
                    
                    if ($CopyToClipboard) {
                        $branchList | Set-Clipboard
                        Write-Host "`nBranch list copied to clipboard!" -ForegroundColor Yellow
                    }
                    
                    # Also show current branch if not showing remote/all
                    if (-not $Remote -and -not $All) {
                        $currentBranch = git rev-parse --abbrev-ref HEAD 2>$null
                        if ($LASTEXITCODE -eq 0) {
                            Write-Host "`nCurrent branch: " -NoNewline
                            Write-Host "$currentBranch" -ForegroundColor Green
                            
                            if ($CopyToClipboard) {
                                $currentBranch | Set-Clipboard
                                Write-Host "Current branch name copied to clipboard!" -ForegroundColor Yellow
                            }
                        }
                    }
                }
                catch {
                    Write-Error "Error listing branches: $($_.Exception.Message)"
                }
            }
            
            'create' {
                if (-not $Name) {
                    Write-Error "Branch name is required for create action"
                    return
                }
                
                # Validate branch name
                if ($Name -match '[\\/:*?"<>|]') {
                    Write-Error "Invalid branch name. Branch names cannot contain: \ / : * ? `" < > |"
                    return
                }
                
                if ($PSCmdlet.ShouldProcess($Name, "Create branch")) {
                    try {
                        git checkout -b $Name
                        if ($LASTEXITCODE -eq 0) {
                            Write-Host "Successfully created and switched to branch: " -NoNewline
                            Write-Host "$Name" -ForegroundColor Green
                        }
                        else {
                            Write-Error "Failed to create branch: $Name"
                        }
                    }
                    catch {
                        Write-Error "Error creating branch: $($_.Exception.Message)"
                    }
                }
            }
            
            'delete' {
                if (-not $Name) {
                    Write-Error "Branch name is required for delete action"
                    return
                }
                
                # Check if trying to delete current branch
                $currentBranch = git rev-parse --abbrev-ref HEAD 2>$null
                if ($currentBranch -eq $Name) {
                    Write-Error "Cannot delete the currently checked out branch: $Name"
                    return
                }
                
                if ($PSCmdlet.ShouldProcess($Name, "Delete branch")) {
                    try {
                        if ($Force) {
                            git branch -D $Name
                        }
                        else {
                            git branch -d $Name
                        }
                        
                        if ($LASTEXITCODE -eq 0) {
                            Write-Host "Successfully deleted branch: " -NoNewline
                            Write-Host "$Name" -ForegroundColor Red
                        }
                        else {
                            if (-not $Force) {
                                Write-Warning "Branch may have unmerged changes. Use -Force to force delete."
                            }
                            Write-Error "Failed to delete branch: $Name"
                        }
                    }
                    catch {
                        Write-Error "Error deleting branch: $($_.Exception.Message)"
                    }
                }
            }
        }
    }
}