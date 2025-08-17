# Git Helpers Usage Guide

This document provides detailed usage examples for all Git helper functions in the PowerShell Toolkit.

## Get-Branch

Gets the current Git branch or lists all branches.

### Syntax
```powershell
Get-Branch [-All]
```

### Parameters
- **All** (Switch): Lists all branches instead of just the current branch

### Examples

#### Get Current Branch
```powershell
Get-Branch
# Output: main
```

#### List All Branches
```powershell
Get-Branch -All
# Output:
# main
# feature/user-auth
# develop
# hotfix/critical-bug
```

---

## Switch-Branch

Switches to a specified Git branch.

### Syntax
```powershell
Switch-Branch -BranchName <String> [-Create]
```

### Parameters
- **BranchName** (String, Mandatory): The name of the branch to switch to
- **Create** (Switch): Creates a new branch if it doesn't exist

### Examples

#### Switch to Existing Branch
```powershell
Switch-Branch -BranchName "develop"
# Switches to the develop branch
```

#### Create and Switch to New Branch
```powershell
Switch-Branch -BranchName "feature/new-login" -Create
# Creates and switches to a new branch called feature/new-login
```

#### Switch with Tab Completion
The module includes intelligent predictors that provide tab completion for branch names:
```powershell
Switch-Branch -BranchName fea<TAB>
# Expands to available branches starting with "fea"
```

---

## Delete-Branch

Deletes a Git branch locally and optionally from the remote repository.

### Syntax
```powershell
Delete-Branch -BranchName <String> [-Force] [-Remote]
```

### Parameters
- **BranchName** (String, Mandatory): The name of the branch to delete
- **Force** (Switch): Forces deletion even if the branch hasn't been merged
- **Remote** (Switch): Also deletes the branch from the remote repository

### Examples

#### Delete Local Branch (Safe)
```powershell
Delete-Branch -BranchName "feature/completed-feature"
# Safely deletes the branch (only if merged)
```

#### Force Delete Local Branch
```powershell
Delete-Branch -BranchName "feature/abandoned-feature" -Force
# Force deletes the branch even if not merged
```

#### Delete Branch Locally and Remotely
```powershell
Delete-Branch -BranchName "hotfix/old-fix" -Force -Remote
# Deletes the branch both locally and from origin
```

#### Delete with Tab Completion
The branch predictor excludes the current branch from deletion suggestions:
```powershell
Delete-Branch -BranchName old<TAB>
# Shows branches starting with "old" (excluding current branch)
```

---

## Predictors

The Git helpers include intelligent predictors that enhance the command-line experience:

### GitPredictor
Provides suggestions for Git commands:
```powershell
git <TAB>
# Shows: status, add, commit, push, pull, checkout, branch, merge, log

git checkout <TAB>
# Shows available branch names
```

### BranchPredictor
Provides branch-specific suggestions for module functions:
```powershell
Switch-Branch <TAB>
# Shows: Switch-Branch -BranchName "branch1", Switch-Branch -BranchName "branch2", etc.

Delete-Branch <TAB>
# Shows available branches (excluding current branch)
```

---

## Error Handling

All Git helper functions include comprehensive error handling:

```powershell
# If not in a Git repository
Get-Branch
# Output: Error message explaining the issue

# If branch doesn't exist
Switch-Branch -BranchName "nonexistent-branch"
# Output: Error message with helpful information
```

---

## Best Practices

1. **Always check current branch** before switching:
   ```powershell
   Get-Branch
   Switch-Branch -BranchName "new-branch"
   ```

2. **Use tab completion** to avoid typos in branch names

3. **Be cautious with force delete**:
   ```powershell
   # Check what you're deleting first
   Get-Branch -All
   Delete-Branch -BranchName "old-branch" -Force
   ```

4. **Combine with other Git operations**:
   ```powershell
   Get-Branch
   Switch-Branch -BranchName "main"
   # Now safe to delete feature branch
   Delete-Branch -BranchName "feature/completed" -Remote
   ```