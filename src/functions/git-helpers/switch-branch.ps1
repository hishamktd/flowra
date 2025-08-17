function Switch-Branch {
    <#
    .SYNOPSIS
        Switches to a specified Git branch.
    
    .DESCRIPTION
        Changes the current Git branch to the specified branch name.
    
    .PARAMETER BranchName
        The name of the branch to switch to.
    
    .PARAMETER Create
        Creates a new branch if it doesn't exist.
    
    .EXAMPLE
        Switch-Branch -BranchName "feature/new-feature"
        Switches to the specified branch.
    
    .EXAMPLE
        Switch-Branch -BranchName "feature/new-feature" -Create
        Creates and switches to a new branch.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]$BranchName,
        
        [switch]$Create
    )
    
    try {
        if ($Create) {
            git checkout -b $BranchName
        } else {
            git checkout $BranchName
        }
    }
    catch {
        Write-Error "Failed to switch to branch '$BranchName': $_"
    }
}