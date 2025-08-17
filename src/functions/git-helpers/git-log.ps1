function Git-Log {
    <#
    .SYNOPSIS
    Formatted git log display
    
    .DESCRIPTION
    Provides enhanced git log display with formatting options.
    Migrated from git-scripts/log.ps1 with enhanced features.
    
    .PARAMETER Count
    Number of commits to show
    
    .PARAMETER Oneline
    Show one line per commit
    
    .PARAMETER Graph
    Show commit graph
    
    .PARAMETER Author
    Filter by author
    
    .PARAMETER Since
    Show commits since date (e.g., "2 weeks ago")
    
    .PARAMETER Grep
    Search commit messages
    
    .EXAMPLE
    Git-Log -Count 10
    Shows last 10 commits
    
    .EXAMPLE
    Git-Log -Oneline -Graph
    Shows commit history as a graph in one-line format
    
    .EXAMPLE
    Git-Log -Author "John Doe" -Since "1 week ago"
    Shows commits by John Doe from the last week
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $false)]
        [int]$Count = 20,
        
        [Parameter(Mandatory = $false)]
        [switch]$Oneline,
        
        [Parameter(Mandatory = $false)]
        [switch]$Graph,
        
        [Parameter(Mandatory = $false)]
        [string]$Author,
        
        [Parameter(Mandatory = $false)]
        [string]$Since,
        
        [Parameter(Mandatory = $false)]
        [string]$Grep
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
            # Build git log command
            $gitArgs = @('log')
            
            if ($Count -gt 0) {
                $gitArgs += "-$Count"
            }
            
            if ($Oneline) {
                $gitArgs += '--oneline'
            }
            else {
                $gitArgs += '--pretty=format:%C(yellow)%h%C(reset) - %C(green)(%cr)%C(reset) %s %C(blue)<%an>%C(reset)'
            }
            
            if ($Graph) {
                $gitArgs += '--graph'
            }
            
            if ($Author) {
                $gitArgs += "--author=$Author"
            }
            
            if ($Since) {
                $gitArgs += "--since=$Since"
            }
            
            if ($Grep) {
                $gitArgs += "--grep=$Grep"
            }
            
            Write-Host "Git Log (showing $Count commits):" -ForegroundColor Cyan
            
            & git @gitArgs
            
            if ($LASTEXITCODE -ne 0) {
                Write-Error "Failed to retrieve git log"
            }
        }
        catch {
            Write-Error "Error retrieving git log: $($_.Exception.Message)"
        }
    }
}