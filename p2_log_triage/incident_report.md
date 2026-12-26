# Incident Report: Hadoop job failure, 18 Oct 2015

## Summary
A Hadoop job lost its connection to host `msra-sa-41` at about **18:04:52**. That host served both the file system (port 9000) and the resource manager (port 8030), so the job could not write data or request resources. Two task attempts failed. The connection had not recovered when the log ended at 18:10:55.

## Timeline
| Time | Event | Meaning |
|---|---|---|
| 18:04:11 | One "unknown container" error | Isolated, 41 seconds before any trouble. No evidence it is related |
| 18:04:52 | Last successful resource manager response | **Last healthy moment** |
| 18:05:03 | Log goes quiet for about 25 seconds | First sign of trouble, with no error yet |
| 18:05:27 | "Address change detected", "Failed to renew lease" | First warnings, 35 seconds after last contact |
| 18:05:57 | Slow read of 65 seconds, "bad datanode" | 65 seconds back is 18:04:52, which confirms the start time |
| 18:06:01 | "ERROR IN CONTACTING RM" begins, 147 times | Retries, a symptom |
| 18:06:26 | FATAL: `NoRouteToHostException` | States the cause: no network path to the host |

## Root cause
**The network path to `msra-sa-41` was lost.** One cause explains every major error: the storage, lease and resource manager failures all point to the same host.

**Not provable from this log:** whether the cable, the switch, DNS or the host itself failed. That needs network and host logs.

## Why it was hard to see
3 repeated messages made up 949 of the 960 problem lines (99%). Only two FATAL lines state the cause, and they came a minute after the first warnings.

## Actions
1. Network team: check `msra-sa-41` connectivity from 18:04:52.
2. DevOps/SRE: alert on lost resource manager contact, not on error counts.
3. DevOps/SRE: review why one host runs both critical services.

## Wider pattern
Across four systems, 7 repeated messages make up 87% of all problem lines. Zookeeper's connection warnings span four weeks, which suggests an ongoing weakness rather than a single event.

## About the data
Real logs from a 5-machine test cluster where the dataset authors deliberately caused some failures (LogHub, 2,000-line samples). This was not a production incident.
