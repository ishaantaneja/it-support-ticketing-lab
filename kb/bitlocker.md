# KB: BitLocker protection and recovery

## Symptom

BitLocker is off when it should be on, encryption is in progress, or the user is at a recovery prompt.

## First-line steps

1. On the lab PC, run an elevated session:

```powershell
.\scripts\Get-BitLockerStatus.ps1
```

The script reports protection status and protector types. It does not print recovery passwords.

2. If the volume is unlocked and protection is off, confirm with the user before any encryption change. Turning protection on can require a reboot and a TPM plus recovery password protector.
3. If a recovery password protector exists and the PC is domain-joined, back it up to AD and confirm the backup object (not the key):

```powershell
.\scripts\Get-BitLockerStatus.ps1 -BackupToAd -CheckAdBackup
```

4. If the user is at the BitLocker recovery screen, take the recovery key from the authorised store (AD on DC01 for this lab). Enter it at the prompt only. Do not write the key into the ticket, a chat, or a screenshot.
5. After Windows boots, confirm protection is On with `Get-BitLockerStatus.ps1` and that a recovery object still exists in AD.

## Escalate when

- There is no recovery password in AD and the user cannot boot.
- Encryption is stuck or reports a failure.
- The TPM or a protector needs to be reset.

See also [docs/gpo-notes.md](../docs/gpo-notes.md) for the lab policy that stores recovery information in AD.
