Describe "Git-Commit" {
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
                }
                'add' {
                    return "Files staged"
                }
                'status' {
                    if ($args[1] -eq '--porcelain') {
                        return @(
                            "M  file1.txt",
                            "A  file2.txt"
                        ) -join "`n"
                    }
                    elseif ($args[1] -eq '--short') {
                        return @(
                            "M  file1.txt",
                            "A  file2.txt"
                        ) -join "`n"
                    }
                }
                'commit' {
                    return "Committed successfully"
                }
                'log' {
                    if ($args[1] -eq '-1' -and $args[2] -eq '--oneline') {
                        return "abc1234 Test commit message"
                    }
                }
            }
        } -ModuleName PowerShell-Toolkit
        
        Mock Read-Host { return "Test commit message" } -ModuleName PowerShell-Toolkit
        Mock Write-Host { } -ModuleName PowerShell-Toolkit
        Mock Write-Error { } -ModuleName PowerShell-Toolkit
        Mock Write-Warning { } -ModuleName PowerShell-Toolkit
        
        # Set successful exit code by default
        $global:LASTEXITCODE = 0
    }

    Context "Basic Commit Operations" {
        It "Should commit with provided message" {
            Git-Commit -Message "Test commit"
            
            Assert-MockCalled git -Times 1 -ParameterFilter { $args[0] -eq 'rev-parse' -and $args[1] -eq '--git-dir' } -ModuleName PowerShell-Toolkit
            Assert-MockCalled git -Times 1 -ParameterFilter { $args[0] -eq 'status' -and $args[1] -eq '--porcelain' } -ModuleName PowerShell-Toolkit
            Assert-MockCalled git -Times 1 -ParameterFilter { $args[0] -eq 'commit' -and $args[1] -eq '-m' -and $args[2] -eq 'Test commit' } -ModuleName PowerShell-Toolkit
        }

        It "Should stage all files when -All is specified" {
            Git-Commit -All -Message "Test commit"
            
            Assert-MockCalled git -Times 1 -ParameterFilter { $args[0] -eq 'add' -and $args[1] -eq '.' } -ModuleName PowerShell-Toolkit
        }

        It "Should prompt for message when none provided" {
            Git-Commit
            
            Assert-MockCalled Read-Host -Times 1 -ParameterFilter { $args[0] -like "*commit message*" } -ModuleName PowerShell-Toolkit
        }

        It "Should handle amend commits" {
            Git-Commit -Amend
            
            Assert-MockCalled git -Times 1 -ParameterFilter { 
                $args[0] -eq 'commit' -and $args[1] -eq '--amend' -and $args[2] -eq '--no-edit'
            } -ModuleName PowerShell-Toolkit
        }
    }

    Context "Conventional Commits" {
        It "Should create conventional commit with type only" {
            Git-Commit -Type feat -Message "add new feature"
            
            Assert-MockCalled git -Times 1 -ParameterFilter { 
                $args[0] -eq 'commit' -and $args[1] -eq '-m' -and $args[2] -eq 'feat: add new feature'
            } -ModuleName PowerShell-Toolkit
        }

        It "Should create conventional commit with type and scope" {
            Git-Commit -Type fix -Scope auth -Message "resolve login issue"
            
            Assert-MockCalled git -Times 1 -ParameterFilter { 
                $args[0] -eq 'commit' -and $args[1] -eq '-m' -and $args[2] -eq 'fix(auth): resolve login issue'
            } -ModuleName PowerShell-Toolkit
        }

        It "Should prompt for description when type provided but no message" {
            Git-Commit -Type feat -Scope ui
            
            Assert-MockCalled Read-Host -Times 1 -ParameterFilter { 
                $args[0] -like "*feat(ui)*" 
            } -ModuleName PowerShell-Toolkit
        }

        It "Should validate conventional commit types" {
            { Git-Commit -Type "invalid" -Message "test" } | Should -Throw
        }
    }

    Context "Dry Run Mode" {
        It "Should show what would be committed in dry run" {
            Git-Commit -Message "Test commit" -DryRun
            
            Assert-MockCalled git -Times 1 -ParameterFilter { $args[0] -eq 'status' -and $args[1] -eq '--short' } -ModuleName PowerShell-Toolkit
            # Should not actually commit
            Assert-MockCalled git -Times 0 -ParameterFilter { $args[0] -eq 'commit' -and $args[1] -eq '-m' } -ModuleName PowerShell-Toolkit
        }
    }

    Context "Error Handling" {
        It "Should handle non-git repository" {
            Mock git { throw "Not a git repository" } -ParameterFilter { $args[0] -eq 'rev-parse' } -ModuleName PowerShell-Toolkit
            Mock Write-Error { } -ModuleName PowerShell-Toolkit
            
            Git-Commit -Message "Test"
            
            Assert-MockCalled Write-Error -Times 1 -ParameterFilter { 
                $args[0] -like "*Not in a git repository*" 
            } -ModuleName PowerShell-Toolkit
        }

        It "Should handle no changes to commit" {
            Mock git { return "" } -ParameterFilter { $args[0] -eq 'status' -and $args[1] -eq '--porcelain' } -ModuleName PowerShell-Toolkit
            
            Git-Commit -Message "Test"
            
            Assert-MockCalled Write-Host -Times 1 -ParameterFilter { 
                $args[0] -like "*No changes to commit*" 
            } -ModuleName PowerShell-Toolkit
        }

        It "Should handle staging failures" {
            $global:LASTEXITCODE = 1
            Mock Write-Error { } -ModuleName PowerShell-Toolkit
            
            Git-Commit -All -Message "Test"
            
            Assert-MockCalled Write-Error -Times 1 -ParameterFilter { 
                $args[0] -like "*Failed to stage files*" 
            } -ModuleName PowerShell-Toolkit
        }

        It "Should handle commit failures" {
            Mock git { 
                if ($args[0] -eq 'commit') {
                    $global:LASTEXITCODE = 1
                    return "Commit failed"
                }
                return "Success"
            } -ModuleName PowerShell-Toolkit
            Mock Write-Error { } -ModuleName PowerShell-Toolkit
            
            Git-Commit -Message "Test"
            
            Assert-MockCalled Write-Error -Times 1 -ParameterFilter { 
                $args[0] -like "*Commit failed*" 
            } -ModuleName PowerShell-Toolkit
        }
    }

    Context "Message Validation" {
        It "Should warn about long commit messages" {
            $longMessage = "This is a very long commit message that exceeds the recommended 72 character limit for the first line"
            Mock Write-Warning { } -ModuleName PowerShell-Toolkit
            
            Git-Commit -Message $longMessage
            
            Assert-MockCalled Write-Warning -Times 1 -ParameterFilter { 
                $args[0] -like "*longer than 72 characters*" 
            } -ModuleName PowerShell-Toolkit
        }

        It "Should require message when not interactive or amending" {
            Mock Read-Host { return "" } -ModuleName PowerShell-Toolkit
            Mock Write-Error { } -ModuleName PowerShell-Toolkit
            
            Git-Commit
            
            Assert-MockCalled Write-Error -Times 1 -ParameterFilter { 
                $args[0] -like "*Commit message is required*" 
            } -ModuleName PowerShell-Toolkit
        }
    }

    Context "WhatIf Support" {
        It "Should support WhatIf for commit operations" {
            Git-Commit -Message "Test commit" -WhatIf
            
            # Should not actually call git commit
            Assert-MockCalled git -Times 0 -ParameterFilter { $args[0] -eq 'commit' } -ModuleName PowerShell-Toolkit
        }
    }

    Context "Interactive Mode" {
        It "Should use interactive editor when -Interactive is specified" {
            Git-Commit -Interactive
            
            Assert-MockCalled git -Times 1 -ParameterFilter { 
                $args[0] -eq 'commit' -and $args.Count -eq 1
            } -ModuleName PowerShell-Toolkit
        }
    }
}