BeforeAll {
    # Import the function
    . "$PSScriptRoot/../../src/functions/utility-helpers/Search-Content.ps1"
    
    # Create test directory structure
    $script:TestRoot = Join-Path $TestDrive "SearchContentTests"
    New-Item -Path $script:TestRoot -ItemType Directory -Force
    
    # Create test files and directories
    $testStructure = @{
        "testfile.txt" = "Test content"
        "TestFile.ps1" = "PowerShell script"
        "config.json" = '{"setting": "value"}'
        "settings.xml" = "<config></config>"
        "readme.md" = "# Documentation"
        "SubDir1" = @{
            "nested.txt" = "Nested file"
            "test_config.ini" = "[section]"
            "SubSubDir" = @{
                "deep.log" = "Deep nested file"
            }
        }
        "SubDir2" = @{
            "another.txt" = "Another file"
            "TestScript.ps1" = "Another PowerShell script"
        }
        "EmptyDir" = @{}
    }
    
    function New-TestStructure {
        param($Structure, $BasePath)
        
        foreach ($key in $Structure.Keys) {
            $itemPath = Join-Path $BasePath $key
            $value = $Structure[$key]
            
            if ($value -is [hashtable]) {
                # It's a directory
                New-Item -Path $itemPath -ItemType Directory -Force | Out-Null
                if ($value.Count -gt 0) {
                    New-TestStructure -Structure $value -BasePath $itemPath
                }
            } else {
                # It's a file
                New-Item -Path $itemPath -ItemType File -Force | Out-Null
                Set-Content -Path $itemPath -Value $value
            }
        }
    }
    
    New-TestStructure -Structure $testStructure -BasePath $script:TestRoot
}

