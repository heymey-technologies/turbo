-- Avatars and cosmetics (release 2.2). Idempotent: safe to run again.
-- 1. The catalogue lives in the database: avatars, frames, lamp skins, themes and Study Map skins, each with a kind, rarity
--    and one unlock rule (free, Points, XP level, Trophy, Season Pass, Sparks). Staff edit it in Desk (Sparks and skins).
-- 2. The account stores a catalogue key ("avatarKey"), never a URL. New accounts get a default picked from the user id.
--    Accounts that had a DiceBear seed get the same deterministic default. The old seed and style columns are dropped.
-- Firewall: only unlockRule = 'sparks' items are sold for money. Games may never pay one out (FW-005).

CREATE TABLE IF NOT EXISTS "CosmeticItem" (
    "key" TEXT NOT NULL,
    "kind" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "description" TEXT NOT NULL DEFAULT '',
    "rarity" TEXT NOT NULL DEFAULT 'common',
    "unlockRule" TEXT NOT NULL DEFAULT 'free',
    "pricePoints" INTEGER,
    "priceSparks" INTEGER,
    "minLevel" INTEGER,
    "trophyCode" TEXT,
    "seasonTag" TEXT,
    "collection" TEXT,
    "artworkUrl" TEXT,
    "bundledAsset" TEXT,
    "palette" TEXT[] DEFAULT ARRAY[]::TEXT[],
    "sortOrder" INTEGER NOT NULL DEFAULT 0,
    "active" BOOLEAN NOT NULL DEFAULT true,
    "updatedBy" UUID,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "CosmeticItem_pkey" PRIMARY KEY ("key")
);
CREATE INDEX IF NOT EXISTS "CosmeticItem_kind_active_sortOrder_idx" ON "CosmeticItem"("kind", "active", "sortOrder");

CREATE TABLE IF NOT EXISTS "UserCosmetic" (
    "userId" UUID NOT NULL,
    "itemKey" TEXT NOT NULL,
    "source" TEXT NOT NULL,
    "acquiredAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "UserCosmetic_pkey" PRIMARY KEY ("userId", "itemKey")
);
CREATE INDEX IF NOT EXISTS "UserCosmetic_itemKey_idx" ON "UserCosmetic"("itemKey");

CREATE TABLE IF NOT EXISTS "UserEquipped" (
    "userId" UUID NOT NULL,
    "kind" TEXT NOT NULL,
    "itemKey" TEXT NOT NULL,
    "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "UserEquipped_pkey" PRIMARY KEY ("userId", "kind")
);

-- Seed: the 28 avatars (free) and a starter set. Rows already there are kept.
INSERT INTO "CosmeticItem"
  ("key", "kind", "name", "description", "rarity", "unlockRule", "pricePoints", "priceSparks", "minLevel", "trophyCode", "seasonTag", "collection", "bundledAsset", "palette", "sortOrder")
