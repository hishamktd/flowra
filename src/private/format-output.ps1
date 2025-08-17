# Private helper function for formatting output
# This function is not exported and is used internally by other functions

function Format-Output {
    <#
    .SYNOPSIS
        Formats output for consistent display across module functions.
    
    .DESCRIPTION
        Internal helper function that provides consistent formatting for module output.
    
    .PARAMETER Data
        The data to format.
    
    .PARAMETER Format
        The output format (Table, List, JSON, or Custom).
    
    .PARAMETER Title
        Optional title to display above the output.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        $Data,
        
        [ValidateSet("Table", "List", "JSON", "Custom")]
        [string]$Format = "Table",
        
        [string]$Title
    )
    
    if ($Title) {
        Write-Host $Title -ForegroundColor Cyan
        Write-Host ("-" * $Title.Length) -ForegroundColor Cyan
    }
    
    switch ($Format) {
        "JSON" { 
            $Data | ConvertTo-Json -Depth 3
        }
        "List" { 
            $Data | Format-List
        }
        "Custom" {
            # Custom formatting logic can be added here
            $Data
        }
        default { 
            $Data | Format-Table -AutoSize
        }
    }
}

function Write-ModuleMessage {
    <#
    .SYNOPSIS
        Writes standardized messages for the module.
    
    .DESCRIPTION
        Internal helper function for consistent message formatting.
    
    .PARAMETER Message
        The message to display.
    
    .PARAMETER Type
        The message type (Info, Warning, Error, Success).
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]$Message,
        
        [ValidateSet("Info", "Warning", "Error", "Success")]
        [string]$Type = "Info"
    )
    
    $color = switch ($Type) {
        "Info" { "White" }
        "Warning" { "Yellow" }
        "Error" { "Red" }
        "Success" { "Green" }
    }
    
    Write-Host "[$Type] $Message" -ForegroundColor $color
}