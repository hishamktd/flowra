# System Helpers Usage Guide

This document provides detailed usage examples for all System helper functions in the PowerShell Toolkit.

## Get-DiskUsage

Gets disk usage information for drives including total size, used space, and free space.

### Syntax
```powershell
Get-DiskUsage [-Drive <String>] [-Format <String>]
```

### Parameters
- **Drive** (String, Optional): Specific drive letter to check (e.g., "C:")
- **Format** (String, Optional): Output format - "Table", "List", or "JSON" (default: "Table")

### Examples

#### Get Usage for All Drives
```powershell
Get-DiskUsage
```
Output:
```
Drive TotalSize FreeSpace UsedSpace PercentFree
----- --------- --------- --------- -----------
C:        465.76    123.45    342.31       26.51
D:       1000.00    750.25    249.75       75.03
```

#### Get Usage for Specific Drive
```powershell
Get-DiskUsage -Drive "C:"
```
Output:
```
Drive TotalSize FreeSpace UsedSpace PercentFree
----- --------- --------- --------- -----------
C:        465.76    123.45    342.31       26.51
```

#### Get Usage in JSON Format
```powershell
Get-DiskUsage -Drive "C:" -Format JSON
```
Output:
```json
{
    "Drive": "C:",
    "TotalSize": 465.76,
    "FreeSpace": 123.45,
    "UsedSpace": 342.31,
    "PercentFree": 26.51
}
```

#### Get Usage in List Format
```powershell
Get-DiskUsage -Format List
```
Output:
```
Drive       : C:
TotalSize   : 465.76
FreeSpace   : 123.45
UsedSpace   : 342.31
PercentFree : 26.51

Drive       : D:
TotalSize   : 1000.00
FreeSpace   : 750.25
UsedSpace   : 249.75
PercentFree : 75.03
```

---

## Check-Process

Checks if a process is running and optionally returns detailed process information.

### Syntax
```powershell
Check-Process -ProcessName <String> [-Detailed]
```

### Parameters
- **ProcessName** (String, Mandatory): The name of the process to check (without .exe extension)
- **Detailed** (Switch): Returns detailed process information instead of just true/false

### Examples

#### Simple Process Check
```powershell
Check-Process -ProcessName "notepad"
# Output: True (if running) or False (if not running)
```

#### Check Multiple Instances
```powershell
Check-Process -ProcessName "chrome"
# Output: True (if any Chrome process is running)
```

#### Get Detailed Process Information
```powershell
Check-Process -ProcessName "powershell" -Detailed
```
Output:
```
Name       Id  CPU WorkingSet           StartTime
----       --  --- ----------           ---------
powershell 1234 2.5 67108864   12/15/2023 10:30:15 AM
powershell 5678 1.2 45678912   12/15/2023 11:45:22 AM
```

#### Check Non-Existent Process
```powershell
Check-Process -ProcessName "nonexistent"
# Output: False
```

#### Detailed Check for Non-Existent Process
```powershell
Check-Process -ProcessName "nonexistent" -Detailed
# Output: (empty/null result)
```

---

## Practical Use Cases

### Disk Space Monitoring
```powershell
# Check if any drive is running low on space
Get-DiskUsage | Where-Object { $_.PercentFree -lt 20 }

# Monitor specific drive and alert if low
$diskInfo = Get-DiskUsage -Drive "C:"
if ($diskInfo.PercentFree -lt 15) {
    Write-Warning "Drive C: is running low on space: $($diskInfo.PercentFree)% free"
}
```

### Process Management
```powershell
# Check if a service is running before starting dependent processes
if (Check-Process -ProcessName "mysql") {
    Write-Host "Database is running, starting application..."
    # Start your application
} else {
    Write-Warning "Database is not running. Please start MySQL first."
}

# Get detailed info about resource-intensive processes
Check-Process -ProcessName "chrome" -Detailed | 
    Sort-Object CPU -Descending | 
    Select-Object -First 5
```

### System Health Checks
```powershell
# Combined system health check
function Get-SystemHealth {
    Write-Host "=== System Health Check ===" -ForegroundColor Green
    
    # Check disk space
    Write-Host "`nDisk Usage:" -ForegroundColor Yellow
    Get-DiskUsage | Where-Object { $_.PercentFree -lt 20 } | 
        ForEach-Object { 
            Write-Warning "Drive $($_.Drive) is low on space: $($_.PercentFree)% free" 
        }
    
    # Check critical processes
    $criticalProcesses = @("explorer", "winlogon", "csrss")
    Write-Host "`nCritical Processes:" -ForegroundColor Yellow
    foreach ($process in $criticalProcesses) {
        $isRunning = Check-Process -ProcessName $process
        $status = if ($isRunning) { "✓ Running" } else { "✗ Not Running" }
        $color = if ($isRunning) { "Green" } else { "Red" }
        Write-Host "$process`: $status" -ForegroundColor $color
    }
}

# Run the health check
Get-SystemHealth
```

---

## Error Handling

Both functions include comprehensive error handling:

```powershell
# If WMI is not available or drive doesn't exist
Get-DiskUsage -Drive "Z:"
# Output: Appropriate error message

# If process name is invalid
Check-Process -ProcessName ""
# Output: Parameter validation error
```

---

## Performance Considerations

### Get-DiskUsage
- Uses WMI (Windows Management Instrumentation) for accurate disk information
- Filters to only show fixed drives (DriveType = 3) by default
- Calculations are performed in memory for better performance

### Check-Process
- Uses `Get-Process` cmdlet for efficient process enumeration
- Includes error suppression for non-existent processes
- Detailed mode provides additional resource usage information

---

## Cross-Platform Notes

### Get-DiskUsage
- Currently optimized for Windows using WMI
- For Linux/macOS compatibility, consider using `Get-PSDrive` alternative

### Check-Process
- Fully cross-platform compatible
- Works identically on Windows, Linux, and macOS with PowerShell 7+

---

## Best Practices

1. **Regular Monitoring**: Set up scheduled tasks to monitor disk space
2. **Process Validation**: Always check critical processes before performing operations
3. **Error Handling**: Wrap calls in try-catch blocks for production scripts
4. **Resource Awareness**: Use detailed process information to identify resource hogs
5. **Automation**: Combine these functions in larger system management scripts