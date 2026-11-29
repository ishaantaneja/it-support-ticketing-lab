# Requires PowerShell 5.1 or later.
# First-line network diagnostics: address configuration, ping, DNS
# resolution and an optional TCP port check. Use -Wireless for WLAN status.
# This script does not print Wi-Fi keys or credentials.

[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [string]$Target = "1.1.1.1",

    [Parameter(Mandatory = $false)]
    [string]$DnsName,

    [Parameter(Mandatory = $false)]
    [int]$Port,

    [Parameter(Mandatory = $false)]
    [switch]$Wireless
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Continue"

Write-Host "===== Adapter and IP configuration ====="
$netCmd = Get-Command Get-NetIPConfiguration -ErrorAction SilentlyContinue
if ($netCmd) {
    Get-NetIPConfiguration | Format-List
}
else {
    cmd.exe /c "ipconfig /all"
}

Write-Host "===== ipconfig /all ====="
cmd.exe /c "ipconfig /all"

$gatewayAddresses = @()
$cfgCmd = Get-Command Get-NetRoute -ErrorAction SilentlyContinue
if ($cfgCmd) {
    $gatewayAddresses = Get-NetRoute -DestinationPrefix "0.0.0.0/0" -ErrorAction SilentlyContinue |
        Select-Object -ExpandProperty NextHop -Unique
}
if ($gatewayAddresses) {
    Write-Host "===== Ping default gateway ====="
    foreach ($gw in $gatewayAddresses) {
        Write-Host "Gateway $gw"
        Test-Connection -ComputerName $gw -Count 2 -ErrorAction SilentlyContinue
    }
}

Write-Host "===== Ping $Target ====="
Test-Connection -ComputerName $Target -Count 4 -ErrorAction SilentlyContinue

$resolveNames = @()
if ($DnsName) {
    $resolveNames += $DnsName
}
if ($Target -notmatch '^\d+\.\d+\.\d+\.\d+$') {
    $resolveNames += $Target
}
$resolveNames = $resolveNames | Select-Object -Unique

if ($resolveNames) {
    Write-Host "===== DNS resolution ====="
    foreach ($name in $resolveNames) {
        $resolveCmd = Get-Command Resolve-DnsName -ErrorAction SilentlyContinue
        if ($resolveCmd) {
            Resolve-DnsName -Name $name -ErrorAction SilentlyContinue
        }
        else {
            cmd.exe /c "nslookup $name"
        }
    }
}

if ($PSBoundParameters.ContainsKey("Port")) {
    Write-Host "===== Test-NetConnection $Target port $Port ====="
    $tnc = Get-Command Test-NetConnection -ErrorAction SilentlyContinue
    if ($tnc) {
        Test-NetConnection -ComputerName $Target -Port $Port
    }
    else {
        Write-Host "Test-NetConnection is not available. Trying a TCP connect."
        $client = New-Object System.Net.Sockets.TcpClient
        try {
            $iar = $client.BeginConnect($Target, $Port, $null, $null)
            $ok = $iar.AsyncWaitHandle.WaitOne(4000, $false)
            if ($ok -and $client.Connected) {
                Write-Host "TCP port $Port on $Target is open."
            }
            else {
                Write-Host "TCP port $Port on $Target timed out or refused."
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

if ($Wireless) {
    Write-Host "===== Wireless adapters ====="
    $adapterCmd = Get-Command Get-NetAdapter -ErrorAction SilentlyContinue
    if ($adapterCmd) {
        Get-NetAdapter | Where-Object {
            $_.MediaType -like "*802.11*" -or $_.Name -like "*Wi-Fi*" -or $_.Name -like "*Wireless*"
        } | Format-Table Name, Status, MacAddress, LinkSpeed -AutoSize
    }
    Write-Host "===== netsh wlan show interfaces ====="
    cmd.exe /c "netsh wlan show interfaces"
    Write-Host "===== netsh wlan show profiles (names only) ====="
    cmd.exe /c "netsh wlan show profiles"
}
