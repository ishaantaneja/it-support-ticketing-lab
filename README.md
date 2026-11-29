# IT Support Home Lab: Ticketing And Windows Troubleshooting

Windows 11 and Linux home lab used to log, classify and close practice tickets, and to troubleshoot Windows, disk management, BitLocker encryption, wireless setup, email-client connectivity, remote desktop and a basic Active Directory domain.

## Architecture

```mermaid
flowchart LR
    Contact[Call, email or chat] --> Queue[Ticket queue]
    Queue --> Tech[Technician on Windows 11]
    Tech --> Kb[Knowledge base and SOPs]
    Tech -->|RDP| Win[Windows 11 lab PC]
    Tech -->|SSH| Ubu[Ubuntu lab PC]
    Win -->|join and unjoin| Dc[Windows Server DC lab.local]
    Queue -->|unresolved tickets| Esc[Escalation to L2]
```

## Stack

- Windows 11 Pro lab PC (primary endpoint)
- Ubuntu lab PC (second endpoint)
- Windows Server evaluation domain controller (`lab.local`)
- Markdown and CSV ticket queue
- Knowledge-base articles and SOPs
- Remote troubleshooting over RDP
- PowerShell and batch scripts for first-line checks

## Hosts

| Host | Role |
| --- | --- |
| WIN11-01 | Windows 11 Pro endpoint used for tickets, RDP, BitLocker and domain join |
| UBUNTU-01 | Linux endpoint used for connectivity and cross-platform checks |
| DC01 | Windows Server evaluation domain controller for `lab.local` |
| TECH-01 | Technician Windows 11 PC used to work the ticket queue and open RDP sessions |

## Practice ticket scenarios

Plans only. Copy [templates/ticket.md](templates/ticket.md) for each case and fill it from live troubleshooting. The empty queue is [queue/tickets.csv](queue/tickets.csv). Scenario notes live in [queue/scenarios.md](queue/scenarios.md).

| ID | Scenario | Category | First-line path |
| --- | --- | --- | --- |
| T01 | Windows service will not start | Windows services | [kb/windows-services.md](kb/windows-services.md) |
| T02 | Low disk space or disk issue | Disk | [kb/disk-management.md](kb/disk-management.md) |
| T03 | BitLocker protection or recovery | Encryption | [kb/bitlocker.md](kb/bitlocker.md) |
| T04 | Wireless or IP/DNS connectivity | Network | [kb/connectivity.md](kb/connectivity.md), [kb/wireless.md](kb/wireless.md) |
| T05 | Email-client setup or mail connectivity | Email | [kb/email-client.md](kb/email-client.md) |
| T06 | Remote desktop troubleshooting | Remote access | [kb/remote-desktop.md](kb/remote-desktop.md) |
| T07 | Ticket that must be escalated | Escalation | [sops/escalation.md](sops/escalation.md) |
| T08 | Domain join or unjoin | Active Directory | [kb/domain-join.md](kb/domain-join.md) |

## Repository

| Path | Contents |
| --- | --- |
| [queue/](queue/) | Ticket log (CSV headers only) and practice scenario plans |
| [templates/](templates/) | Ticket, user-update, escalation, closure and KB article forms |
| [kb/](kb/) | First-line knowledge-base articles |
| [sops/](sops/) | Ticket triage, remote troubleshooting and escalation procedures |
| [docs/ad-lab-setup.md](docs/ad-lab-setup.md) | Stand up `lab.local` and the lab OUs and accounts |
| [docs/gpo-notes.md](docs/gpo-notes.md) | Lab Group Policy settings |
| [docs/networking-basics.md](docs/networking-basics.md) | IP, DNS and OSI notes for connectivity tickets |
| [docs/sla-matrix.md](docs/sla-matrix.md) | Lab priority and SLA targets |
| [scripts/](scripts/) | PowerShell, batch and shell tools for health, network, disk, BitLocker, services, RDP, email ports and domain join |

## How to start

1. Use the host list above. Follow [docs/ad-lab-setup.md](docs/ad-lab-setup.md) on DC01, then join WIN11-01 with [scripts/Join-LabDomain.ps1](scripts/Join-LabDomain.ps1).
2. Open a practice row from [queue/scenarios.md](queue/scenarios.md), copy [templates/ticket.md](templates/ticket.md), and log the ticket in [queue/tickets.csv](queue/tickets.csv).
3. Work from the linked KB article and SOP. On the Windows 11 PC, run scripts from an elevated PowerShell session when the script says it is required:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\scripts\Get-SystemHealth.ps1
.\scripts\Test-Network.ps1 -Target 1.1.1.1 -DnsName dns.google
```

Credentials for domain join, trust repair and AD recovery-key checks come from a prompt or from environment variables. They are not stored in this repository.

MIT License.
