-- 00c_biggest_reads.sql: READ ONLY. The queries that send the most rows out of the database, the main cause of egress.
-- If it says pg_stat_statements does not exist, turn it on in Database > Extensions, wait a day and run it again.
SELECT calls, rows AS rows_sent, round(rows::numeric / greatest(calls, 1), 1) AS rows_per_call,
       (SELECT rolname FROM pg_roles r WHERE r.oid = s.userid) AS db_user, left(regexp_replace(query, '\s+', ' ', 'g'), 220) AS query
FROM extensions.pg_stat_statements s ORDER BY rows DESC LIMIT 30;