VALUES
  ('f_backwards_cap_wavy', 'avatar', 'Backwards cap wavy', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'female', 'female/backwards_cap_wavy.webp', ARRAY[]::text[], 1),
  ('f_braids_diya', 'avatar', 'Braids diya', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'female', 'female/braids_diya.webp', ARRAY[]::text[], 2),
  ('f_braids_diya_deep', 'avatar', 'Braids diya deep', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'female', 'female/braids_diya_deep.webp', ARRAY[]::text[], 3),
  ('f_cornrows_diya', 'avatar', 'Cornrows diya', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'female', 'female/cornrows_diya.webp', ARRAY[]::text[], 4),
  ('f_double_puffs_headphones', 'avatar', 'Double puffs headphones', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'female', 'female/double_puffs_headphones.webp', ARRAY[]::text[], 5),
  ('f_double_puffs_jacket', 'avatar', 'Double puffs jacket', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'female', 'female/double_puffs_jacket.webp', ARRAY[]::text[], 6),
  ('f_glasses_bob', 'avatar', 'Glasses bob', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'female', 'female/glasses_bob.webp', ARRAY[]::text[], 7),
  ('f_glasses_bob_deep', 'avatar', 'Glasses bob deep', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'female', 'female/glasses_bob_deep.webp', ARRAY[]::text[], 8),
  ('f_hair_bun_vest', 'avatar', 'Hair bun vest', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'female', 'female/hair_bun_vest.webp', ARRAY[]::text[], 9),
  ('f_hair_bun_vest_deep', 'avatar', 'Hair bun vest deep', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'female', 'female/hair_bun_vest_deep.webp', ARRAY[]::text[], 10),
  ('f_ponytail_dark', 'avatar', 'Ponytail dark', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'female', 'female/ponytail_dark.webp', ARRAY[]::text[], 11),
  ('f_ponytail_light', 'avatar', 'Ponytail light', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'female', 'female/ponytail_light.webp', ARRAY[]::text[], 12),
  ('f_wavy_blonde', 'avatar', 'Wavy blonde', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'female', 'female/wavy_blonde.webp', ARRAY[]::text[], 13),
  ('f_wavy_ginger', 'avatar', 'Wavy ginger', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'female', 'female/wavy_ginger.webp', ARRAY[]::text[], 14),
  ('m_backwards_cap_deep', 'avatar', 'Backwards cap deep', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'male', 'male/backwards_cap_deep.webp', ARRAY[]::text[], 15),
  ('m_backwards_cap_headphones', 'avatar', 'Backwards cap headphones', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'male', 'male/backwards_cap_headphones.webp', ARRAY[]::text[], 16),
  ('m_beanie_shaggy', 'avatar', 'Beanie shaggy', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'male', 'male/beanie_shaggy.webp', ARRAY[]::text[], 17),
  ('m_beanie_short', 'avatar', 'Beanie short', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'male', 'male/beanie_short.webp', ARRAY[]::text[], 18),
  ('m_blonde_undercut', 'avatar', 'Blonde undercut', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'male', 'male/blonde_undercut.webp', ARRAY[]::text[], 19),
  ('m_curly_black_diya', 'avatar', 'Curly black diya', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'male', 'male/curly_black_diya.webp', ARRAY[]::text[], 20),
  ('m_curly_brown_diya', 'avatar', 'Curly brown diya', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'male', 'male/curly_brown_diya.webp', ARRAY[]::text[], 21),
  ('m_curtain_headband_diya', 'avatar', 'Curtain headband diya', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'male', 'male/curtain_headband_diya.webp', ARRAY[]::text[], 22),
  ('m_glasses_parted', 'avatar', 'Glasses parted', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'male', 'male/glasses_parted.webp', ARRAY[]::text[], 23),
  ('m_messy_dark', 'avatar', 'Messy dark', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'male', 'male/messy_dark.webp', ARRAY[]::text[], 24),
  ('m_short_braids_vest', 'avatar', 'Short braids vest', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'male', 'male/short_braids_vest.webp', ARRAY[]::text[], 25),
  ('m_short_brown', 'avatar', 'Short brown', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'male', 'male/short_brown.webp', ARRAY[]::text[], 26),
  ('m_side_part_vest', 'avatar', 'Side part vest', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'male', 'male/side_part_vest.webp', ARRAY[]::text[], 27),
  ('m_wavy_parted_sweater', 'avatar', 'Wavy parted sweater', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'male', 'male/wavy_parted_sweater.webp', ARRAY[]::text[], 28),
  ('frame_amber_ring', 'frame', 'Amber ring', 'The plain ring every profile starts with.', 'common', 'free', NULL, NULL, NULL, NULL, NULL, NULL, NULL, ARRAY['#F59E0B','#FFD36E']::text[], 10),
  ('frame_neem_leaf', 'frame', 'Neem leaf', 'A green ring that wraps your picture like leaves.', 'common', 'points', 150, NULL, NULL, NULL, NULL, NULL, NULL, ARRAY['#2F7D4F','#9BD3A8']::text[], 20),
  ('frame_kolam', 'frame', 'Kolam', 'A white and rust ring drawn like a doorstep kolam.', 'rare', 'points', 300, NULL, NULL, NULL, NULL, NULL, NULL, ARRAY['#B5472B','#F6E7D4','#B5472B']::text[], 30),
  ('frame_monsoon', 'frame', 'Monsoon blue', 'A cool ring for learners who reach level 5.', 'rare', 'xp_level', NULL, NULL, 5, NULL, NULL, NULL, NULL, ARRAY['#2563A8','#8EC5F2']::text[], 40),
  ('frame_first_lamp', 'frame', 'First lamp', 'Given for lighting your first lamp.', 'rare', 'trophy', NULL, NULL, NULL, 'first_lamp', NULL, NULL, NULL, ARRAY['#F59E0B','#FFF1C2','#F59E0B']::text[], 50),
  ('frame_gold_lamp', 'frame', 'Gold lamp', 'Given for earning your first Gold.', 'epic', 'trophy', NULL, NULL, NULL, 'first_gold', NULL, NULL, NULL, ARRAY['#B8860B','#FFE08A','#B8860B']::text[], 60),
  ('frame_midnight_oil', 'frame', 'Midnight oil', 'A deep blue and gold ring. Cosmetic only.', 'epic', 'sparks', NULL, 40, NULL, NULL, NULL, NULL, NULL, ARRAY['#1E2A5A','#F5C451']::text[], 70),
  ('frame_season_one', 'frame', 'Season one ring', 'Comes with the Season Pass when the first season opens.', 'epic', 'season_pass', NULL, NULL, NULL, NULL, 'season-1', NULL, NULL, ARRAY['#7A3E1D','#F2B66B']::text[], 80),
  ('skin_brass_lamp', 'skin', 'Brass lamp', 'The lamp every Study Map starts with.', 'common', 'free', NULL, NULL, NULL, NULL, NULL, NULL, NULL, ARRAY['#C98A1B','#FFD36E']::text[], 90),
  ('skin_clay_diya', 'skin', 'Clay diya', 'A small clay lamp with a warm, low flame.', 'common', 'points', 250, NULL, NULL, NULL, NULL, NULL, NULL, ARRAY['#B5602B','#FFB36B']::text[], 100),
  ('skin_paper_lantern', 'skin', 'Paper lantern', 'A soft lantern that glows in cream and rose.', 'rare', 'points', 500, NULL, NULL, NULL, NULL, NULL, NULL, ARRAY['#E8A0A0','#FFF3E0']::text[], 110),
  ('skin_firefly_jar', 'skin', 'Firefly jar', 'Reach level 10 to light your lamps like a jar of fireflies.', 'rare', 'xp_level', NULL, NULL, 10, NULL, NULL, NULL, NULL, ARRAY['#9ACD32','#F4F8C4']::text[], 120),
  ('skin_glass_oil', 'skin', 'Glass oil lamp', 'A clear glass lamp with a steady blue-gold flame. Cosmetic only.', 'epic', 'sparks', NULL, 60, NULL, NULL, NULL, NULL, NULL, ARRAY['#5BA8D6','#FFE08A']::text[], 130),
  ('theme_warm_paper', 'theme', 'Warm paper', 'The standard HeyMey look.', 'common', 'free', NULL, NULL, NULL, NULL, NULL, NULL, NULL, ARRAY['#FFF8EC','#F59E0B']::text[], 140),
  ('theme_filter_coffee', 'theme', 'Filter coffee', 'Browns and cream, easy on the eyes at night.', 'common', 'points', 300, NULL, NULL, NULL, NULL, NULL, NULL, ARRAY['#4A3224','#E8D5B7']::text[], 150),
  ('theme_marina_dusk', 'theme', 'Marina dusk', 'Soft blues that fade to orange.', 'rare', 'points', 600, NULL, NULL, NULL, NULL, NULL, NULL, ARRAY['#33507A','#F2A65A']::text[], 160),
  ('theme_midnight_ink', 'theme', 'Midnight ink', 'A near-black theme with ink-blue accents. Cosmetic only.', 'epic', 'sparks', NULL, 50, NULL, NULL, NULL, NULL, NULL, ARRAY['#0F1626','#6C8CD5']::text[], 170),
  ('theme_pongal_harvest', 'theme', 'Pongal harvest', 'A harvest-gold theme that comes with the Season Pass.', 'epic', 'season_pass', NULL, NULL, NULL, NULL, 'season-1', NULL, NULL, ARRAY['#F2C14E','#8C4A1F']::text[], 180),
  ('map_standard', 'map_skin', 'Standard map', 'The Study Map as it first appears.', 'common', 'free', NULL, NULL, NULL, NULL, NULL, NULL, NULL, ARRAY['#FFF8EC','#E9C46A']::text[], 190),
  ('map_hill_station', 'map_skin', 'Hill station', 'Misty green paths between your lamps.', 'rare', 'points', 400, NULL, NULL, NULL, NULL, NULL, NULL, ARRAY['#5E8C61','#DDE8D5']::text[], 200),
  ('map_old_library', 'map_skin', 'Old library', 'Shelves and warm wood. Given after five study days.', 'rare', 'trophy', NULL, NULL, NULL, 'five_study_days', NULL, NULL, NULL, ARRAY['#7B4F2C','#F3E2C7']::text[], 210),
  ('map_delta_fields', 'map_skin', 'Delta fields', 'Green rice fields and channels. Reach level 8.', 'rare', 'xp_level', NULL, NULL, 8, NULL, NULL, NULL, NULL, ARRAY['#6FA84A','#F3F0C2']::text[], 220),
  ('map_night_harbour', 'map_skin', 'Night harbour', 'A calm harbour at night, with lamps on the water. Cosmetic only.', 'epic', 'sparks', NULL, 80, NULL, NULL, NULL, NULL, NULL, ARRAY['#14213D','#FCA311']::text[], 230)
