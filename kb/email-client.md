# KB: Email client setup and connectivity

## Symptom

The user cannot add a mailbox, the client will not send or receive, or a connection error appears in Outlook or another local mail client (for example Thunderbird).

## First-line steps

1. Confirm the mail host and protocol the user was given (IMAP, SMTP submission, and ports). Do not store the mailbox password in the ticket.
2. Check DNS and the mail ports from the user's PC:

```powershell
.\scripts\Test-Network.ps1 -Target mail.example.com -DnsName mail.example.com
.\scripts\Test-EmailConnectivity.ps1 -MailHost mail.example.com
```

Replace `mail.example.com` with the real mail host from the request.

3. Interpret the port check:

- 993 or 143 closed: inbound mail will fail.
- 587 or 465 closed: outbound submission will fail.
- DNS fails: fix name resolution first ([kb/connectivity.md](connectivity.md)).
- Ports are open and DNS works: the issue is likely the profile (wrong username, encryption method, or authentication). Recreate the account in the client with the documented settings.

4. For a first setup, create the profile, send a test message to the same mailbox, and confirm a message arrives. Note only the host, ports and success or failure in the ticket.

## Escalate when

- The mail host ports are closed from every lab PC (server or firewall, not the client).
- The mailbox itself is disabled, full, or missing on the provider.
- The client reports a certificate or autodiscover error you cannot clear with the correct host and ports.
