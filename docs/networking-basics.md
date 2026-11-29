# Networking notes for first-line tickets

Use this sheet when a user cannot get on the network. Commands are in [kb/connectivity.md](../kb/connectivity.md) and [scripts/Test-Network.ps1](../scripts/Test-Network.ps1).

## OSI as a troubleshooting order

Work from the bottom when the symptom is "no network", and from the top when a single application fails.

| Layer | What to check first | Typical lab test |
| --- | --- | --- |
| 1 Physical | Cable seated, Wi-Fi radio on, airplane mode off, adapter present | Adapter listed and not disabled |
| 2 Data link | Link lights, correct SSID, MAC of the expected adapter | `Get-NetAdapter`, `netsh wlan show interfaces` |
| 3 Network | IP address, subnet mask, default gateway | `ipconfig`, ping the gateway, ping `1.1.1.1` |
| 4 Transport | Port open for the application (HTTPS, IMAP, RDP) | `Test-NetConnection` or [scripts/Test-EmailConnectivity.ps1](../scripts/Test-EmailConnectivity.ps1) |
| 5-7 Session, presentation, application | DNS name, HTTP/HTTPS, email client, RDP login | `nslookup`, browser, mail ports, RDP |

## IPv4

- A DHCP address comes from the lab router or from DC01 if it is the DHCP server. A static address must match the lab subnet and use DC01 for DNS when the PC is domain-joined.
- If the address is `169.254.x.x`, DHCP failed. Check the cable or WLAN association, then the DHCP service, before changing DNS.
- Ping the default gateway before pinging an internet address. Gateway fails: local LAN. Gateway works and `1.1.1.1` fails: upstream path. IP works and names fail: DNS.

## DNS

- Name resolution has to succeed before most applications will connect.
- `nslookup hostname` or `Resolve-DnsName` shows whether DNS answers, independently of the application.
- A domain-joined PC should list DC01 as its preferred DNS server. A public resolver will not serve `lab.local`.

## Common protocols in this lab

| Protocol | Default port | Where it appears |
| --- | --- | --- |
| DNS | UDP/TCP 53 | Name resolution, domain join |
| HTTP / HTTPS | TCP 80 / 443 | Browser and many mail autodiscover URLs |
| RDP | TCP 3389 | Remote troubleshooting |
| IMAP / IMAPS | TCP 143 / 993 | Email client |
| SMTP submission / SMTPS | TCP 587 / 465 | Email client outbound |
