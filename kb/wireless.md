# KB: Wireless setup

## Symptom

The lab PC will not associate with the expected WLAN, drops Wi-Fi, or has Wi-Fi signal but no address.

## First-line steps

1. Confirm the radio is on: airplane mode off, Wi-Fi adapter enabled.

```powershell
.\scripts\Test-Network.ps1 -Wireless
```

2. Note the adapter status, SSID, signal and whether the PC received an IPv4 address.
3. If the PC is associated but the address is `169.254.x.x`, treat it as DHCP failure. Forget and rejoin the lab SSID, then renew the address:

```powershell
ipconfig /release
ipconfig /renew
```

4. If the SSID is missing, confirm the access point is up and that the user is in range. Forget a stale profile only for the lab SSID the user asked you to repair (`netsh wlan delete profile name="LabSSID"`).
5. Ping the default gateway, then `1.1.1.1`, then a DNS name. Use [kb/connectivity.md](connectivity.md) if names fail after IP works.
6. Do not run `netsh wlan show profile key=clear`. Wi-Fi keys stay out of tickets and out of this repository.

## Escalate when

- The adapter is missing, has a failed driver, or will not stay enabled.
- Every SSID fails and a wired connection also fails (broader network or DHCP issue).
- The user needs a new wireless profile pushed by Group Policy or a replacement adapter.
