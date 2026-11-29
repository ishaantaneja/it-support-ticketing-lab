# Practice ticket plans

These are plans for lab practice, not completed tickets. Copy [templates/ticket.md](../templates/ticket.md) when you run a scenario and log a row in [tickets.csv](tickets.csv).

| ID | Plan | Suggested priority | Path |
| --- | --- | --- | --- |
| T01 | A Windows service the user depends on will not start (for example DHCP Client). | P2 or P3 | [kb/windows-services.md](../kb/windows-services.md) |
| T02 | The system volume is low on space, or Disk Management shows a disk-health or missing-volume question. | P3 | [kb/disk-management.md](../kb/disk-management.md) |
| T03 | BitLocker is off, encryption is in progress, or the lab PC is at a recovery prompt. | P2 | [kb/bitlocker.md](../kb/bitlocker.md) |
| T04 | The lab PC has no useful IP address, or names will not resolve. Include a wireless path when the adapter is WLAN. | P1 or P2 | [kb/connectivity.md](../kb/connectivity.md), [kb/wireless.md](../kb/wireless.md) |
| T05 | The user needs an email client profile, or the client cannot send or receive. | P3 | [kb/email-client.md](../kb/email-client.md) |
| T06 | RDP to the lab PC fails from TECH-01. | P2 | [kb/remote-desktop.md](../kb/remote-desktop.md), [sops/remote-troubleshooting.md](../sops/remote-troubleshooting.md) |
| T07 | First-line steps do not restore service. Escalate with a complete form rather than inventing a fix. | Match the original ticket | [sops/escalation.md](../sops/escalation.md) |
| T08 | Join WIN11-01 to `lab.local`, or remove it from the domain. Repair the secure channel if a snapshot broke trust. | P3 (P2 if logon is blocked) | [kb/domain-join.md](../kb/domain-join.md), [docs/ad-lab-setup.md](../docs/ad-lab-setup.md) |
