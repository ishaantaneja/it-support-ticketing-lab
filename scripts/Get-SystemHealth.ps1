# Requires PowerShell 5.1 or later.
# Collects OS, domain, uptime, CPU, memory, disk and core service status
# from the local Windows PC. Optional -OutputPath writes a UTF-8 report.

[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [string]$OutputPath
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Get-PendingRebootInfo {
    $hints = New-Object System.Collections.Generic.List[string]
    $paths = @(
        "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending",
        "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired"
    )
    foreach ($path in $paths) {
        if (Test-Path -Path $path) {
            $hints.Add($path)
        }
    }
    $session = Get-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager" -Name PendingFileRenameOperations -ErrorAction SilentlyContinue
    if ($session -and $session.PendingFileRenameOperations) {
        $hints.Add("PendingFileRenameOperations")
    }
    return [PSCustomObject]@{
        PendingReboot = ($hints.Count -gt 0)
        Hints         = ($hints -join "; ")
    }
}

$os = Get-CimInstance -ClassName Win32_OperatingSystem
$cs = Get-CimInstance -ClassName Win32_ComputerSystem
$cpu = Get-CimInstance -ClassName Win32_Processor | Select-Object -First 1
$reboot = Get-PendingRebootInfo
$boot = $os.LastBootUpTime
$uptime = (Get-Date) - $boot

$disks = Get-CimInstance -ClassName Win32_LogicalDisk -Filter "DriveType=3" | ForEach-Object {
    $size = [double]$_.Size
    $free = [double]$_.FreeSpace
    $pct = 0
    if ($size -gt 0) {
        $pct = [math]::Round(($free / $size) * 100, 1)
    }
    [PSCustomObject]@{
        DeviceID      = $_.DeviceID
        FileSystem    = $_.FileSystem
        SizeGB        = [math]::Round($size / 1GB, 2)
        FreeGB        = [math]::Round($free / 1GB, 2)
        FreePercent   = $pct
    }
}

$serviceNames = @(
    "Dhcp",
    "Dnscache",
    "EventLog",
    "LanmanWorkstation",
    "RpcSs",
    "Winmgmt",
    "wuauserv"
)
$services = foreach ($name in $serviceNames) {
    $svc = Get-Service -Name $name -ErrorAction SilentlyContinue
    if ($svc) {
        [PSCustomObject]@{
            Name    = $svc.Name
            Status  = [string]$svc.Status
            StartType = [string]$svc.StartType
        }
    }
    else {
        [PSCustomObject]@{
            Name      = $name
            Status    = "Not found"
            StartType = ""
        }
    }
}

$usedMb = [math]::Round(($os.TotalVisibleMemorySize - $os.FreePhysicalMemory) / 1KB, 1)
$report = [PSCustomObject]@{
    ComputerName    = $cs.Name
    DomainOrWorkgroup = if ($cs.PartOfDomain) { $cs.Domain } else { $cs.Workgroup }
    PartOfDomain    = [bool]$cs.PartOfDomain
    OperatingSystem = $os.Caption
    Version         = $os.Version
    BuildNumber     = $os.BuildNumber
    Architecture    = $os.OSArchitecture
    LastBootUpTime  = $boot
    Uptime          = ("{0}d {1}h {2}m" -f $uptime.Days, $uptime.Hours, $uptime.Minutes)
    PendingReboot   = $reboot.PendingReboot
    RebootHints     = $reboot.Hints
    Processor       = $cpu.Name
    CPULoadPercent  = $cpu.LoadPercentage
    MemoryTotalMB   = [math]::Round($os.TotalVisibleMemorySize / 1KB, 1)
    MemoryUsedMB    = $usedMb
    MemoryFreeMB    = [math]::Round($os.FreePhysicalMemory / 1KB, 1)
    Disks           = $disks
    Services        = $services
    CollectedAt     = Get-Date
}

$report | Format-List
Write-Host "Disks"
$disks | Format-Table -AutoSize
Write-Host "Services"
$services | Format-Table -AutoSize

if ($OutputPath) {
    $directory = Split-Path -Path $OutputPath -Parent
    if ($directory -and -not (Test-Path -Path $directory)) {
        New-Item -ItemType Directory -Path $directory | Out-Null
    }
    $report | Format-List | Out-String | Set-Content -Path $OutputPath -Encoding UTF8
    $disks | Format-Table -AutoSize | Out-String | Add-Content -Path $OutputPath -Encoding UTF8
    $services | Format-Table -AutoSize | Out-String | Add-Content -Path $OutputPath -Encoding UTF8
    Write-Host "Wrote $OutputPath"
}
