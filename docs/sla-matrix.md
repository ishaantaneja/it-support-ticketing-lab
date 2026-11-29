# Lab priority and SLA matrix

These targets are for the home-lab ticket queue only. They are not a client or employer SLA. Use them when you classify a ticket in [templates/ticket.md](../templates/ticket.md).

| Priority | When to use | Response target | Resolution target |
| --- | --- | --- | --- |
| P1 Critical | The lab user cannot work. The PC will not start, or there is no network and no workaround. | 15 minutes | 4 hours |
| P2 High | A major function is broken. A workaround may exist but it is painful (for example BitLocker recovery, domain logon, or RDP to the only endpoint). | 1 hour | 8 hours |
| P3 Medium | The issue is limited, a workaround exists, or a standard request is in progress (email client setup, disk cleanup, service restart). | 4 hours | 2 business days |
| P4 Low | A minor request, documentation, or a non-urgent change. | 1 business day | 5 business days |

Clock the response target from the time the ticket is logged in [queue/tickets.csv](../queue/tickets.csv). If first-line steps are exhausted, escalate with [sops/escalation.md](../sops/escalation.md) rather than letting the resolution target lapse in silence.
