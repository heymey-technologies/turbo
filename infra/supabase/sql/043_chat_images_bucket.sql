-- 043_chat_images_bucket: the private Storage bucket for images sent in squad chat (r30). Same pattern as post-images
-- in 012: private, 5 MB, jpeg/png/webp only, and a RESTRICTIVE policy so no permissive policy added later can open it
-- to the publishable key or signed-in Supabase users. The API (service role) hands out one short-lived signed upload
-- URL and signed read URLs per object path. Safe to run again.

BEGIN;

DO $$
BEGIN
  IF to_regclass('storage.buckets') IS NOT NULL THEN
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

-- Verify: bucket must be 1 and is_public false (NULL off Supabase).
SELECT '043_chat_images_bucket' AS file,
  CASE WHEN to_regclass('storage.buckets') IS NULL THEN NULL
       ELSE (SELECT count(*) FROM storage.buckets WHERE id = 'chat-images' AND public = false) END AS bucket;
