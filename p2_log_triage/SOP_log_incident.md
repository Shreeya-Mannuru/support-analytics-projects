# SOP: Investigating a log-based incident

**Use when:** a user reports a failed or stuck job, or errors jump on a system.
**Goal:** find the first failure, state the cause with evidence, then fix or escalate.

| Step | Do this | Move on when |
|---|---|---|
| 1. Understand | Ask the user: what failed, when, what they expected, who is affected | You can state the problem in one sentence |
| 2. First look | `bash p2_log_triage/triage.sh <log file>` | You know the severity counts and the minute it started |
| 3. Timeline | Run `04_hadoop_timeline.sql`. Read from the top: early events are nearer the cause | You have the first abnormal event |
| 4. Check the quiet | Run `06_silence.sql`. A gap in a busy log is also a signal | You know the last healthy moment |
| 5. Hypothesis | Write one cause that explains **all** the errors, and what would disprove it | The evidence fits and nothing contradicts it |
| 6. Act | Fix it if it is in your control. Otherwise escalate (below) | Service is healthy, or the owner has accepted it |
| 7. Close | Tell the user in plain words. Write the incident report | The report is saved |

## Escalation
| Situation | Escalate to | Send |
|---|---|---|
| Host unreachable, "No route to host" | Network / infrastructure | Host, port, last healthy time, first failure time |
| Same warning repeats for days | DevOps / SRE | Pattern, count, first and last seen |
| Data wrong but no errors | Data engineering | Query, expected result, actual result |

## Common mistakes
- Treating the loudest error as the cause. The loudest error is usually a retry.
- Searching for the word "ERROR" to count errors. Count the severity column, or messages containing the word are counted twice.
- Sharing raw logs outside the team. They contain IP addresses, hostnames and usernames.
