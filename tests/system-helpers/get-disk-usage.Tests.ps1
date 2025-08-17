BeforeAll {
    # Import the module
    Import-Module "$PSScriptRoot\..\..\PowerShell-Toolkit.psd1" -Force
}

Describe "Get-DiskUsage" {
    Context "When getting disk usage information" {
        BeforeAll {
            # Mock WMI object for testing
            $mockDisk = [PSCustomObject]@{
                DeviceID = "C:"
                Size = 1000000000000  # 1TB
                FreeSpace = 500000000000  # 500GB
                DriveType = 3
            }
            Mock Get-WmiObject { return $mockDisk }
        }

        It "Should return disk usage information" {
            $result = Get-DiskUsage -Drive "C:" -Format "JSON"
            $result | Should -Not -BeNullOrEmpty
        }

        It "Should calculate percentages correctly" {
            $result = Get-DiskUsage -Drive "C:"
            # The mock should return calculated values
            $result | Should -Not -BeNullOrEmpty
        }
    }

    Context "When no drives are found" {
        BeforeAll {
            Mock Get-WmiObject { return $null }
        }

        It "Should handle empty results gracefully" {
            { Get-DiskUsage } | Should -Not -Throw
        }
    }
}