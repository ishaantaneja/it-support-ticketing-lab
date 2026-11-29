# SOP: Remote troubleshooting over RDP

Use Remote Desktop to work on the user's lab PC when the issue cannot be finished from a local console or from scripts alone. Stay on RDP. Do not use a paid remote-support product in this lab.

## Before you connect

1. Tell the user you will open a remote session and wait for their agreement.
2. From TECH-01, confirm the target is reachable:

```powershell
.\scripts\Test-RdpAccess.ps1 -ComputerName WIN11-01
```

3. If TCP 3389 is closed, work the [kb/remote-desktop.md](../kb/remote-desktop.md) steps first. Do not guess at firewall changes on an unknown path.

## During the session

1. Start the client with `mstsc /v:WIN11-01` (or the target hostname / IP).
2. Sign in with the agreed lab account. Say what you will do before you change a setting.
3. Run only the troubleshooting in the KB article for this ticket. Keep a note of commands and results in [templates/ticket.md](../templates/ticket.md).
4. Do not copy recovery keys, passwords or personal files off the PC.
5. If you lose the session, try once more. Then fall back to local or out-of-band steps and update the user.

## After you disconnect

1. Leave the user's desktop in a usable state (applications closed only if you opened them, no leftover admin prompts if you can avoid them).
2. Sign out of the RDP session rather than just closing the window when you used an admin account.
3. Send a user update with what changed and what you need next, if anything.
