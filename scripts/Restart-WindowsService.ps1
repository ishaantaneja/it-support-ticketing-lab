# Requires PowerShell 5.1 or later. Restart and stop usually need elevation.
# Shows status for a Windows service, or starts, stops or restarts it.
# Use -WhatIf with Start, Stop or Restart to preview the change.

[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = "Medium")]
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$Name,

    [Parameter(Mandatory = $false, Position = 1)]
    [ValidateSet("Status", "Start", "Stop", "Restart")]
    [string]$Action = "Status"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$service = Get-Service -Name $Name -ErrorAction Stop

function Show-ServiceState {
    param($InputService)
    $fresh = Get-Service -Name $InputService.Name
    $cim = Get-CimInstance -ClassName Win32_Service -Filter "Name='$($InputService.Name)'" -ErrorAction SilentlyContinue
    [PSCustomObject]@{
        Name        = $fresh.Name
        DisplayName = $fresh.DisplayName
        Status      = [string]$fresh.Status
        StartType   = [string]$fresh.StartType
        StartName   = if ($cim) { $cim.StartName } else { "" }
        DependsOn   = $(if ($fresh.ServicesDependedOn) { ($fresh.ServicesDependedOn | ForEach-Object { $_.Name }) -join ", " } else { "" })
    }
}

$before = Show-ServiceState -InputService $service
Write-Host "Current state"
$before | Format-List

switch ($Action) {
    "Status" {
        break
    }
    "Start" {
        if ($PSCmdlet.ShouldProcess($service.Name, "Start service")) {
            Start-Service -Name $service.Name
        }
    }
    "Stop" {
        if ($PSCmdlet.ShouldProcess($service.Name, "Stop service")) {
            Stop-Service -Name $service.Name -Force
        }
    }
    "Restart" {
        if ($PSCmdlet.ShouldProcess($service.Name, "Restart service")) {
            Restart-Service -Name $service.Name -Force
        }
    }
}

if ($Action -ne "Status") {
    Start-Sleep -Seconds 2
    Write-Host "State after $Action"
    Show-ServiceState -InputService $service | Format-List
}
