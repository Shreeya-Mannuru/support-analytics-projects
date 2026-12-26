# Knowledge base

## KB-01: Hadoop job hangs with "ERROR IN CONTACTING RM"
- **Symptom:** the job stops progressing and the error repeats about every 2 seconds.
- **Cause:** the job cannot reach the resource manager. The message is a retry, not the cause.
- **Check:** search the log for `NoRouteToHostException`, then run `06_silence.sql` to find the last healthy moment.
- **Action:** escalate to the network team with host, port and times.

## KB-02: Delivery query returns more orders than exist
- **Symptom:** order counts go up after joining reviews.
- **Cause:** 547 orders have more than one review, so the join repeats them.
- **Fix:** keep the latest review with `ROW_NUMBER()`. See `07_customer_impact.sql`.

## KB-03: Error count looks too high
- **Symptom:** a word search finds 298 errors, but the log has 150.
- **Cause:** the message text also contains the word "ERROR".
- **Fix:** count the severity column. See `triage.sh`.

## KB-04: Assistant answers "REFUSED"
- **Cause:** it accepts exactly one SELECT statement. Changing data is blocked on purpose.
- **Fix:** split the request into separate SELECT queries.
