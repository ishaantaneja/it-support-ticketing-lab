# KB: Remote desktop troubleshooting

## Symptom

The technician cannot open an RDP session to the lab PC, or the user cannot connect to a lab desktop.

## First-line steps

1. On the target PC (local console or existing session), check whether Remote Desktop is allowed and the service is running:

```powershell
.\scripts\Test-RdpAccess.ps1
```

2. If this is a lab PC that should accept RDP, enable it (elevated):

```powershell
.\scripts\Test-RdpAccess.ps1 -Enable
```

3. From the technician PC, test the port and then start the client:

```powershell
.\scripts\Test-RdpAccess.ps1 -ComputerName WIN11-01
mstsc /v:WIN11-01
```

4. Confirm the user is allowed to log on through Remote Desktop (`LAB\labuser` or the local account you are using). Confirm Network Level Authentication is expected (see [docs/gpo-notes.md](../docs/gpo-notes.md)).
5. If the name fails and the IP works, treat it as DNS ([kb/connectivity.md](connectivity.md)).
6. If the port is closed, check the firewall on the target and that the PC is on the lab subnet. Stay on RDP. Do not introduce a paid remote-support product.

The remote-session SOP is [sops/remote-troubleshooting.md](../sops/remote-troubleshooting.md).

## Escalate when

- TermService will not stay running.
- CredSSP, NLA or a certificate error remains after the PC is reachable on TCP 3389.
- The user account is being denied by policy you cannot change from first line.
