# KB: IP and DNS connectivity

## Symptom

The user cannot reach a site, a share, the domain, or "the internet". The PC may or may not have an address.

## First-line steps

1. Collect a full picture (adapter, gateway, ping, DNS):

```powershell
.\scripts\Test-Network.ps1 -Target 1.1.1.1 -DnsName dns.google
```

On Windows, you can also run `scripts\collect-network.bat 1.1.1.1`. On Ubuntu, run `scripts/collect-linux-network.sh 1.1.1.1`.

2. Read the results in this order (see [docs/networking-basics.md](../docs/networking-basics.md)):

- No adapter or no link: cable, Wi-Fi radio, or driver. See [kb/wireless.md](wireless.md) when the path is wireless.
- Address is `169.254.x.x`: DHCP failed.
- No ping to the default gateway: local LAN or gateway.
- Gateway works, `1.1.1.1` fails: upstream path.
- IP works, DNS names fail: DNS. On a domain-joined PC, preferred DNS should be DC01.
- One application fails while ping and DNS work: test that application's port (RDP 3389, HTTPS 443, mail ports).

3. Renew DHCP or correct DNS only when the evidence supports it:

```powershell
ipconfig /release
ipconfig /renew
ipconfig /flushdns
```

4. Record the commands and the outcomes in the ticket. Do not change a static lab address without noting the previous values so you can roll back.

## Escalate when

- The outage affects more than one lab host.
- DNS for `lab.local` fails on a joined PC after you have pointed DNS at DC01.
- A routing or firewall change on the lab router is required.
