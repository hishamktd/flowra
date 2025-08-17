function Get-DiskUsage {
    <#
    .SYNOPSIS
        Gets disk usage information for drives.
    
    .DESCRIPTION
        Retrieves disk space information including total size, used space, and free space.
    
    .PARAMETER Drive
        Specific drive letter to check. If not specified, checks all drives.
    
    .PARAMETER Format
        Output format: Table, List, or JSON.
    
    .EXAMPLE
        Get-DiskUsage
        Shows disk usage for all drives.
    
    .EXAMPLE
        Get-DiskUsage -Drive "C:" -Format JSON
        Shows disk usage for C: drive in JSON format.
    #>
    [CmdletBinding()]
    param(
        [string]$Drive,
        
        [ValidateSet("Table", "List", "JSON")]
        [string]$Format = "Table"
    )
    
    try {
        $drives = if ($Drive) {
            Get-WmiObject -Class Win32_LogicalDisk | Where-Object { $_.DeviceID -eq $Drive }
        } else {
            Get-WmiObject -Class Win32_LogicalDisk | Where-Object { $_.DriveType -eq 3 }
        }
        
        $diskInfo = $drives | ForEach-Object {
            [PSCustomObject]@{
                Drive = $_.DeviceID
                TotalSize = [math]::Round($_.Size / 1GB, 2)
                FreeSpace = [math]::Round($_.FreeSpace / 1GB, 2)
                UsedSpace = [math]::Round(($_.Size - $_.FreeSpace) / 1GB, 2)
                PercentFree = [math]::Round(($_.FreeSpace / $_.Size) * 100, 2)
            }
        }
        
        switch ($Format) {
            "JSON" { $diskInfo | ConvertTo-Json }
            "List" { $diskInfo | Format-List }
            default { $diskInfo | Format-Table -AutoSize }
        }
    }
    catch {
        Write-Error "Failed to get disk usage information: $_"
    }
}