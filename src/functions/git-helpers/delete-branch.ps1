function Delete-Branch {
    <#
    .SYNOPSIS
        Deletes a Git branch.
    
    .DESCRIPTION
        Removes a Git branch locally and optionally from the remote repository.
    
    .PARAMETER BranchName
        The name of the branch to delete.
    
    .PARAMETER Force
        Forces deletion of the branch even if it hasn't been merged.
    
    .PARAMETER Remote
        Also deletes the branch from the remote repository.
    
    .EXAMPLE
        Delete-Branch -BranchName "feature/old-feature"
        Deletes the specified local branch.
    
    .EXAMPLE
        Delete-Branch -BranchName "feature/old-feature" -Force -Remote
        Force deletes the branch locally and remotely.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]$BranchName,
        
        [switch]$Force,
        [switch]$Remote
    )
    
    try {
        $deleteFlag = if ($Force) { "-D" } else { "-d" }
        git branch $deleteFlag $BranchName
        
        if ($Remote) {
            git push origin --delete $BranchName
        }
    }
    catch {
        Write-Error "Failed to delete branch '$BranchName': $_"
    }
}