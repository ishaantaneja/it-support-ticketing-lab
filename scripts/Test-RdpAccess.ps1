# Requires PowerShell 5.1 or later. -Enable requires elevation.
# Reports whether Remote Desktop is allowed on the local PC, and optionally
# tests TCP 3389 on a remote host. -Enable allows RDP and opens the
# Remote Desktop firewall group on this lab PC.

[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = "Medium")]
param(
    [Parameter(Mandatory = $false)]
    [string]$ComputerName,

    [Parameter(Mandatory = $false)]
    [switch]$Enable
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Continue"

function Test-IsAdministrator {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

$regPath = "HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server"
$deny = $null
if (Test-Path -Path $regPath) {
    $deny = (Get-ItemProperty -Path $regPath -Name fDenyTSConnections -ErrorAction SilentlyContinue).fDenyTSConnections
}

$term = Get-Service -Name TermService -ErrorAction SilentlyContinue
$firewall = $null
if (Get-Command Get-NetFirewallRule -ErrorAction SilentlyContinue) {
    $firewall = Get-NetFirewallRule -DisplayGroup "Remote Desktop" -ErrorAction SilentlyContinue |
        Select-Object Name, DisplayName, Enabled, Direction, Action
}

[PSCustomObject]@{
    ComputerName         = $env:COMPUTERNAME
    FDenyTSConnections   = $deny
    RdpAllowed           = ($deny -eq 0)
    TermServiceStatus    = if ($term) { [string]$term.Status } else { "Not found" }
    TermServiceStartType = if ($term) { [string]$term.StartType } else { "" }
} | Format-List

if ($firewall) {
    Write-Host "===== Remote Desktop firewall rules ====="
    $firewall | Format-Table -AutoSize
}

if ($Enable) {
    if (-not (Test-IsAdministrator)) {
        throw "Run with -Enable in an elevated session."
    }
    if ($PSCmdlet.ShouldProcess($env:COMPUTERNAME, "Allow Remote Desktop and enable firewall rules")) {
        Set-ItemProperty -Path $regPath -Name fDenyTSConnections -Value 0
        if (Get-Command Enable-NetFirewallRule -ErrorAction SilentlyContinue) {
            Enable-NetFirewallRule -DisplayGroup "Remote Desktop"
        }
        $termService = Get-Service -Name TermService -ErrorAction SilentlyContinue
        if ($termService -and $termService.Status -ne "Running") {
            Start-Service -Name TermService
        }
        Write-Host "Remote Desktop is allowed on this PC."
    }
}

if ($ComputerName) {
    Write-Host "===== TCP 3389 on $ComputerName ====="
    if (Get-Command Test-NetConnection -ErrorAction SilentlyContinue) {
        Test-NetConnection -ComputerName $ComputerName -Port 3389
    }
    else {
        $client = New-Object System.Net.Sockets.TcpClient
        try {
            $iar = $client.BeginConnect($ComputerName, 3389, $null, $null)
            $ok = $iar.AsyncWaitHandle.WaitOne(4000, $false)
            if ($ok -and $client.Connected) {
                Write-Host "TCP 3389 on $ComputerName is open."
            }
            else {
                Write-Host "TCP 3389 on $ComputerName timed out or refused."
            }
        }
        catch {
            Write-Host "TCP connect failed: $($_.Exception.Message)"
        }
        finally {
            $client.Close()
        }
    }
}
