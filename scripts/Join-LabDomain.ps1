# Requires PowerShell 5.1 or later. Must run elevated.
# Joins this computer to the lab Active Directory domain.
# Domain: -DomainName or the LAB_DOMAIN environment variable.
# Credentials: LAB_DOMAIN_USER and LAB_DOMAIN_PASSWORD, or a prompt.
# Credentials are never written to disk or to standard output.

[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = "High")]
param(
    [Parameter(Mandatory = $false)]
    [string]$DomainName = $env:LAB_DOMAIN,

    [Parameter(Mandatory = $false)]
    [string]$OrganizationalUnit,

    [Parameter(Mandatory = $false)]
    [switch]$Restart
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
    return Get-Credential -Message "Domain account used to join this computer"
}

if (-not (Test-IsAdministrator)) {
    throw "Run this script in an elevated session."
}
if ([string]::IsNullOrWhiteSpace($DomainName)) {
    throw "Provide -DomainName or set the LAB_DOMAIN environment variable."
}

$cs = Get-CimInstance -ClassName Win32_ComputerSystem
if ($cs.PartOfDomain -and $cs.Domain -ieq $DomainName) {
    Write-Host "Already joined to $DomainName."
    return
}

$credential = Get-LabCredential
$params = @{
    DomainName = $DomainName
    Credential = $credential
    Force      = $true
    PassThru   = $true
}
if ($OrganizationalUnit) {
    $params["OUPath"] = $OrganizationalUnit
}
if ($Restart) {
    $params["Restart"] = $true
}

if ($PSCmdlet.ShouldProcess($env:COMPUTERNAME, "Join domain $DomainName")) {
    $result = Add-Computer @params
    $result
}
