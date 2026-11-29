# Active Directory lab setup

This lab uses a single Windows Server evaluation domain controller named DC01 and the fictional domain `lab.local`. Use only the lab accounts created below. Passwords are entered at a prompt or set in environment variables. They are not stored in this repository.

## DC01

1. Install Windows Server (evaluation) and set the hostname to `DC01`.
2. Assign a static IPv4 address on the lab subnet. Set the preferred DNS server to this same address.
3. Install AD DS and DNS, then create the forest:

```powershell
Install-WindowsFeature AD-Domain-Services, DNS -IncludeManagementTools
$safe = Read-Host "Safe mode administrator password" -AsSecureString
Install-ADDSForest -DomainName "lab.local" -DomainNetbiosName "LAB" -InstallDns -SafeModeAdministratorPassword $safe
```

The server restarts and boots as the domain controller.

## Lab OUs and accounts

On DC01, after the restart, run:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\scripts\New-LabDomainObjects.ps1
```

The script creates:

| Object | Purpose |
| --- | --- |
| OU=Lab Computers,DC=lab,DC=local | Computer accounts for joined lab PCs |
| OU=Lab Users,DC=lab,DC=local | Standard lab users |
| OU=Lab Admins,DC=lab,DC=local | Lab admin accounts |
| labuser | Standard domain user |
| labadmin | Domain admin used to join and unjoin PCs |

`labadmin` and `labuser` are lab accounts only. They use `PasswordNeverExpires` because this is a home lab, not a production domain.

## WIN11-01

Windows 11 Pro is required for domain join. Set the preferred DNS server to DC01, then:

```powershell
$env:LAB_DOMAIN = "lab.local"
.\scripts\Join-LabDomain.ps1 -DomainName lab.local -OrganizationalUnit "OU=Lab Computers,DC=lab,DC=local" -Restart
```

To remove the PC from the domain and return it to a workgroup:

```powershell
.\scripts\Remove-LabDomain.ps1 -WorkgroupName WORKGROUP -Restart
```

If the secure channel is broken after a snapshot rollback, use [scripts/Repair-DomainTrust.ps1](../scripts/Repair-DomainTrust.ps1). First-line steps are in [kb/domain-join.md](../kb/domain-join.md).
