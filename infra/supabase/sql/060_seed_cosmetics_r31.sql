-- 060_seed_cosmetics_r31: Pro avatar backgrounds, plus higher-tier frames and skins. Run after 018 and 059.
-- Safe to run again: rows already there are kept, so staff edits in Desk survive. Backgrounds and the two Pro frames
-- are Pro-only (free unlock rule, never priced). Legendary frame is bought with Sparks only. The collection column
-- of a background names its pattern: gradient, dots, waves, aurora, rays or grid.
-- Firewall: only unlockRule = 'sparks' items are sold for money. Games may never pay one out (FW-005).
BEGIN;

INSERT INTO "CosmeticItem"
  ("key", "kind", "name", "description", "rarity", "unlockRule", "priceSparks", "collection", "palette", "sortOrder", "proOnly")
VALUES
  ('bg_warm_dawn', 'background', 'Warm dawn', 'A soft amber sky behind your picture. Part of Pro.', 'common', 'free', NULL, 'gradient', ARRAY['#FFE2B0','#F59E0B']::text[], 300, true),
  ('bg_sea_glass', 'background', 'Sea glass', 'Cool teal that fades to mint. Part of Pro.', 'common', 'free', NULL, 'gradient', ARRAY['#BFE9E0','#2E8F8A']::text[], 310, true),
  ('bg_kolam_dots', 'background', 'Kolam dots', 'A quiet grid of dots like a doorstep kolam. Part of Pro.', 'rare', 'free', NULL, 'dots', ARRAY['#FFF4E0','#B5472B']::text[], 320, true),
  ('bg_monsoon_waves', 'background', 'Monsoon waves', 'Slow blue waves. Part of Pro.', 'rare', 'free', NULL, 'waves', ARRAY['#DCEBFA','#2563A8']::text[], 330, true),
  ('bg_night_study', 'background', 'Night study', 'A deep blue sky with soft rays of lamp light. Part of Pro.', 'epic', 'free', NULL, 'rays', ARRAY['#14213D','#F5C451']::text[], 340, true),
  ('bg_aurora_ink', 'background', 'Aurora ink', 'Slow green and blue light that drifts. Part of Pro.', 'epic', 'free', NULL, 'aurora', ARRAY['#0F2A3D','#3DDC97','#4F8CFF']::text[], 350, true),
  ('frame_lamp_crown', 'frame', 'Lamp crown', 'A gold ring with a slow shine and tiny sparks. Cosmetic only.', 'legendary', 'sparks', 150, NULL, ARRAY['#B8860B','#FFE08A','#FFF6D6']::text[], 75, false),
  ('frame_pro_ember', 'frame', 'Ember ring', 'A warm glowing ring. Part of Pro.', 'epic', 'free', NULL, NULL, ARRAY['#C2410C','#FDBA74']::text[], 76, true),
  ('skin_pro_gold_flame', 'skin', 'Gold flame lamp', 'A lamp with a bright gold flame. Part of Pro.', 'epic', 'free', NULL, NULL, ARRAY['#B8860B','#FFE08A']::text[], 135, true)
ON CONFLICT ("key") DO NOTHING;

COMMIT;
