# KB: Windows service will not start

## Symptom

A required Windows service is stopped, stuck in Starting or Stopping, or fails when the user launches an application.

## First-line steps

1. Confirm the service name and current state:

```powershell
.\scripts\Get-SystemHealth.ps1
.\scripts\Restart-WindowsService.ps1 -Name "Dhcp" -Action Status
```

2. Read the Start type. If it is Disabled, do not enable it unless the SOP for that service says it should be running.
3. Check Services that this one depends on. Start those first if they are stopped.
4. Start or restart the service:

```powershell
.\scripts\Restart-WindowsService.ps1 -Name "Dhcp" -Action Start
.\scripts\Restart-WindowsService.ps1 -Name "Dhcp" -Action Restart
```

5. Review Event Viewer, Windows Logs, System, for the service name and the time of the failure. Note the event ID and message in the ticket. Do not paste secrets from the event body.
6. If the service starts and the user can work, update the ticket and confirm with the user.

## Escalate when

- The service immediately stops again after a start.
- A dependency or a related application is missing or will not install.
- The event log points to a corrupt service, a failed driver, or a configuration change you cannot reverse from first-line steps.

Use [sops/escalation.md](../sops/escalation.md).