Describe "Search-Content Function Tests" {
    
    Context "Basic Pattern Matching" {
        It "Should find files with simple pattern" {
            $results = Search-Content -Pattern "test" -Path $script:TestRoot
            $results | Should -Not -BeNullOrEmpty
            $results.Name | Should -Contain "testfile.txt"
        }
        
        It "Should be case-insensitive by default" {
            $results = Search-Content -Pattern "TEST" -Path $script:TestRoot
            $results | Should -Not -BeNullOrEmpty
            $results.Name | Should -Contain "testfile.txt"
            $results.Name | Should -Contain "TestFile.ps1"
        }
        
        It "Should respect case-sensitive flag" {
            $results = Search-Content -Pattern "TEST" -Path $script:TestRoot -CaseSensitive
            $results | Should -Not -BeNullOrEmpty
            $results.Name | Should -Not -Contain "testfile.txt"
            $results.Name | Should -Contain "TestFile.ps1"
        }
    }
    
    Context "Multiple Patterns" {
        It "Should find items matching any of multiple patterns" {
            $results = Search-Content -Pattern @("config", "settings") -Path $script:TestRoot
            $results | Should -Not -BeNullOrEmpty
            $results.Name | Should -Contain "config.json"
            $results.Name | Should -Contain "settings.xml"
        }
    }
    
    Context "Type Filtering" {
        It "Should find only files when Type is File" {
            $results = Search-Content -Pattern "Sub" -Path $script:TestRoot -Type File
            $results | Should -BeNullOrEmpty
        }
        
        It "Should find only directories when Type is Directory" {
            $results = Search-Content -Pattern "Sub" -Path $script:TestRoot -Type Directory
            $results | Should -Not -BeNullOrEmpty
            $results.Type | Should -Not -Contain "File"
            $results.Name | Should -Contain "SubDir1"
            $results.Name | Should -Contain "SubDir2"
        }
        
        It "Should find both files and directories when Type is Both" {
            $results = Search-Content -Pattern "test" -Path $script:TestRoot -Type Both -Recurse
            $results | Should -Not -BeNullOrEmpty
            $results.Type | Should -Contain "File"
        }
    }
    
    Context "Recursive Search" {
        It "Should not search recursively by default" {
            $results = Search-Content -Pattern "nested" -Path $script:TestRoot
            $results | Should -BeNullOrEmpty
        }
        
        It "Should search recursively when Recurse is specified" {
            $results = Search-Content -Pattern "nested" -Path $script:TestRoot -Recurse
            $results | Should -Not -BeNullOrEmpty
            $results.Name | Should -Contain "nested.txt"
        }
        
        It "Should respect MaxDepth parameter" {
            $results = Search-Content -Pattern "deep" -Path $script:TestRoot -Recurse -MaxDepth 1
            $results | Should -BeNullOrEmpty
            
            $results = Search-Content -Pattern "deep" -Path $script:TestRoot -Recurse -MaxDepth 2
            $results | Should -Not -BeNullOrEmpty
            $results.Name | Should -Contain "deep.log"
        }
    }
    
    Context "Regex Support" {
        It "Should support regex patterns" {
            $results = Search-Content -Pattern "\.ps1$" -Path $script:TestRoot -UseRegex -Recurse
            $results | Should -Not -BeNullOrEmpty
            $results.Name | Should -Contain "TestFile.ps1"
            $results.Name | Should -Contain "TestScript.ps1"
            $results.Name | Should -Not -Contain "testfile.txt"
        }
        
        It "Should handle invalid regex gracefully" {
            { Search-Content -Pattern "[invalid" -Path $script:TestRoot -UseRegex } | Should -Not -Throw
        }
    }
    
    Context "Full Word Matching" {
        It "Should match full words only when FullWord is specified" {
            # Create a test file with partial matches
            $testFile = Join-Path $script:TestRoot "testing.txt"
            New-Item -Path $testFile -ItemType File -Force | Out-Null
            
            $results = Search-Content -Pattern "test" -Path $script:TestRoot -FullWord
            $results.Name | Should -Contain "testfile.txt"
            $results.Name | Should -Not -Contain "testing.txt"
            
            Remove-Item -Path $testFile -Force
        }
    }
    
    Context "Include/Exclude Filters" {
        It "Should include only specified file types" {
            $results = Search-Content -Pattern "*" -Path $script:TestRoot -Include "*.ps1" -Recurse
            $results | Should -Not -BeNullOrEmpty
            $results.Name | Should -Contain "TestFile.ps1"
            $results.Name | Should -Contain "TestScript.ps1"
            $results.Name | Should -Not -Contain "testfile.txt"
        }
        
        It "Should exclude specified file types" {
            $results = Search-Content -Pattern "test" -Path $script:TestRoot -Exclude "*.ps1" -Recurse
            $results | Should -Not -BeNullOrEmpty
            $results.Name | Should -Contain "testfile.txt"
            $results.Name | Should -Contain "test_config.ini"
            $results.Name | Should -Not -Contain "TestFile.ps1"
        }
        
        It "Should handle multiple include patterns" {
            $results = Search-Content -Pattern "*" -Path $script:TestRoot -Include @("*.ps1", "*.json") -Recurse
            $results | Should -Not -BeNullOrEmpty
            $results.Name | Should -Contain "TestFile.ps1"
            $results.Name | Should -Contain "config.json"
            $results.Name | Should -Not -Contain "testfile.txt"
        }
    }
    
    Context "Output Format" {
        It "Should return objects with expected properties" {
            $results = Search-Content -Pattern "test" -Path $script:TestRoot
            $results | Should -Not -BeNullOrEmpty
            
            $result = $results[0]
            $result.PSObject.Properties.Name | Should -Contain "Name"
            $result.PSObject.Properties.Name | Should -Contain "FullName"
            $result.PSObject.Properties.Name | Should -Contain "Type"
            $result.PSObject.Properties.Name | Should -Contain "Size"
            $result.PSObject.Properties.Name | Should -Contain "LastWriteTime"
            $result.PSObject.Properties.Name | Should -Contain "RelativePath"
        }
        
        It "Should set Size to null for directories" {
            $results = Search-Content -Pattern "SubDir" -Path $script:TestRoot -Type Directory
            $results | Should -Not -BeNullOrEmpty
            $results[0].Size | Should -BeNullOrEmpty
            $results[0].Type | Should -Be "Directory"
        }
        
        It "Should set Size for files" {
            $results = Search-Content -Pattern "testfile" -Path $script:TestRoot -Type File
            $results | Should -Not -BeNullOrEmpty
            $results[0].Size | Should -Not -BeNullOrEmpty
            $results[0].Type | Should -Be "File"
        }
    }
    
    Context "Error Handling" {
        It "Should handle invalid path gracefully" {
            { Search-Content -Pattern "test" -Path "C:\NonExistentPath\Invalid" } | Should -Throw
        }
        
        It "Should handle permission errors gracefully" {
            # This test might not work on all systems, so we'll make it conditional
            if ($IsWindows) {
                Mock Get-ChildItem { throw "Access denied" } -ParameterFilter { $Path -eq $script:TestRoot }
                { Search-Content -Pattern "test" -Path $script:TestRoot } | Should -Not -Throw
            }
        }
    }
    
    Context "Edge Cases" {
        It "Should handle empty pattern array" {
            $results = Search-Content -Pattern @() -Path $script:TestRoot
            $results | Should -BeNullOrEmpty
        }
        
        It "Should handle special characters in patterns" {
            $specialFile = Join-Path $script:TestRoot "file[special].txt"
            New-Item -Path $specialFile -ItemType File -Force | Out-Null
            
            $results = Search-Content -Pattern "file[special]" -Path $script:TestRoot
            $results | Should -Not -BeNullOrEmpty
            $results.Name | Should -Contain "file[special].txt"
            
            Remove-Item -Path $specialFile -Force
        }
        
        It "Should handle Unicode characters" {
            $unicodeFile = Join-Path $script:TestRoot "файл.txt"
            New-Item -Path $unicodeFile -ItemType File -Force | Out-Null
            
            $results = Search-Content -Pattern "файл" -Path $script:TestRoot
            $results | Should -Not -BeNullOrEmpty
            $results.Name | Should -Contain "файл.txt"
            
            Remove-Item -Path $unicodeFile -Force
        }
    }
}

AfterAll {
    # Clean up test directory
    if (Test-Path $script:TestRoot) {
        Remove-Item -Path $script:TestRoot -Recurse -Force
    }
}