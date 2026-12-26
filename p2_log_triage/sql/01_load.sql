-- Four systems, four timestamp formats -> one clean table.
CREATE SCHEMA IF NOT EXISTS logs;
CREATE OR REPLACE TABLE logs.events AS
SELECT 'Hadoop' AS system, LineId::INT AS line_id,
       strptime(Date || ' ' || Time, '%Y-%m-%d %H:%M:%S,%g') AS ts, Level AS level, Component AS component, Content AS message, EventTemplate AS template
FROM read_csv('data/Hadoop_2k.log_structured.csv', header = true, all_varchar = true)
UNION ALL
SELECT 'Zookeeper', LineId::INT, strptime(Date || ' ' || Time, '%Y-%m-%d %H:%M:%S,%g'), Level, Component, Content, EventTemplate
FROM read_csv('data/Zookeeper_2k.log_structured.csv', header = true, all_varchar = true)
UNION ALL
SELECT 'HDFS', LineId::INT, strptime(Date || lpad(Time, 6, '0'), '%y%m%d%H%M%S'), Level, Component, Content, EventTemplate
FROM read_csv('data/HDFS_2k.log_structured.csv', header = true, all_varchar = true)
UNION ALL
SELECT 'OpenStack', LineId::INT, strptime(Date || ' ' || Time, '%Y-%m-%d %H:%M:%S.%g'), replace(Level, 'WARNING', 'WARN'), Component, Content, EventTemplate
FROM read_csv('data/OpenStack_2k.log_structured.csv', header = true, all_varchar = true);
