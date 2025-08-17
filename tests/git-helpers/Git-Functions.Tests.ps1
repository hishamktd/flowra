Describe "Git Functions" {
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
                    elseif ($args[1] -eq '--verify') {
                        return "abc1234567890"
                    }
                }
                'status' {
                    if ($args[1] -eq '--porcelain' -or $args[1] -eq '-s') {
                        return @(
                            "M  file1.txt",
                            "A  file2.txt",
                            "?? file3.txt"
                        ) -join "`n"
                    }
                }
                'branch' {
                    if ($args[1] -eq '--format="%(refname:short)"') {
                        return @("main", "develop", "feature/test") -join "`n"
                    }
                    elseif ($args[1] -eq '-v') {
                        return @(
                            "* main    abc1234 Latest commit",
                            "  develop def5678 Another commit"
                        ) -join "`n"
                    }
                }
                'switch' {
                    return "Switched to branch '$($args[1])'"
                }
                'pull' {
                    return "Already up to date."
                }
                'push' {
                    return "Everything up-to-date"
                }
                'fetch' {
                    return "Fetching origin"
                }
                'log' {
                    return "abc1234 Test commit message"
                }
                'revert' {
                    return "Revert successful"
                }
                'clean' {
                    if ($args[1] -eq '--dry-run') {
                        return "Would remove file3.txt"
                    }
                    return "Removing file3.txt"
                }
                'reset' {
                    return "HEAD is now at abc1234"
                }
                'stash' {
                    return "Saved working directory"
                }
                'diff' {
                    if ($args[1] -eq '--name-only') {
                        return "file1.txt"
                    }
                    return "diff content"
                }
                'ls-files' {
                    return "file3.txt"
                }
            }
        } -ModuleName PowerShell-Toolkit
        
        Mock Read-Host { return "y" } -ModuleName PowerShell-Toolkit
        Mock Write-Host { } -ModuleName PowerShell-Toolkit
        Mock Write-Error { } -ModuleName PowerShell-Toolkit
        Mock Write-Warning { } -ModuleName PowerShell-Toolkit
        
        # Set successful exit code by default
        $global:LASTEXITCODE = 0
    }

    Context "Git-Status" {
        It "Should show short status" {
            Git-Status -Short
            
            Assert-MockCalled git -Times 1 -ParameterFilter { $args[0] -eq 'status' -and $args[1] -eq '-s' } -ModuleName PowerShell-Toolkit
        }

        It "Should show porcelain format" {
            Git-Status -Porcelain
            
            Assert-MockCalled git -Times 1 -ParameterFilter { $args[0] -eq 'status' -and $args[1] -eq '--porcelain' } -ModuleName PowerShell-Toolkit
        }
    }

    Context "Git-Switch" {
        It "Should switch to existing branch" {
            Git-Switch -Branch "develop"
            
            Assert-MockCalled git -Times 1 -ParameterFilter { $args[0] -eq 'switch' -and $args[1] -eq 'develop' } -ModuleName PowerShell-Toolkit
        }

        It "Should create new branch when -Create is specified" {
            Git-Switch -Branch "new-feature" -Create
            
            Assert-MockCalled git -Times 1 -ParameterFilter { 
                $args[0] -eq 'switch' -and $args[1] -eq '-c' -and $args[2] -eq 'new-feature'
            } -ModuleName PowerShell-Toolkit
        }
    }

    Context "Git-Pull" {
        It "Should pull from default remote" {
            Git-Pull
            
            Assert-MockCalled git -Times 1 -ParameterFilter { $args[0] -eq 'pull' } -ModuleName PowerShell-Toolkit
        }

        It "Should pull with rebase" {
            Git-Pull -Rebase
            
            Assert-MockCalled git -Times 1 -ParameterFilter { 
                $args[0] -eq 'pull' -and $args[1] -eq '--rebase'
            } -ModuleName PowerShell-Toolkit
        }
    }

    Context "Git-Push" {
        It "Should push to default remote" {
            Git-Push
            
            Assert-MockCalled git -Times 1 -ParameterFilter { $args[0] -eq 'push' } -ModuleName PowerShell-Toolkit
        }

        It "Should warn about force push" {
            Git-Push -Force
            
            Assert-MockCalled Write-Warning -Times 1 -ParameterFilter { 
                $args[0] -like "*Force push*" 
            } -ModuleName PowerShell-Toolkit
        }
    }

    Context "Git-Fetch" {
        It "Should fetch from default remote" {
            Git-Fetch
            
            Assert-MockCalled git -Times 1 -ParameterFilter { $args[0] -eq 'fetch' } -ModuleName PowerShell-Toolkit
        }

        It "Should fetch from all remotes" {
            Git-Fetch -All
            
            Assert-MockCalled git -Times 1 -ParameterFilter { 
                $args[0] -eq 'fetch' -and $args[1] -eq '--all'
            } -ModuleName PowerShell-Toolkit
        }
    }

    Context "Git-Log" {
        It "Should show log with specified count" {
            Git-Log -Count 5
            
            Assert-MockCalled git -Times 1 -ParameterFilter { 
                $args[0] -eq 'log' -and $args[1] -eq '-5'
            } -ModuleName PowerShell-Toolkit
        }

        It "Should show oneline format" {
            Git-Log -Oneline
            
            Assert-MockCalled git -Times 1 -ParameterFilter { 
                $args[0] -eq 'log' -and $args -contains '--oneline'
            } -ModuleName PowerShell-Toolkit
        }
    }

    Context "Git-Revert" {
        It "Should revert specified commit" {
            Git-Revert -Commit "abc123"
            
            Assert-MockCalled git -Times 1 -ParameterFilter { 
                $args[0] -eq 'revert' -and $args[1] -eq 'abc123'
            } -ModuleName PowerShell-Toolkit
        }

        It "Should validate commit hash" {
            Mock git { 
                if ($args[0] -eq 'rev-parse' -and $args[1] -eq '--verify') {
                    $global:LASTEXITCODE = 1
                    throw "Invalid commit"
                }
            } -ModuleName PowerShell-Toolkit
            Mock Write-Error { } -ModuleName PowerShell-Toolkit
            
            Git-Revert -Commit "invalid"
            
            Assert-MockCalled Write-Error -Times 1 -ParameterFilter { 
                $args[0] -like "*Invalid commit hash*" 
            } -ModuleName PowerShell-Toolkit
        }
    }

    Context "Git-Working" {
        It "Should show working directory status by default" {
            Git-Working
            
            Assert-MockCalled git -Times 1 -ParameterFilter { $args[0] -eq 'diff' -and $args[1] -eq '--name-only' } -ModuleName PowerShell-Toolkit
        }

        It "Should clean working directory" {
            Git-Working -Clean
            
            Assert-MockCalled git -Times 1 -ParameterFilter { 
                $args[0] -eq 'clean' -and $args[1] -eq '-f'
            } -ModuleName PowerShell-Toolkit
        }

        It "Should show dry run for clean" {
            Git-Working -Clean -DryRun
            
            Assert-MockCalled git -Times 1 -ParameterFilter { 
                $args[0] -eq 'clean' -and $args[1] -eq '--dry-run'
            } -ModuleName PowerShell-Toolkit
        }

        It "Should reset working directory" {
            Git-Working -Reset
            
            Assert-MockCalled git -Times 1 -ParameterFilter { 
                $args[0] -eq 'reset' -and $args[1] -eq '--hard' -and $args[2] -eq 'HEAD'
            } -ModuleName PowerShell-Toolkit
        }

        It "Should stash changes" {
            Git-Working -Stash
            
            Assert-MockCalled git -Times 1 -ParameterFilter { 
                $args[0] -eq 'stash' -and $args[1] -eq 'push'
            } -ModuleName PowerShell-Toolkit
        }
    }

    Context "Error Handling" {
        It "Should handle non-git repository for all functions" {
            Mock git { throw "Not a git repository" } -ParameterFilter { $args[0] -eq 'rev-parse' } -ModuleName PowerShell-Toolkit
            Mock Write-Error { } -ModuleName PowerShell-Toolkit
            
            Git-Status
            Git-Switch -Branch "test"
            Git-Pull
            Git-Push
            Git-Fetch
            Git-Log
            Git-Working
            
            Assert-MockCalled Write-Error -Times 7 -ParameterFilter { 
                $args[0] -like "*Not in a git repository*" 
            } -ModuleName PowerShell-Toolkit
        }
    }
}