# Requires PowerShell 5.1 or later. Must run elevated.
# Tests the domain secure channel and optionally repairs it.
# Repair credentials: LAB_DOMAIN_USER and LAB_DOMAIN_PASSWORD, or a prompt.
# Credentials are never written to disk or to standard output.

[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = "Medium")]
param(
    [Parameter(Mandatory = $false)]
    [switch]$Repair
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Test-IsAdministrator {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Get-LabCredential {
    $user = [Environment]::GetEnvironmentVariable("LAB_DOMAIN_USER")
    $pass = [Environment]::GetEnvironmentVariable("LAB_DOMAIN_PASSWORD")
    if (-not [string]::IsNullOrWhiteSpace($user) -and -not [string]::IsNullOrWhiteSpace($pass)) {
        $secure = ConvertTo-SecureString -String $pass -AsPlainText -Force
        return New-Object System.Management.Automation.PSCredential ($user, $secure)
    }
    return Get-Credential -Message "Domain account used to repair the secure channel"
}

if (-not (Test-IsAdministrator)) {
    throw "Run this script in an elevated session."
}

$cs = Get-CimInstance -ClassName Win32_ComputerSystem
if (-not $cs.PartOfDomain) {
    throw "This computer is not domain-joined."
}

$healthy = Test-ComputerSecureChannel
Write-Host "Test-ComputerSecureChannel: $healthy"
if ($healthy -and -not $Repair) {
    return
}

if (-not $Repair) {
    Write-Host "Pass -Repair to reset the secure channel. A domain credential is required."
    return
}

$credential = Get-LabCredential
if ($PSCmdlet.ShouldProcess($env:COMPUTERNAME, "Repair secure channel to $($cs.Domain)")) {
    $repaired = Test-ComputerSecureChannel -Repair -Credential $credential
    Write-Host "Test-ComputerSecureChannel -Repair: $repaired"
}
