BeforeAll {
    # Import the module
    Import-Module "$PSScriptRoot\..\..\PowerShell-Toolkit.psd1" -Force
}

Describe "Delete-Branch" {
    Context "When deleting a local branch" {
        BeforeAll {
            Mock git { return $null }
        }

        It "Should call git branch -d for safe deletion" {
            Delete-Branch -BranchName "feature/test"
            Assert-MockCalled git -ParameterFilter { $args[0] -eq "branch" -and $args[1] -eq "-d" -and $args[2] -eq "feature/test" }
        }

        It "Should call git branch -D for force deletion" {
            Delete-Branch -BranchName "feature/test" -Force
            Assert-MockCalled git -ParameterFilter { $args[0] -eq "branch" -and $args[1] -eq "-D" -and $args[2] -eq "feature/test" }
        }
    }

    Context "When deleting remote branch" {
        BeforeAll {
            Mock git { return $null }
        }

        It "Should delete both local and remote when -Remote is specified" {
            Delete-Branch -BranchName "feature/test" -Remote
            Assert-MockCalled git -ParameterFilter { $args[0] -eq "branch" -and $args[1] -eq "-d" -and $args[2] -eq "feature/test" }
            Assert-MockCalled git -ParameterFilter { $args[0] -eq "push" -and $args[1] -eq "origin" -and $args[2] -eq "--delete" -and $args[3] -eq "feature/test" }
        }

        It "Should force delete both local and remote" {
            Delete-Branch -BranchName "feature/test" -Force -Remote
            Assert-MockCalled git -ParameterFilter { $args[0] -eq "branch" -and $args[1] -eq "-D" -and $args[2] -eq "feature/test" }
            Assert-MockCalled git -ParameterFilter { $args[0] -eq "push" -and $args[1] -eq "origin" -and $args[2] -eq "--delete" -and $args[3] -eq "feature/test" }
        }
    }

    Context "When Git command fails" {
        BeforeAll {
            Mock git { throw "Branch not found" }
        }

        It "Should handle errors gracefully" {
            { Delete-Branch -BranchName "nonexistent" } | Should -Not -Throw
        }
    }
}