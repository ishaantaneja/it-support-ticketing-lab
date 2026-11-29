# Requires PowerShell 5.1 or later. Must run elevated.
# Removes this computer from the lab domain and joins a workgroup.
# Credentials: LAB_DOMAIN_USER and LAB_DOMAIN_PASSWORD, or a prompt.
# Credentials are never written to disk or to standard output.

[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = "High")]
param(
    [Parameter(Mandatory = $false)]
    [string]$WorkgroupName = "WORKGROUP",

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
    return Get-Credential -Message "Domain account used to remove this computer from the domain"
}

if (-not (Test-IsAdministrator)) {
    throw "Run this script in an elevated session."
}

$cs = Get-CimInstance -ClassName Win32_ComputerSystem
if (-not $cs.PartOfDomain) {
    Write-Host "This computer is already in a workgroup ($($cs.Workgroup))."
    return
}

$credential = Get-LabCredential
$params = @{
    UnjoinDomainCredential = $credential
    WorkgroupName          = $WorkgroupName
    Force                  = $true
    PassThru               = $true
}
if ($Restart) {
    $params["Restart"] = $true
}

if ($PSCmdlet.ShouldProcess($env:COMPUTERNAME, "Leave domain $($cs.Domain) and join $WorkgroupName")) {
    $result = Remove-Computer @params
    $result
}