ON CONFLICT ("key") DO NOTHING;

-- Account: the avatar key.
ALTER TABLE "User" ADD COLUMN IF NOT EXISTS "avatarKey" TEXT;

-- The default avatar is the free avatar at position (hash of the user id) mod (number of free avatars), by key order.
CREATE OR REPLACE FUNCTION hm_default_avatar_key(uid UUID) RETURNS TEXT AS $$
  SELECT "key" FROM (
    SELECT "key", row_number() OVER (ORDER BY "key") - 1 AS n, count(*) OVER () AS c
    FROM "CosmeticItem" WHERE "kind" = 'avatar' AND "active" AND "unlockRule" = 'free'
  ) a
  WHERE a.n = abs(hashtext(uid::text)::bigint) % a.c
$$ LANGUAGE sql STABLE;

CREATE OR REPLACE FUNCTION hm_user_default_avatar() RETURNS trigger AS $$
BEGIN
  IF NEW."avatarKey" IS NULL THEN
    NEW."avatarKey" := hm_default_avatar_key(NEW."id");
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS "User_default_avatar" ON "User";
CREATE TRIGGER "User_default_avatar" BEFORE INSERT ON "User"
  FOR EACH ROW EXECUTE FUNCTION hm_user_default_avatar();

-- Existing accounts (DiceBear seeds and never-chosen ones) get the deterministic default. Erased accounts are skipped.
UPDATE "User" SET "avatarKey" = hm_default_avatar_key("id")
  WHERE "avatarKey" IS NULL AND "deletedAt" IS NULL;

-- DiceBear is gone: drop its columns (run after the backfill above).
ALTER TABLE "User" DROP COLUMN IF EXISTS "avatarSeed";
ALTER TABLE "User" DROP COLUMN IF EXISTS "avatarStyle";
