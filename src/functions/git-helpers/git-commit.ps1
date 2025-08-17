function Git-Commit {
    <#
    .SYNOPSIS
    Git commit operations with enhanced options
    
    .DESCRIPTION
    Provides enhanced commit functionality with message validation, staging options, and conventional commit support.
    Migrated from git-scripts/commit.ps1 with enhanced features.
    
    .PARAMETER Message
    The commit message
    
    .PARAMETER All
    Stage all changes before committing
    
    .PARAMETER Amend
    Amend the previous commit
    
    .PARAMETER Type
    Conventional commit type (feat, fix, docs, style, refactor, test, chore)
    
    .PARAMETER Scope
    Conventional commit scope
    
    .PARAMETER Interactive
    Use interactive commit message editor
    
    .PARAMETER DryRun
    Show what would be committed without actually committing
    
    .EXAMPLE
    Git-Commit -Message "Add new feature"
    Commits staged changes with message
    
    .EXAMPLE
    Git-Commit -All -Message "Fix bug in authentication"
    Stages all changes and commits with message
    
    .EXAMPLE
    Git-Commit -Type feat -Scope auth -Message "add OAuth support"
    Creates conventional commit: "feat(auth): add OAuth support"
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory = $false)]
        [string]$Message,
        
        [Parameter(Mandatory = $false)]
        [switch]$All,
        
        [Parameter(Mandatory = $false)]
        [switch]$Amend,
        
        [Parameter(Mandatory = $false)]
        [ValidateSet('feat', 'fix', 'docs', 'style', 'refactor', 'test', 'chore', 'ci', 'build', 'perf')]
        [string]$Type,
        
        [Parameter(Mandatory = $false)]
        [string]$Scope,
        
        [Parameter(Mandatory = $false)]
        [switch]$Interactive,
        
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
            # Handle staging if requested
            if ($All) {
                Write-Host "Staging all changes..." -ForegroundColor Cyan
                git add .
                if ($LASTEXITCODE -ne 0) {
                    Write-Error "Failed to stage files"
                    return
                }
                Write-Host "Files staged successfully" -ForegroundColor Green
            }
            
            # Check if there are changes to commit (unless amending)
            if (-not $Amend) {
                $status = git status --porcelain 2>$null
                if (-not $status -or $status.Count -eq 0) {
                    Write-Host "No changes to commit. Working tree is clean." -ForegroundColor Yellow
                    return
                }
            }
            
            # Handle message creation
            $commitMessage = ""
            
            if ($Type) {
                # Build conventional commit message
                $commitMessage = $Type
                if ($Scope) {
                    $commitMessage += "($Scope)"
                }
                $commitMessage += ": "
                
                if ($Message) {
                    $commitMessage += $Message
                }
                else {
                    $promptMessage = Read-Host "Enter commit description for $Type$(if($Scope){"($Scope)"}):"
                    $commitMessage += $promptMessage
                }
            }
            elseif ($Message) {
                $commitMessage = $Message
            }
            elseif (-not $Interactive -and -not $Amend) {
                # Prompt for message if not provided and not using interactive mode
                $commitMessage = Read-Host "Please enter a commit message"
                if (-not $commitMessage) {
                    Write-Error "Commit message is required"
                    return
                }
            }
            
            # Validate commit message (basic validation)
            if ($commitMessage -and $commitMessage.Length -gt 72) {
                Write-Warning "Commit message is longer than 72 characters. Consider shortening the first line."
            }
            
            # Build git commit command
            $gitArgs = @('commit')
            
            if ($commitMessage -and -not $Interactive) {
                $gitArgs += @('-m', $commitMessage)
            }
            
            if ($Amend) {
                $gitArgs += '--amend'
                if (-not $commitMessage -and -not $Interactive) {
                    $gitArgs += '--no-edit'
                }
            }
            
            if ($DryRun) {
                $gitArgs += '--dry-run'
            }
            
            # Show what will be committed if dry run
            if ($DryRun) {
                Write-Host "`nDry run - showing what would be committed:" -ForegroundColor Cyan
                git status --short
                Write-Host "`nCommit command that would be executed:" -ForegroundColor Cyan
                Write-Host "git $($gitArgs -join ' ')" -ForegroundColor White
                return
            }
            
            # Execute commit
            if ($PSCmdlet.ShouldProcess($commitMessage, "Commit changes")) {
                if ($Interactive) {
                    # Use interactive editor
                    git commit
                }
                else {
                    # Use provided message
                    & git @gitArgs
                }
                
                if ($LASTEXITCODE -eq 0) {
                    Write-Host "Commit successful!" -ForegroundColor Green
                    
                    # Show commit info
                    $commitInfo = git log -1 --oneline 2>$null
                    if ($commitInfo) {
                        Write-Host "Committed: $commitInfo" -ForegroundColor Cyan
                    }
                }
                else {
                    Write-Error "Commit failed"
                }
            }
        }
        catch {
            Write-Error "Error during commit: $($_.Exception.Message)"
        }
    }
}