-- ======================================================================================================================
--  00_drop_everything.sql: DELETES THE WHOLE HEYMEY DATABASE. THERE IS NO UNDO.
-- ======================================================================================================================
--
--  What it removes, in the project it runs in:
--    * every table, view, sequence, function and type in the "public" schema (all accounts, progress, purchases,
--      posts, content, settings, papers pipeline data, and Prisma's "_prisma_migrations" history);
--    * HeyMey's pg_cron schedules (jobs named heymey-* and papersvc-*); other cron jobs are left alone;
--    * any pgmq queue whose name starts with "heymey" (none are created today; listed so a future one goes too);
--    * the storage policy "post_images_no_client_access".
--
--  What it never touches:
--    * Supabase-managed schemas: auth, storage, realtime, vault, extensions, graphql, net, cron, pgmq, supabase_*.
--      Objects owned by an extension are skipped even when they live in "public".
--    * Vault secrets (jobs_secret, jobs_base_url, papers_service_url). They stay, so the rebuilt jobs work at once.
--      To remove one, delete it in the Dashboard (Integrations > Vault).
--    * Supabase Auth users (auth.users) and Storage files. HeyMey does not use Supabase Auth. Storage objects cannot be
--      deleted with SQL: empty the "post-images" bucket in Dashboard > Storage if old images must go too.
--    * The "public" schema itself and its grants, so Supabase's defaults stay as they are.
--
--  BEFORE you run it (CLAUDE.md section 11: never without a fresh backup):
--    1. Take a fresh backup and check it opens. Supabase Free keeps none. With the session pooler URL (port 5432):
--         pg_dump --format=custom --no-owner --file=heymey-before-reset.dump "<session pooler URL>"
--         pg_restore --list heymey-before-reset.dump | head
--       Keep the file off your laptop too (Cloudflare R2, docs/runbooks/restore.md).
--    2. Make sure you are in the right project (staging first; production only after staging rebuilt cleanly).
--    3. Pause anything that writes: the API on Vercel and the papers service on Render.
--
--  To run: this file refuses to run until you edit ONE line. In the line below, change 'no' to 'yes-wipe-everything',
--  run the whole file in the Supabase SQL editor, then change it back. Then run infra/supabase/sql/001 ... 020 in order
--  (infra/supabase/sql/README.md).
-- ======================================================================================================================

BEGIN;

SET LOCAL heymey.confirm_reset = 'no';

DO $$
BEGIN
  IF current_setting('heymey.confirm_reset', true) IS DISTINCT FROM 'yes-wipe-everything' THEN
    RAISE EXCEPTION 'Refusing to wipe the database: set heymey.confirm_reset to yes-wipe-everything in this file first (read its header).';
  END IF;
END $$;

-- 1. Scheduled jobs (before the functions they call).
DO $$
DECLARE j record;
BEGIN
  IF to_regclass('cron.job') IS NOT NULL THEN
    FOR j IN SELECT jobname FROM cron.job WHERE jobname LIKE 'heymey-%' OR jobname LIKE 'papersvc-%' LOOP
      PERFORM cron.unschedule(j.jobname);
    END LOOP;
  END IF;
END $$;

-- 2. Queues we created (pgmq), if the extension is installed.
DO $$
DECLARE q record;
BEGIN
  IF to_regclass('pgmq.meta') IS NOT NULL THEN
    FOR q IN EXECUTE 'SELECT queue_name FROM pgmq.meta WHERE queue_name LIKE ''heymey%''' LOOP
      PERFORM pgmq.drop_queue(q.queue_name);
    END LOOP;
  END IF;
END $$;

-- 3. The storage policy (the bucket row stays; 012_rls_grants.sql re-asserts it).
DO $$
BEGIN
  IF to_regclass('storage.objects') IS NOT NULL THEN
    DROP POLICY IF EXISTS "post_images_no_client_access" ON storage.objects;
    DROP POLICY IF EXISTS "chat_images_no_client_access" ON storage.objects;
  END IF;
END $$;

-- 4. Everything in "public" that no extension owns: views, tables (with their indexes, triggers and sequences),
--    remaining sequences, functions and procedures, then types (enums).
DO $$
DECLARE r record;
BEGIN
  FOR r IN
    SELECT c.relname, c.relkind FROM pg_class c
    WHERE c.relnamespace = 'public'::regnamespace AND c.relkind IN ('v', 'm', 'r', 'p', 'f', 'S')
      AND NOT EXISTS (SELECT 1 FROM pg_depend d WHERE d.classid = 'pg_class'::regclass AND d.objid = c.oid AND d.deptype = 'e')
    ORDER BY CASE c.relkind WHEN 'v' THEN 0 WHEN 'm' THEN 1 WHEN 'S' THEN 3 ELSE 2 END
  LOOP
    -- A CASCADE earlier in the loop may already have removed this one.
    CONTINUE WHEN to_regclass(format('public.%I', r.relname)) IS NULL;
    EXECUTE format(
      CASE r.relkind WHEN 'v' THEN 'DROP VIEW public.%I CASCADE' WHEN 'm' THEN 'DROP MATERIALIZED VIEW public.%I CASCADE'
        WHEN 'S' THEN 'DROP SEQUENCE public.%I CASCADE' WHEN 'f' THEN 'DROP FOREIGN TABLE public.%I CASCADE'
        ELSE 'DROP TABLE public.%I CASCADE' END,
      r.relname);
  END LOOP;

  FOR r IN
    SELECT p.oid::regprocedure AS sig, p.prokind FROM pg_proc p
    WHERE p.pronamespace = 'public'::regnamespace
      AND NOT EXISTS (SELECT 1 FROM pg_depend d WHERE d.classid = 'pg_proc'::regclass AND d.objid = p.oid AND d.deptype = 'e')
  LOOP
    EXECUTE format(CASE r.prokind WHEN 'p' THEN 'DROP PROCEDURE %s CASCADE' WHEN 'a' THEN 'DROP AGGREGATE %s CASCADE'
      ELSE 'DROP FUNCTION %s CASCADE' END, r.sig);
  END LOOP;

  FOR r IN
    SELECT t.typname FROM pg_type t
    WHERE t.typnamespace = 'public'::regnamespace AND t.typtype IN ('e', 'd', 'c', 'r')
      AND (t.typtype <> 'c' OR (SELECT relkind FROM pg_class WHERE oid = t.typrelid) = 'c')
      AND NOT EXISTS (SELECT 1 FROM pg_depend d WHERE d.classid = 'pg_type'::regclass AND d.objid = t.oid AND d.deptype = 'e')
  LOOP
    EXECUTE format('DROP TYPE IF EXISTS public.%I CASCADE', r.typname);
  END LOOP;
END $$;

COMMIT;

-- Verify: every count must be 0.
SELECT
  (SELECT count(*) FROM pg_class c WHERE c.relnamespace = 'public'::regnamespace AND c.relkind IN ('r', 'v', 'm', 'S', 'p')
     AND NOT EXISTS (SELECT 1 FROM pg_depend d WHERE d.classid = 'pg_class'::regclass AND d.objid = c.oid AND d.deptype = 'e')) AS public_relations_left,
  (SELECT count(*) FROM pg_type t WHERE t.typnamespace = 'public'::regnamespace AND t.typtype = 'e') AS enums_left,
  (SELECT count(*) FROM pg_proc p WHERE p.pronamespace = 'public'::regnamespace
     AND NOT EXISTS (SELECT 1 FROM pg_depend d WHERE d.classid = 'pg_proc'::regclass AND d.objid = p.oid AND d.deptype = 'e')) AS functions_left;
