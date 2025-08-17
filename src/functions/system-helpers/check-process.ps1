function Check-Process {
    <#
    .SYNOPSIS
        Checks if a process is running.
    
    .DESCRIPTION
        Verifies if a specified process is currently running on the system.
    
    .PARAMETER ProcessName
        The name of the process to check (without .exe extension).
    
    .PARAMETER Detailed
        Returns detailed process information instead of just true/false.
    
    .EXAMPLE
        Check-Process -ProcessName "notepad"
        Returns true if notepad is running, false otherwise.
    
    .EXAMPLE
        Check-Process -ProcessName "chrome" -Detailed
        Returns detailed information about all chrome processes.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]$ProcessName,
        
        [switch]$Detailed
    )
    
    try {
        $processes = Get-Process -Name $ProcessName -ErrorAction SilentlyContinue
        
        if ($Detailed) {
            return $processes | Select-Object Name, Id, CPU, WorkingSet, StartTime
        } else {
            return $null -ne $processes
        }
    }
    catch {
        if ($Detailed) {
            Write-Error "Failed to check process '$ProcessName': $_"
        } else {
            return $false
        }
    }
}