function Get-Branch {
    <#
    .SYNOPSIS
        Gets the current Git branch or lists all branches.
    
    .DESCRIPTION
        Retrieves the current Git branch name or lists all available branches in the repository.
    
    .PARAMETER All
        Lists all branches instead of just the current branch.
    
    .EXAMPLE
        Get-Branch
        Returns the current branch name.
    
    .EXAMPLE
        Get-Branch -All
        Lists all branches in the repository.
    #>
    [CmdletBinding()]
    param(
        [switch]$All
    )
    
    try {
        if ($All) {
            git branch --format="%(refname:short)"
        } else {
            git branch --show-current
        }
    }
    catch {
        Write-Error "Failed to get Git branch information: $_"
    }
}