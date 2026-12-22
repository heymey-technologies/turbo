-- 012_rls_grants: lock the database down. Run after every table exists (after 011). Safe to run again; run it again
-- whenever a later file adds a table.
-- Why: Supabase exposes every table in "public" to anyone holding the publishable (anon) key through its Data API.
-- HeyMey never lets the app read tables directly: the Flutter app and Desk talk only to our API, the API and the papers
-- service connect with the server role, which bypasses RLS. So: RLS on every table, no policies, and no rights at all
-- for anon and authenticated, now and for objects created later.

BEGIN;

DO $$
DECLARE r record;
BEGIN
  FOR r IN SELECT tablename FROM pg_tables WHERE schemaname = 'public' LOOP
    EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY', r.tablename);
  END LOOP;
END $$;

DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'anon') AND EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'authenticated') THEN
    REVOKE ALL ON ALL TABLES    IN SCHEMA public FROM anon, authenticated;  -- tables and views
    REVOKE ALL ON ALL SEQUENCES IN SCHEMA public FROM anon, authenticated;
    REVOKE ALL ON ALL FUNCTIONS IN SCHEMA public FROM anon, authenticated;
    ALTER DEFAULT PRIVILEGES IN SCHEMA public REVOKE ALL ON TABLES    FROM anon, authenticated;
    ALTER DEFAULT PRIVILEGES IN SCHEMA public REVOKE ALL ON SEQUENCES FROM anon, authenticated;
    ALTER DEFAULT PRIVILEGES IN SCHEMA public REVOKE ALL ON FUNCTIONS FROM anon, authenticated;
  END IF;
END $$;

-- Feed images: one private Storage bucket. The API (service role) hands out short-lived signed upload and read URLs
-- for one object path each. A RESTRICTIVE policy keeps any permissive policy added later from opening the bucket to
-- the publishable key or signed-in Supabase users. Supabase also refuses files over 5 MB or of another type.
DO $$
BEGIN
  IF to_regclass('storage.buckets') IS NOT NULL THEN
    INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
    VALUES ('post-images', 'post-images', false, 5242880, ARRAY['image/jpeg', 'image/png', 'image/webp'])
    ON CONFLICT (id) DO UPDATE SET public = false, file_size_limit = EXCLUDED.file_size_limit,
      allowed_mime_types = EXCLUDED.allowed_mime_types;
    BEGIN
      CREATE POLICY "post_images_no_client_access" ON storage.objects AS RESTRICTIVE FOR ALL TO anon, authenticated
        USING (bucket_id <> 'post-images') WITH CHECK (bucket_id <> 'post-images');
    EXCEPTION WHEN duplicate_object THEN NULL;
    END;
    -- Squad chat images (r30): same pattern, its own bucket (also in 043 for databases built before it).
    INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
    VALUES ('chat-images', 'chat-images', false, 5242880, ARRAY['image/jpeg', 'image/png', 'image/webp'])
    ON CONFLICT (id) DO UPDATE SET public = false, file_size_limit = EXCLUDED.file_size_limit,
      allowed_mime_types = EXCLUDED.allowed_mime_types;
    BEGIN
      CREATE POLICY "chat_images_no_client_access" ON storage.objects AS RESTRICTIVE FOR ALL TO anon, authenticated
        USING (bucket_id <> 'chat-images') WITH CHECK (bucket_id <> 'chat-images');
    EXCEPTION WHEN duplicate_object THEN NULL;
    END;
  END IF;
END $$;

COMMIT;

-- Verify: tables_without_rls must be 0; client_table_grants must be 0 (NULL off Supabase).
SELECT
  (SELECT count(*) FROM pg_tables WHERE schemaname = 'public' AND NOT rowsecurity) AS tables_without_rls,
  (SELECT count(*) FROM information_schema.role_table_grants
     WHERE table_schema = 'public' AND grantee IN ('anon', 'authenticated')) AS client_table_grants,
  (SELECT count(*) FROM pg_tables WHERE schemaname = 'public') AS tables;
