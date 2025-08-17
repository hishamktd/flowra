BeforeAll {
    # Import the module
    Import-Module "$PSScriptRoot\..\..\PowerShell-Toolkit.psd1" -Force
}

Describe "Switch-Branch" {
    Context "When switching to existing branch" {
        BeforeAll {
            Mock git { return $null }
        }

        It "Should call git checkout with correct branch name" {
            Switch-Branch -BranchName "feature/test"
            Assert-MockCalled git -ParameterFilter { $args[0] -eq "checkout" -and $args[1] -eq "feature/test" }
        }
    }

    Context "When creating new branch" {
        BeforeAll {
            Mock git { return $null }
        }

        It "Should call git checkout with -b flag when Create is specified" {
            Switch-Branch -BranchName "feature/new" -Create
            Assert-MockCalled git -ParameterFilter { $args[0] -eq "checkout" -and $args[1] -eq "-b" -and $args[2] -eq "feature/new" }
        }
    }

    Context "When Git command fails" {
        BeforeAll {
            Mock git { throw "Branch not found" }
        }

        It "Should handle errors gracefully" {
            { Switch-Branch -BranchName "nonexistent" } | Should -Not -Throw
        }
    }
}