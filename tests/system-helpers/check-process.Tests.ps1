BeforeAll {
    # Import the module
    Import-Module "$PSScriptRoot\..\..\PowerShell-Toolkit.psd1" -Force
}

Describe "Check-Process" {
    Context "When process exists" {
        BeforeAll {
            $mockProcess = [PSCustomObject]@{
                Name = "notepad"
                Id = 1234
                CPU = 2.5
                WorkingSet = 67108864
                StartTime = Get-Date
            }
            Mock Get-Process { return $mockProcess }
        }

        It "Should return true when process is running" {
            $result = Check-Process -ProcessName "notepad"
            $result | Should -Be $true
        }

        It "Should return detailed information when -Detailed is specified" {
            $result = Check-Process -ProcessName "notepad" -Detailed
            $result.Name | Should -Be "notepad"
            $result.Id | Should -Be 1234
        }
    }

    Context "When process does not exist" {
        BeforeAll {
            Mock Get-Process { throw "Process not found" }
        }

        It "Should return false when process is not running" {
            $result = Check-Process -ProcessName "nonexistent"
            $result | Should -Be $false
        }

        It "Should return null when process is not running and -Detailed is specified" {
            $result = Check-Process -ProcessName "nonexistent" -Detailed
            $result | Should -BeNullOrEmpty
        }
    }

    Context "When multiple processes exist" {
        BeforeAll {
            $mockProcesses = @(
                [PSCustomObject]@{ Name = "chrome"; Id = 1234; CPU = 2.5; WorkingSet = 67108864; StartTime = Get-Date },
                [PSCustomObject]@{ Name = "chrome"; Id = 5678; CPU = 1.2; WorkingSet = 45678912; StartTime = Get-Date }
            )
            Mock Get-Process { return $mockProcesses }
        }

        It "Should return true when any instance is running" {
            $result = Check-Process -ProcessName "chrome"
            $result | Should -Be $true
        }

        It "Should return all instances when -Detailed is specified" {
            $result = Check-Process -ProcessName "chrome" -Detailed
            $result.Count | Should -Be 2
            $result[0].Id | Should -Be 1234
            $result[1].Id | Should -Be 5678
        }
    }
}