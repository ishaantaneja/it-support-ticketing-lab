# KB: Domain join and unjoin

## Symptom

WIN11-01 is not joined to `lab.local`, a join fails, or a joined PC can no longer validate domain logons (broken trust).

## First-line steps

1. Confirm Windows 11 Pro (Home cannot join a domain), a lab IP address, and that DNS points at DC01. See [docs/ad-lab-setup.md](../docs/ad-lab-setup.md) and [kb/connectivity.md](connectivity.md).
2. Resolve and reach the domain:

```powershell
.\scripts\Test-Network.ps1 -Target DC01.lab.local -DnsName lab.local
```

3. Join, using a prompt or `LAB_DOMAIN_USER` / `LAB_DOMAIN_PASSWORD` (labadmin). Never put the password in the ticket.

```powershell
.\scripts\Join-LabDomain.ps1 -DomainName lab.local -OrganizationalUnit "OU=Lab Computers,DC=lab,DC=local" -Restart
```

4. After the reboot, sign in as `LAB\labuser` or `LAB\labadmin` and confirm `Get-SystemHealth.ps1` reports the domain.
5. To remove the PC from the domain:

```powershell
.\scripts\Remove-LabDomain.ps1 -WorkgroupName WORKGROUP -Restart
```

6. If the PC is already joined but logons fail after a snapshot rollback, test and repair the secure channel:

```powershell
.\scripts\Repair-DomainTrust.ps1
.\scripts\Repair-DomainTrust.ps1 -Repair
```

## Escalate when

- DNS for `lab.local` fails from every client.
- Join fails with an access or quota error after credentials and OU path are confirmed.
- `-Repair` does not restore the secure channel and the computer object may need to be reset on DC01.
