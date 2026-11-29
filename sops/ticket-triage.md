# SOP: Ticket triage and closure

Use this procedure for every practice ticket in the lab queue.

## 1. Record the request

Log a new row in [queue/tickets.csv](../queue/tickets.csv) and copy [templates/ticket.md](../templates/ticket.md). Capture:

- Channel (call, email or chat)
- Reporter (lab account only, for example `labuser`)
- Asset hostname and OS
- The user's words for the problem
- Time the ticket was opened

## 2. Classify and prioritise

- Classification: Incident (something is broken) or Service request (a standard change, such as email client setup or domain join).
- Category: Windows services, Disk, Encryption, Network, Wireless, Email, Remote access, or Active Directory.
- Priority: use [docs/sla-matrix.md](../docs/sla-matrix.md). Set the SLA response and resolution targets on the ticket.

## 3. First-line work

Open the matching knowledge-base article from [queue/scenarios.md](../queue/scenarios.md) or the README table. Run the listed scripts, and take an RDP session when you need the user's desktop ([sops/remote-troubleshooting.md](remote-troubleshooting.md)).

Write evidence and actions in the ticket as you go. Keep passwords, BitLocker recovery keys and Wi-Fi keys out of the form.

Send a short user update with [templates/user-update.md](../templates/user-update.md) when you start work, when you need something from the user, and when the state changes.

## 4. Resolve or escalate

If first-line steps restore service, confirm with the user, then close with [templates/closure.md](../templates/closure.md). Update the CSV status to Closed and record the time.

If first-line steps are exhausted, or the resolution target is at risk, follow [sops/escalation.md](escalation.md). Do not leave the ticket silent.
