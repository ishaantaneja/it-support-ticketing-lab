# Requires PowerShell 5.1 or later.
# Inventory of local disks, partitions and volumes. This script is read-only
# and does not shrink, format or delete volumes.

[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [string]$OutputPath
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Continue"

$storage = $null
if (Get-Command Get-Disk -ErrorAction SilentlyContinue) {
    $storage = [PSCustomObject]@{
        Disks      = Get-Disk | Select-Object Number, FriendlyName, SerialNumber, BusType, PartitionStyle, HealthStatus, OperationalStatus, @{Name = "SizeGB"; Expression = { [math]::Round($_.Size / 1GB, 2) }}
        Partitions = Get-Partition | Select-Object DiskNumber, PartitionNumber, DriveLetter, Type, @{Name = "SizeGB"; Expression = { [math]::Round($_.Size / 1GB, 2) }}
        Volumes    = Get-Volume | Select-Object DriveLetter, FileSystemLabel, FileSystem, HealthStatus, @{Name = "SizeGB"; Expression = { [math]::Round($_.Size / 1GB, 2) }}, @{Name = "FreeGB"; Expression = { [math]::Round($_.SizeRemaining / 1GB, 2) }}
    }
    Write-Host "===== Disks ====="
    $storage.Disks | Format-Table -AutoSize
    Write-Host "===== Partitions ====="
    $storage.Partitions | Format-Table -AutoSize
    Write-Host "===== Volumes ====="
    $storage.Volumes | Format-Table -AutoSize
}
else {
    Write-Host "===== Disk drives ====="
    Get-CimInstance -ClassName Win32_DiskDrive | Select-Object Index, Model, InterfaceType, SerialNumber, Status, @{Name = "SizeGB"; Expression = { [math]::Round($_.Size / 1GB, 2) }} | Format-Table -AutoSize
    Write-Host "===== Logical disks ====="
    Get-CimInstance -ClassName Win32_LogicalDisk -Filter "DriveType=3" | Select-Object DeviceID, FileSystem, VolumeName, @{Name = "SizeGB"; Expression = { [math]::Round($_.Size / 1GB, 2) }}, @{Name = "FreeGB"; Expression = { [math]::Round($_.FreeSpace / 1GB, 2) }} | Format-Table -AutoSize
}

if ($OutputPath) {
    $directory = Split-Path -Path $OutputPath -Parent
    if ($directory -and -not (Test-Path -Path $directory)) {
        New-Item -ItemType Directory -Path $directory | Out-Null
    }
    if ($storage) {
        $storage.Disks | Format-Table -AutoSize | Out-String | Set-Content -Path $OutputPath -Encoding UTF8
        $storage.Partitions | Format-Table -AutoSize | Out-String | Add-Content -Path $OutputPath -Encoding UTF8
        $storage.Volumes | Format-Table -AutoSize | Out-String | Add-Content -Path $OutputPath -Encoding UTF8
    }
    Write-Host "Wrote $OutputPath"
}
