-- Incident timeline: the FIRST time each kind of problem appeared. Order matters: early = nearer the cause, late = symptom.
SELECT min(ts) AS first_seen, max(ts) AS last_seen, count(*) AS times, level,
       split_part(component, '.', -1) AS component, left(arg_min(message, ts), 170) AS first_message
FROM logs.events WHERE system = 'Hadoop' AND level <> 'INFO'
GROUP BY level, component, template ORDER BY first_seen;
