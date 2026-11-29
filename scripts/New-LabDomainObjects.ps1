# Requires PowerShell 5.1 or later and the ActiveDirectory module.
# Run on DC01 after the lab.local forest is created.
# Creates OU=Lab Computers, OU=Lab Users and OU=Lab Admins, plus labuser
# and labadmin. Passwords come from a prompt or from LAB_USER_PASSWORD
# and LAB_ADMIN_PASSWORD. Credentials are never written to disk or to
# standard output. Lab accounts use PasswordNeverExpires for lab use only.

[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = "Medium")]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

if (-not (Get-Module -ListAvailable -Name ActiveDirectory)) {
    throw "The ActiveDirectory module is required. Run this script on DC01."
}
Import-Module ActiveDirectory

function Get-LabPassword {
    param(
        [string]$EnvName,
        [string]$Prompt
    )
    $plain = [Environment]::GetEnvironmentVariable($EnvName)
    if (-not [string]::IsNullOrWhiteSpace($plain)) {
        return ConvertTo-SecureString -String $plain -AsPlainText -Force
    }
    return Read-Host -Prompt $Prompt -AsSecureString
}

$domain = Get-ADDomain
$dn = $domain.DistinguishedName
$dnsRoot = $domain.DNSRoot

$ous = @(
    "Lab Computers",
    "Lab Users",
    "Lab Admins"
)
foreach ($name in $ous) {
    $ouPath = "OU=$name,$dn"
    $existing = Get-ADOrganizationalUnit -Identity $ouPath -ErrorAction SilentlyContinue
    if (-not $existing) {
        if ($PSCmdlet.ShouldProcess($ouPath, "Create organizational unit")) {
            New-ADOrganizationalUnit -Name $name -Path $dn -ProtectedFromAccidentalDeletion $true
            Write-Host "Created $ouPath"
        }
    }
    else {
        Write-Host "OU already present: $ouPath"
    }
}

function New-LabUserIfMissing {
    param(
        [string]$Sam,
        [string]$DisplayName,
        [string]$OuName,
        [System.Security.SecureString]$Password
    )
    $existing = Get-ADUser -Filter "SamAccountName -eq '$Sam'" -ErrorAction SilentlyContinue
    if ($existing) {
        Write-Host "User already present: $Sam"
        return $existing
    }
    $path = "OU=$OuName,$dn"
    if ($PSCmdlet.ShouldProcess($Sam, "Create AD user in $path")) {
        $user = New-ADUser -Name $DisplayName -SamAccountName $Sam -UserPrincipalName "$Sam@$dnsRoot" -Path $path -AccountPassword $Password -Enabled $true -ChangePasswordAtLogon $false -PasswordNeverExpires $true -PassThru
        Write-Host "Created $Sam in $path"
        return $user
    }
    return $null
}

$userPassword = Get-LabPassword -EnvName "LAB_USER_PASSWORD" -Prompt "Password for labuser"
$adminPassword = Get-LabPassword -EnvName "LAB_ADMIN_PASSWORD" -Prompt "Password for labadmin"
New-LabUserIfMissing -Sam "labuser" -DisplayName "Lab User" -OuName "Lab Users" -Password $userPassword | Out-Null
$admin = New-LabUserIfMissing -Sam "labadmin" -DisplayName "Lab Admin" -OuName "Lab Admins" -Password $adminPassword
if ($admin) {
    $already = Get-ADGroupMember -Identity "Domain Admins" | Where-Object { $_.SamAccountName -eq "labadmin" }
    if ($already) {
        Write-Host "labadmin is a member of Domain Admins."
    }
    else {
        Add-ADGroupMember -Identity "Domain Admins" -Members $admin.SamAccountName
        Write-Host "Added labadmin to Domain Admins."
    }
}
