# Branch Command Predictor
# Provides intelligent tab completion for branch-related commands

using namespace System.Collections.Generic
using namespace System.Management.Automation
using namespace System.Management.Automation.Subsystem

class BranchPredictor : ICommandPredictor {
    [string] $Name = "BranchPredictor"
    [string] $Description = "Provides branch command predictions"
    
    [List[PredictionResult]] GetSuggestion([PredictionContext] $context) {
        $suggestions = [List[PredictionResult]]::new()
        
        $inputText = $context.InputAst.ToString()
        
        # Switch-Branch predictions
        if ($inputText -match "Switch-Branch\s*(.*)$") {
            $branches = $this.GetGitBranches()
            $filter = $matches[1].Trim()
            
            foreach ($branch in $branches) {
                if ([string]::IsNullOrEmpty($filter) -or $branch -like "*$filter*") {
                    $suggestion = [PredictionResult]::new("Switch-Branch -BranchName `"$branch`"")
                    $suggestions.Add($suggestion)
                }
            }
        }
        
        # Delete-Branch predictions
        if ($inputText -match "Delete-Branch\s*(.*)$") {
            $branches = $this.GetGitBranches() | Where-Object { $_ -ne (git branch --show-current) }
            $filter = $matches[1].Trim()
            
            foreach ($branch in $branches) {
                if ([string]::IsNullOrEmpty($filter) -or $branch -like "*$filter*") {
                    $suggestion = [PredictionResult]::new("Delete-Branch -BranchName `"$branch`"")
                    $suggestions.Add($suggestion)
                }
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
$predictor = [BranchPredictor]::new()
Register-CommandPredictor -CommandPredictor $predictor