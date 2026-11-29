# Requires PowerShell 5.1 or later. Run elevated for complete results.
# Reports BitLocker volume status and key-protector types. Recovery
# passwords are never written to the host or to standard output.
#
# -BackupToAd backs up recovery protectors to Active Directory.
# -CheckAdBackup counts msFVE-RecoveryInformation objects for this
# computer when the AD module is available. It does not read the key.

[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [switch]$BackupToAd,

    [Parameter(Mandatory = $false)]
    [switch]$CheckAdBackup
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Test-IsAdministrator {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

if (-not (Test-IsAdministrator)) {
    Write-Warning "Run this script in an elevated session for a complete BitLocker report."
}

$rows = @()

if (Get-Command Get-BitLockerVolume -ErrorAction SilentlyContinue) {
    foreach ($vol in Get-BitLockerVolume) {
        $protectors = @()
        if ($vol.KeyProtector) {
            $protectors = @($vol.KeyProtector)
        }
        $types = @()
        $ids = @()
        $hasRecovery = $false
        foreach ($protector in $protectors) {
            $types += [string]$protector.KeyProtectorType
            $ids += [string]$protector.KeyProtectorId
            if ([string]$protector.KeyProtectorType -match "RecoveryPassword|NumericalPassword") {
                $hasRecovery = $true
            }
        }
        $rows += [PSCustomObject]@{
            MountPoint          = $vol.MountPoint
            VolumeStatus        = [string]$vol.VolumeStatus
            ProtectionStatus    = [string]$vol.ProtectionStatus
            EncryptionMethod    = [string]$vol.EncryptionMethod
            EncryptionPercentage = $vol.EncryptionPercentage
            ProtectorTypes      = ($types -join ", ")
            ProtectorIds        = ($ids -join ", ")
            RecoveryProtectorPresent = $hasRecovery
        }

        if ($BackupToAd) {
            $recovery = $protectors | Where-Object {
                [string]$_.KeyProtectorType -match "RecoveryPassword|NumericalPassword"
            }
            if (-not $recovery) {
                Write-Warning "No recovery password protector on $($vol.MountPoint). Nothing to back up."
                continue
            }
            foreach ($protector in $recovery) {
                if (Get-Command Backup-BitLockerKeyProtector -ErrorAction SilentlyContinue) {
                    Backup-BitLockerKeyProtector -MountPoint $vol.MountPoint -KeyProtectorId $protector.KeyProtectorId | Out-Null
                    Write-Host "Backed up a recovery protector for $($vol.MountPoint) to Active Directory."
                }
                else {
                    $id = [string]$protector.KeyProtectorId
                    cmd.exe /c "manage-bde -protectors -adbackup $($vol.MountPoint) -id $id"
                }
            }
        }
    }
}
elseif (Get-CimClass -Namespace "root/CIMV2/Security/MicrosoftVolumeEncryption" -ClassName Win32_EncryptableVolume -ErrorAction SilentlyContinue) {
    $vols = Get-CimInstance -Namespace "root/CIMV2/Security/MicrosoftVolumeEncryption" -ClassName Win32_EncryptableVolume
    foreach ($vol in $vols) {
        $status = Invoke-CimMethod -InputObject $vol -MethodName GetProtectionStatus
        $conversion = Invoke-CimMethod -InputObject $vol -MethodName GetConversionStatus
        $rows += [PSCustomObject]@{
            MountPoint          = $vol.DriveLetter
            VolumeStatus        = "ConversionStatus=$($conversion.ConversionStatus)"
            ProtectionStatus    = $status.ProtectionStatus
            EncryptionMethod    = ""
            EncryptionPercentage = $conversion.EncryptionPercentage
            ProtectorTypes      = "(see manage-bde -status)"
            ProtectorIds        = ""
            RecoveryProtectorPresent = $null
        }
    }
    Write-Host "===== manage-bde -status ====="
    cmd.exe /c "manage-bde -status"
}
else {
    Write-Host "BitLocker cmdlets are not available. Falling back to manage-bde -status."
    Write-Host "manage-bde -protectors -get is not used, because it prints recovery passwords."
    cmd.exe /c "manage-bde -status"
}

if ($rows) {
    $rows | Format-List
}

if ($CheckAdBackup) {
    $cs = Get-CimInstance -ClassName Win32_ComputerSystem
    if (-not $cs.PartOfDomain) {
        Write-Warning "This computer is not domain-joined, so an AD recovery backup cannot be checked."
        return
    }
    if (-not (Get-Module -ListAvailable -Name ActiveDirectory)) {
        Write-Warning "The ActiveDirectory module is not available. Confirm the backup in Active Directory Users and Computers (the computer object's BitLocker recovery tab) without copying the key."
        return
    }
    Import-Module ActiveDirectory
    $computer = Get-ADComputer -Identity $cs.Name -ErrorAction Stop
    $objects = Get-ADObject -Filter "objectClass -eq 'msFVE-RecoveryInformation'" -SearchBase $computer.DistinguishedName -Properties whenCreated
    $count = 0
    if ($objects) {
        $count = @($objects).Count
    }
    Write-Host "AD recovery objects for $($cs.Name): $count"
    if ($count -gt 0) {
        $objects | Select-Object DistinguishedName, whenCreated | Format-Table -AutoSize
    }
}
