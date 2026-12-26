# Improvement log

Every entry follows the same cycle: **what we saw -> what we changed -> how we measured it.**

| Version | Observation | Change | Measured result |
|---|---|---|---|
| 1.0.1 | Word search counted errors twice | `triage.sh` counts the severity column | 298 -> 150, matching the SQL count |
| 1.1 | A manual check found a hostname and username that passed the masking test | Wider masking rules and a stricter test | Exposed log lines: 5 -> 0 |
| 1.2 | The first sign of the outage was 25 seconds of silence, which no error filter can see | `06_silence.sql` and a `find_silence` tool | A 10-second threshold would alert about 15 seconds before the first warning |
| 1.2 | Nothing checked a new version before use | `validate_release.py` with a GO / NO-GO result | 5 checks, including all 12 acceptance tests |

**Limits:** the 10-second threshold comes from one incident, so it needs testing on more logs. It does not suit logs that are normally quiet: the HDFS and Zookeeper samples have gaps of many minutes.

## Open recommendations
1. Alert when contact with the resource manager is lost, instead of counting errors.
2. Do not run storage and the resource manager on the same host.
3. Add carrier names to delivery data, so the next investigation can answer "why", not only "where".

## User feedback
Versions 1.0 to 1.2 were driven by testing, not by users. Record real feedback here. Never invent an entry.

| Date | Who (role only) | Task they tried | What confused them or failed | Decision | Version |
|---|---|---|---|---|---|
| | | | | | |
