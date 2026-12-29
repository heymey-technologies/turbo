-- 00d_what_uses_space.sql: READ ONLY. Database tables and Storage buckets by size.
-- For the "papers" bucket it also counts PDFs that are safely on Cloudinary too. Empty that bucket only when not_on_cloudinary is 0.
SELECT 'bucket' AS kind, o.bucket_id AS name, pg_size_pretty(sum((o.metadata ->> 'size')::bigint)) AS size, count(*) AS items,
       CASE WHEN o.bucket_id = 'papers' THEN count(*) FILTER (WHERE NOT EXISTS (SELECT 1 FROM public."PaperFile" p
         WHERE p."sha256" || '.pdf' = o.name AND p."storageUrl" LIKE '%cloudinary.com%')) END AS not_on_cloudinary, sum((o.metadata ->> 'size')::bigint) AS bytes
FROM storage.objects o GROUP BY o.bucket_id
UNION ALL
(SELECT 'table', c.relname, pg_size_pretty(pg_total_relation_size(c.oid)), c.reltuples::bigint, NULL, pg_total_relation_size(c.oid)
 FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace WHERE n.nspname = 'public' AND c.relkind = 'r' ORDER BY 6 DESC LIMIT 25)
ORDER BY kind, bytes DESC;
