# KB: Disk space and disk management

## Symptom

The user reports that the disk is full, a volume is missing, or Windows warns about low disk space.

## First-line steps

1. Inventory the disks and free space:

```powershell
.\scripts\Get-DiskInfo.ps1
.\scripts\Get-SystemHealth.ps1
```

2. Identify the volume the user actually writes to (usually `C:`). Record size, free space, file system and health in the ticket.
3. If free space is low, clean temp files first. Preview with `-WhatIf`:

```powershell
.\scripts\Clear-TempCache.ps1 -WhatIf
.\scripts\Clear-TempCache.ps1 -WindowsTemp
```

4. In File Explorer, confirm large obvious folders (Downloads, an old installer ISO). Do not delete user documents without the user's agreement.
5. If a volume is healthy but unlettered, or a new disk is Offline, stop and escalate. Do not format, shrink or extend a volume from first line without a specific SOP and a backup story.
6. After cleanup, re-run `Get-DiskInfo.ps1`, note the new free space, and confirm with the user that Windows no longer warns.

## Escalate when

- The disk health status is not Healthy, or Windows reports failing media.
- A volume is missing, raw, or inaccessible.
- Cleanup does not free enough space and the user needs a resize, a second volume, or a replacement disk.
