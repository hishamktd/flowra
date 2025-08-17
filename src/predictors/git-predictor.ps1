# Git Command Predictor
# Provides intelligent tab completion for Git commands

using namespace System.Collections.Generic
using namespace System.Management.Automation
using namespace System.Management.Automation.Subsystem

class GitPredictor : ICommandPredictor {
    [string] $Name = "GitPredictor"
    [string] $Description = "Provides Git command predictions"
    
    [List[PredictionResult]] GetSuggestion([PredictionContext] $context) {
        $suggestions = [List[PredictionResult]]::new()
        
        $inputText = $context.InputAst.ToString()
        
        # Git branch suggestions
        if ($inputText -match "git\s+(checkout|switch|branch|merge)\s*(.*)$") {
            $branches = $this.GetGitBranches()
            foreach ($branch in $branches) {
                if ($branch -like "*$($matches[2])*") {
                    $suggestion = [PredictionResult]::new($branch)
                    $suggestions.Add($suggestion)
                }
            }
        }
        
        # Git status shortcuts
        if ($inputText -match "git\s*$") {
            $commonCommands = @("status", "add", "commit", "push", "pull", "checkout", "branch", "merge", "log")
            foreach ($cmd in $commonCommands) {
                $suggestion = [PredictionResult]::new("git $cmd")
                $suggestions.Add($suggestion)
            }
        }
        
        return $suggestions
    }
    
    [string[]] GetGitBranches() {
        try {
            $branches = git branch --format="%(refname:short)" 2>$null
            return $branches | Where-Object { $_ -ne $null }
        }
        catch {
            return @()
        }
    }
}

# Register the predictor
$predictor = [GitPredictor]::new()
Register-CommandPredictor -CommandPredictor $predictor