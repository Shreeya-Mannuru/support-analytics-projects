# Support request lifecycle

## Process flow
```mermaid
flowchart TD
    A[User reports a problem] --> B[Understand: what, when, who is affected]
    B --> C{Known issue in knowledge base?}
    C -- Yes --> H[Apply the known fix]
    C -- No --> D[Investigate: triage, timeline, data checks]
    D --> E[Hypothesis tested against evidence]
    E --> F{Can support fix it?}
    F -- Yes --> H
    F -- No --> G[Escalate to the owner with evidence]
    G --> H2[Owner confirms the fix]
    H --> I[User confirms it works]
    H2 --> I
    I --> J[Document: report, knowledge base, SOP]
    J --> K[Improvement log: stop it happening again]
```

## Worked example
**This is a simulated request.** The logs and the investigation are real; the user and the ticket are not.

| Stage | What happened | Evidence |
|---|---|---|
| 1. Request | "My Hadoop job started at 18:01 and never finished. Can you check?" | Simulated |
| 2. Understand | One job, started 18:01, no result. Priority: high, because the job is fully blocked | |
| 3. Investigate | Errors begin at 18:05, but the last good response was at 18:04:52 | `triage.sh`, `04_hadoop_timeline.sql` |
| 4. Root cause | Network path to one host lost. That host ran both storage and the resource manager | [Incident report](../p2_log_triage/incident_report.md) |
| 5. Escalate | Outside support's control, so it goes to the network team with host, ports and times | [SOP](../p2_log_triage/SOP_log_incident.md) |
| 6. Resolution | **Not shown.** The log ends before recovery, so no fix is claimed | |
| 7. Document | Incident report, SOP and knowledge base article KB-01 | [Knowledge base](knowledge_base.md) |
| 8. Improve | Silence check added, because the first sign was missed by every error filter | [Improvement log](improvement_log.md) |

**Reply to the user (non-technical):**
> Your job stopped because it lost its connection to a server it depends on, at about 18:04. Nothing in the log points to a problem with your job itself. I've passed it to the network team with the exact times. Please don't restart it until they confirm the server is reachable, because it would fail the same way.

**Message to the network team (technical):**
> Host msra-sa-41 became unreachable at about 18:04:52 on 18 Oct 2015 (ports 9000 and 8030). NoRouteToHostException logged from 18:06:26, no recovery by 18:10:55. Please check the host, its network link and name resolution.
