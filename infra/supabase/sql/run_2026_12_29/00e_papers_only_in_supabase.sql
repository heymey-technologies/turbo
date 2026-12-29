-- 00e_papers_only_in_supabase.sql: READ ONLY. The PDFs in the "papers" bucket that have no copy on Cloudinary, and what still uses them.
-- used_by_app = no: no record points at this file, so nothing in the app or Desk can open it.
SELECT o.name AS file, pg_size_pretty((o.metadata ->> 'size')::bigint) AS size,
       CASE WHEN f."id" IS NULL THEN 'no' ELSE 'yes' END AS used_by_app,
       split_part(split_part(f."storageUrl", '://', 2), '/', 1) AS stored_at, f."title", f."sourceUrl" AS official_address
FROM storage.objects o LEFT JOIN public."PaperFile" f ON f."sha256" || '.pdf' = o.name
WHERE o.bucket_id = 'papers' AND coalesce(f."storageUrl", '') NOT LIKE '%cloudinary.com%'
ORDER BY used_by_app DESC, (o.metadata ->> 'size')::bigint DESC;
