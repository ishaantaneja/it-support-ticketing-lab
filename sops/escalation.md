# SOP: Escalation to L2

Escalate when first-line steps in the knowledge base are exhausted, when the next action needs a change you are not allowed to make, or when the resolution target in [docs/sla-matrix.md](../docs/sla-matrix.md) is at risk.

## What to complete first

- The ticket form is up to date: evidence, actions taken, current state, and last user update.
- You have a clear reason for escalation, not just "please fix".
- Passwords, BitLocker recovery keys and Wi-Fi keys are not in the ticket.

## How to escalate

1. Copy [templates/escalation.md](../templates/escalation.md).
2. Fill in:

- Evidence (commands, settings, event IDs)
- Actions already taken
- Current state (what still fails)
- Escalation rationale
- Requested next steps
- Who was last informed, and when

3. Set the ticket status to Escalated. Point the escalation at a named L2 group in the lab (for example "L2 Windows" or "L2 Network"), not at a client team.
4. Tell the user that the ticket has been passed on, and that they will get another update when L2 picks it up.

Practice ticket T07 in [queue/scenarios.md](../queue/scenarios.md) is reserved for this path.
