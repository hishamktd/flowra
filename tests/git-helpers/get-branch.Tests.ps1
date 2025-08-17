BeforeAll {
    # Import the module
    Import-Module "$PSScriptRoot\..\..\PowerShell-Toolkit.psd1" -Force
}

Describe "Get-Branch" {
    Context "When in a Git repository" {
        BeforeAll {
            # Mock Git commands for testing
            Mock git { 
                if ($args[0] -eq "branch" -and $args[1] -eq "--show-current") {
                    return "main"
                }
                if ($args[0] -eq "branch" -and $args[1] -eq "--format=%(refname:short)") {
                    return @("main", "feature/test", "develop")
                }
            }
        }

        It "Should return current branch name" {
            $result = Get-Branch
            $result | Should -Be "main"
        }

        It "Should return all branches when -All is specified" {
            $result = Get-Branch -All
            $result | Should -Contain "main"
            $result | Should -Contain "feature/test"
            $result | Should -Contain "develop"
        }
    }

    Context "When not in a Git repository" {
        BeforeAll {
            Mock git { throw "Not a git repository" }
        }

        It "Should handle errors gracefully" {
            { Get-Branch } | Should -Not -Throw
        }
    }
}