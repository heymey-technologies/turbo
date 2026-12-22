-- 047_help_images_bucket: the private Storage bucket for images attached to Help requests (up to 3 per request, 5 MB
-- each). Same pattern as post-images in 012: private, no client policy, only the API (service role) signs upload and
-- read URLs; staff see the images in Desk Support through short-lived signed links. Safe to run again.
-- Run 012 again after this file, as for every file that adds Storage objects.

BEGIN;

DO $$
BEGIN
  IF to_regclass('storage.buckets') IS NOT NULL THEN
    INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
    VALUES ('help-images', 'help-images', false, 5242880, ARRAY['image/jpeg', 'image/png', 'image/webp'])
    ON CONFLICT (id) DO UPDATE SET public = false, file_size_limit = EXCLUDED.file_size_limit,
      allowed_mime_types = EXCLUDED.allowed_mime_types;
    BEGIN
      CREATE POLICY "help_images_no_client_access" ON storage.objects AS RESTRICTIVE FOR ALL TO anon, authenticated
        USING (bucket_id <> 'help-images') WITH CHECK (bucket_id <> 'help-images');
    EXCEPTION WHEN duplicate_object THEN NULL;
    END;
  END IF;
END $$;

COMMIT;

-- Verify: one row, public = false.
SELECT id, public, file_size_limit FROM storage.buckets WHERE id = 'help-images';
