-- Distracting apps list for Focus blocking (CLAUDE.md section 10a, item 10). Idempotent: safe to run twice.
-- Run in the Supabase SQL editor AFTER a fresh backup (staging first).

CREATE TABLE IF NOT EXISTS "DistractingApp" (
    "packageName" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "category" TEXT NOT NULL,
    "defaultBlocked" BOOLEAN NOT NULL DEFAULT true,
    "active" BOOLEAN NOT NULL DEFAULT true,
    "updatedBy" TEXT,
    "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "DistractingApp_pkey" PRIMARY KEY ("packageName")
);

CREATE INDEX IF NOT EXISTS "DistractingApp_active_idx" ON "DistractingApp"("active");

ALTER TABLE "DistractingApp" ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON "DistractingApp" FROM anon, authenticated;

-- Seed: an open starting list of well-known Android package names. Chat apps are listed but not blocked by default,
-- because people use them for family and study groups. Staff edit the list in Desk; rows already there are kept.
INSERT INTO "DistractingApp" ("packageName", "name", "category", "defaultBlocked") VALUES
  ('com.instagram.android', 'Instagram', 'social', true),
  ('com.instagram.lite', 'Instagram Lite', 'social', true),
  ('com.instagram.barcelona', 'Threads', 'social', true),
  ('com.facebook.katana', 'Facebook', 'social', true),
  ('com.facebook.lite', 'Facebook Lite', 'social', true),
  ('com.snapchat.android', 'Snapchat', 'social', true),
  ('com.twitter.android', 'X', 'social', true),
  ('com.reddit.frontpage', 'Reddit', 'social', true),
  ('com.pinterest', 'Pinterest', 'social', true),
  ('in.mohalla.sharechat', 'ShareChat', 'social', true),
  ('in.mohalla.video', 'Moj', 'social', true),
  ('com.eterno.shortvideos', 'Josh', 'social', true),
  ('com.tumblr', 'Tumblr', 'social', true),
  ('com.google.android.youtube', 'YouTube', 'video', true),
  ('com.netflix.mediaclient', 'Netflix', 'video', true),
  ('in.startv.hotstar', 'JioHotstar', 'video', true),
  ('com.amazon.avod.thirdpartyclient', 'Prime Video', 'video', true),
  ('com.mxtech.videoplayer.ad', 'MX Player', 'video', true),
  ('com.graymatrix.did', 'ZEE5', 'video', true),
  ('com.sonyliv', 'Sony LIV', 'video', true),
  ('tv.twitch.android.app', 'Twitch', 'video', true),
  ('com.dts.freefireth', 'Free Fire', 'games', true),
  ('com.dts.freefiremax', 'Free Fire MAX', 'games', true),
  ('com.pubg.imobile', 'BGMI', 'games', true),
  ('com.supercell.clashofclans', 'Clash of Clans', 'games', true),
  ('com.supercell.clashroyale', 'Clash Royale', 'games', true),
  ('com.supercell.brawlstars', 'Brawl Stars', 'games', true),
  ('com.king.candycrushsaga', 'Candy Crush Saga', 'games', true),
  ('com.ludo.king', 'Ludo King', 'games', true),
  ('com.activision.callofduty.shooter', 'Call of Duty: Mobile', 'games', true),
  ('com.kiloo.subwaysurf', 'Subway Surfers', 'games', true),
  ('com.mojang.minecraftpe', 'Minecraft', 'games', true),
  ('com.roblox.client', 'Roblox', 'games', true),
  ('com.miniclip.eightballpool', '8 Ball Pool', 'games', true),
  ('com.flipkart.android', 'Flipkart', 'shopping', true),
  ('in.amazon.mShop.android.shopping', 'Amazon', 'shopping', true),
  ('com.myntra.android', 'Myntra', 'shopping', true),
  ('com.meesho.supply', 'Meesho', 'shopping', true),
  ('com.ril.ajio', 'AJIO', 'shopping', true),
  ('com.whatsapp', 'WhatsApp', 'chat', false),
  ('com.whatsapp.w4b', 'WhatsApp Business', 'chat', false),
  ('org.telegram.messenger', 'Telegram', 'chat', false),
  ('com.discord', 'Discord', 'chat', false),
  ('com.facebook.orca', 'Messenger', 'chat', false)
ON CONFLICT ("packageName") DO NOTHING;
