Describe "Git-Branch" {
    BeforeAll {
        # Import the module
        $ModulePath = Join-Path $PSScriptRoot "../../PowerShell-Toolkit.psd1"
        Import-Module $ModulePath -Force
    }
    BeforeEach {
        # Mock git commands
        Mock git { 
            switch ($args[0]) {
                'rev-parse' {
                    if ($args[1] -eq '--git-dir') {
                        return ".git"
                    }
                    elseif ($args[1] -eq '--abbrev-ref' -and $args[2] -eq 'HEAD') {
                        return "main"
                    }
                }
                'branch' {
                    if ($args[1] -eq '-a') {
                        return @(
                            "* main",
                            "  feature/test",
                            "  remotes/origin/main",
                            "  remotes/origin/develop"
                        ) -join "`n"
                    }
                    elseif ($args[1] -eq '-r') {
                        return @(
                            "  origin/main",
                            "  origin/develop"
                        ) -join "`n"
                    }
                    elseif ($args[1] -eq '-d') {
                        return "Deleted branch $($args[2])"
                    }
                    elseif ($args[1] -eq '-D') {
                        return "Deleted branch $($args[2]) (was abc1234)"
                    }
                    else {
                        return @(
                            "* main",
                            "  feature/test"
                        ) -join "`n"
                    }
                }
                'checkout' {
                    if ($args[1] -eq '-b') {
                        return "Switched to a new branch '$($args[2])'"
                    }
                }
            }
        } -ModuleName PowerShell-Toolkit
        
        Mock Set-Clipboard { } -ModuleName PowerShell-Toolkit
        Mock Write-Host { } -ModuleName PowerShell-Toolkit
        Mock Write-Error { } -ModuleName PowerShell-Toolkit
        Mock Write-Warning { } -ModuleName PowerShell-Toolkit
        
        # Set successful exit code by default
        $global:LASTEXITCODE = 0
    }

    Context "List Action" {
        It "Should list local branches by default" {
            Git-Branch
            
            Assert-MockCalled git -Times 1 -ParameterFilter { $args[0] -eq 'rev-parse' -and $args[1] -eq '--git-dir' } -ModuleName PowerShell-Toolkit
            Assert-MockCalled git -Times 1 -ParameterFilter { $args[0] -eq 'branch' -and $args.Count -eq 1 } -ModuleName PowerShell-Toolkit
            Assert-MockCalled git -Times 1 -ParameterFilter { $args[0] -eq 'rev-parse' -and $args[1] -eq '--abbrev-ref' } -ModuleName PowerShell-Toolkit
        }

        It "Should list remote branches when -Remote is specified" {
            Git-Branch -Action list -Remote
            
            Assert-MockCalled git -Times 1 -ParameterFilter { $args[0] -eq 'branch' -and $args[1] -eq '-r' } -ModuleName PowerShell-Toolkit
        }

        It "Should list all branches when -All is specified" {
            Git-Branch -Action list -All
            
            Assert-MockCalled git -Times 1 -ParameterFilter { $args[0] -eq 'branch' -and $args[1] -eq '-a' } -ModuleName PowerShell-Toolkit
        }

        It "Should copy to clipboard when -CopyToClipboard is specified" {
            Git-Branch -CopyToClipboard
            
            Assert-MockCalled Set-Clipboard -Times 2 -ModuleName PowerShell-Toolkit
        }
    }

    Context "Create Action" {
        It "Should create a new branch successfully" {
            Git-Branch -Action create -Name "feature/new-feature"
            
            Assert-MockCalled git -Times 1 -ParameterFilter { 
                $args[0] -eq 'checkout' -and $args[1] -eq '-b' -and $args[2] -eq 'feature/new-feature' 
            } -ModuleName PowerShell-Toolkit
        }

        It "Should fail when no branch name is provided" {
            { Git-Branch -Action create } | Should -Throw
        }

        It "Should validate branch name and reject invalid characters" {
            Mock Write-Error { } -ModuleName PowerShell-Toolkit
            
            Git-Branch -Action create -Name "feature/test*"
            
            Assert-MockCalled Write-Error -Times 1 -ParameterFilter { 
                $args[0] -like "*Invalid branch name*" 
            } -ModuleName PowerShell-Toolkit
        }
    }

    Context "Delete Action" {
        It "Should delete a branch successfully" {
            Git-Branch -Action delete -Name "feature/old-feature"
            
            Assert-MockCalled git -Times 1 -ParameterFilter { 
                $args[0] -eq 'branch' -and $args[1] -eq '-d' -and $args[2] -eq 'feature/old-feature' 
            } -ModuleName PowerShell-Toolkit
        }

        It "Should force delete when -Force is specified" {
            Git-Branch -Action delete -Name "feature/old-feature" -Force
            
            Assert-MockCalled git -Times 1 -ParameterFilter { 
                $args[0] -eq 'branch' -and $args[1] -eq '-D' -and $args[2] -eq 'feature/old-feature' 
            } -ModuleName PowerShell-Toolkit
        }

        It "Should fail when no branch name is provided" {
            Mock Write-Error { } -ModuleName PowerShell-Toolkit
            
            Git-Branch -Action delete
            
            Assert-MockCalled Write-Error -Times 1 -ParameterFilter { 
                $args[0] -like "*Branch name is required*" 
            } -ModuleName PowerShell-Toolkit
        }

        It "Should prevent deleting current branch" {
            Mock Write-Error { } -ModuleName PowerShell-Toolkit
            
            Git-Branch -Action delete -Name "main"
            
            Assert-MockCalled Write-Error -Times 1 -ParameterFilter { 
                $args[0] -like "*Cannot delete the currently checked out branch*" 
            } -ModuleName PowerShell-Toolkit
        }
    }

    Context "Error Handling" {
        It "Should handle non-git repository" {
            Mock git { throw "Not a git repository" } -ParameterFilter { $args[0] -eq 'rev-parse' } -ModuleName PowerShell-Toolkit
            Mock Write-Error { } -ModuleName PowerShell-Toolkit
            
            Git-Branch
            
            Assert-MockCalled Write-Error -Times 1 -ParameterFilter { 
                $args[0] -like "*Not in a git repository*" 
            } -ModuleName PowerShell-Toolkit
        }

        It "Should handle git command failures" {
            $global:LASTEXITCODE = 1
            Mock Write-Error { } -ModuleName PowerShell-Toolkit
            
            Git-Branch
            
            Assert-MockCalled Write-Error -Times 1 -ParameterFilter { 
                $args[0] -like "*Failed to list branches*" 
            } -ModuleName PowerShell-Toolkit
        }
    }

    Context "WhatIf Support" {
        It "Should support WhatIf for create action" {
            Git-Branch -Action create -Name "test-branch" -WhatIf
            
            # Should not actually call git checkout
            Assert-MockCalled git -Times 0 -ParameterFilter { $args[0] -eq 'checkout' } -ModuleName PowerShell-Toolkit
        }

        It "Should support WhatIf for delete action" {
            Git-Branch -Action delete -Name "test-branch" -WhatIf
            
            # Should not actually call git branch -d
            Assert-MockCalled git -Times 0 -ParameterFilter { $args[0] -eq 'branch' -and $args[1] -eq '-d' } -ModuleName PowerShell-Toolkit
        }
    }
}