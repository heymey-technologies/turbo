-- 014_seed_settings: reference data the app reads at run time. Run after 013. Safe to run again: every row is inserted
-- only if missing, so a value staff changed in Desk is never overwritten.
--   Product         the price list (final prices, nothing added at checkout; docs/PRICING.md; Desk Finance edits them). The domain tests in
--                   packages/domain/test/modules/billing*.spec.ts check these rows against the catalogue in code.
--   Setting         runtime settings; a missing key falls back to the default in code
--                   (packages/domain/src/modules/liveops/application/settings.ts). Rows give Desk a "last changed" trail.
--   TrophyDef       the trophy catalogue (rewards are Points only).
--   RolePermission  what each staff role may do in Desk.
--   Challenge       the Expo Challenge season used at the stall.
--   NotifyTemplate  nudge wording.
-- No user, account, post, purchase or any other personal row is seeded.

BEGIN;

-- From legacy/10_dynamic_config.sql.
INSERT INTO "Product" ("id", "kind", "title", "description", "pricePaise", "days", "sparks", "badge", "sortOrder") VALUES
  ('pro_1m',     'pro',       'Pro for 1 month',   'Unlimited practice and mocks, full reports, AI doubt help, offline packs. Does not renew on its own.', 12900, 30,   NULL, NULL,         10),
  ('pro_3m',     'pro',       'Pro for 3 months',  'Everything in Pro for 90 days. Does not renew on its own.',                                           33900, 90,   NULL, NULL,         20),
  ('pro_12m',    'pro',       'Pro for 12 months', 'Everything in Pro for 365 days. Does not renew on its own.',                                          84900, 365,  NULL, 'Best value', 30),
  ('exam_pass',  'exam_pass', 'Exam Pass',         'Pro until your exam date, up to 12 months. Pay once.',                                                42900, 365,  NULL, NULL,         40),
  ('sparks_100', 'sparks',    '100 Sparks',        'For avatar frames, themes and Map skins. Cosmetic only.',                                             2900,  NULL, 100,  NULL,         50),
  ('sparks_300', 'sparks',    '300 Sparks',        'For avatar frames, themes and Map skins. Cosmetic only.',                                             6900,  NULL, 300,  NULL,         60),
  ('sparks_800', 'sparks',    '800 Sparks',        'For avatar frames, themes and Map skins. Cosmetic only.',                                             16900, NULL, 800,  NULL,         70)
ON CONFLICT ("id") DO NOTHING;

-- From legacy/10_dynamic_config.sql.
-- Settings rows are optional: a missing key uses the default in code (packages/domain/src/modules/liveops/application/settings.ts).
-- They are inserted so Desk shows a "last changed" trail from day one.
INSERT INTO "Setting" ("key", "value") VALUES
  ('referrals.reward_points',     '100'),
  ('referrals.days_to_qualify',   '3'),
  ('referrals.monthly_cap',       '20'),
  ('referrals.claim_window_days', '14'),
  ('economy.check_in_points',     '10'),
  ('economy.check_in_xp',         '5'),
  ('chest.odds',                  '"[{\"points\":5,\"weight\":50},{\"points\":10,\"weight\":30},{\"points\":20,\"weight\":15},{\"points\":50,\"weight\":5}]"'),
  ('feed.post_max_length',        '1500'),
  ('feed.comment_max_length',     '600'),
  ('limits.level_gate',                '10'),
  ('limits.practice_daily_early',      '30'),
  ('limits.practice_daily_later',      '15'),
  ('limits.tracks_free',               '1'),
  ('limits.tracks_pro',                '3'),
  ('limits.free_pyq_years',            '2'),
  ('limits.mistakes_free',             '20'),
  ('limits.ai_doubt_free',             '3'),
  ('limits.ai_doubt_pro',              '30'),
  ('limits.squad_size_free',           '10'),
  ('limits.squad_size_pro',            '50'),
  ('boost.enabled',               '0'),
  ('boost.cost_sparks',           '50'),
  ('boost.hours',                 '24'),
  ('boost.max_live_slots',        '2'),
  ('billing.price_note',          '"The price you see is what you pay. Nothing is added at checkout. You get a receipt by email and in the app."'),
  ('billing.seller_name',         '"HeyMey Technologies"'),
  ('billing.seller_registration', '"MSME (Udyam) registration: UDYAM-TN-03-0218546"'),
  ('billing.support_email',       '"support@heymey.app"'),
  ('billing.refund_window_days',  '7'),
  ('billing.refund_max_mocks',    '3'),
  ('institutions.seat_price_paise', '0'),
  ('institutions.invite_expiry_days', '30'),
  ('institutions.max_seats_per_plan', '10000'),
  ('rooms.stun_urls',             '"stun:stun.l.google.com:19302,stun:stun1.l.google.com:19302,stun:stun.cloudflare.com:3478"'),
  ('rooms.turn_url',              '""'),
  ('rooms.turn_username',         '""'),
  ('rooms.turn_credential',       '""')
ON CONFLICT ("key") DO NOTHING;

-- From legacy/15_billing_v2.sql.
-- Recurring products. Pro autopay mirrors the prepaid Pro prices. The add-on is seeded OFF:
-- turn it on in Desk together with the setting billing.track_addon_required = 1, never one without the other.
INSERT INTO "Product" ("id", "kind", "title", "description", "pricePaise", "days", "sparks", "badge", "sortOrder", "active") VALUES
  ('pro_sub_1m', 'pro_sub', 'Pro monthly, auto-renew', 'Everything in Pro. Renews every month by UPI Autopay or card until you stop it. Stop any time in one tap.', 12900, 30, NULL, NULL, 15, true),
  ('pro_sub_3m', 'pro_sub', 'Pro every 3 months, auto-renew', 'Everything in Pro. Renews every 3 months by UPI Autopay or card until you stop it.', 33900, 90, NULL, NULL, 25, true),
  ('pro_sub_12m', 'pro_sub', 'Pro yearly, auto-renew', 'Everything in Pro. Renews every year by UPI Autopay or card until you stop it.', 84900, 365, NULL, NULL, 35, true),
  ('track_addon_1m', 'track_addon', 'Extra tracks add-on', 'Pro readiness bars and trend on your 2nd and 3rd track, not only your main one. Renews monthly until you stop it.', 4900, 30, NULL, NULL, 45, false)
ON CONFLICT ("id") DO NOTHING;

-- From legacy/15_billing_v2.sql.
INSERT INTO "Setting" ("key", "value") VALUES
  ('billing.autopay_enabled',         '1'),
  ('billing.track_addon_required',    '0'),
  ('ai.lesson_drafts_enabled',        '0'),
  ('papers.publish_figures',          '0'),
  ('institutions.max_checkout_paise', '50000000'),
  ('billing.pre_debit_notice',        '"Before each auto-renew charge, your bank or UPI app sends you a pre-debit notice at least 24 hours ahead with the amount and date. Stop auto-renew here any time; the time you have paid for stays."')
ON CONFLICT ("key") DO NOTHING;

-- From legacy/19_avatars.sql.
-- In-app updates (reworked 2026-12-03): Android apps compare build numbers. The newest GitHub build comes from the
-- release CI publishes; staff only choose whether to offer it and the oldest build that may still run (Desk, App updates).
INSERT INTO "Setting" ("key", "value") VALUES
  ('app.android.soft_update', '1'),
  ('app.android.min_build', '0'),
  ('app.android.min_version', '"0.0.0"'),
  ('app.android.release_notes', '"Fixes and small improvements."'),
  ('app.play.latest_build', '0'),
  ('app.play.min_build', '0')
ON CONFLICT ("key") DO NOTHING;
DELETE FROM "Setting" WHERE "key" = 'app.android.latest_version';

-- From legacy/22_mocks_media.sql.
-- Free plan limit, edited in Desk (Admin > Settings). Pro has no limit.
INSERT INTO "Setting" ("key", "value") VALUES
  ('limits.mocks_per_month_free', '1'),
  ('limits.stats_free_weeks', '2')
ON CONFLICT ("key") DO NOTHING;

-- R25 mock builder (025): how many mocks it keeps ready per exam, and how many full mocks are free for everyone.
INSERT INTO "Setting" ("key", "value") VALUES
  ('exam_hall.mock_target_full', '10'),
  ('exam_hall.mock_target_sectional', '5'),
  ('exam_hall.mock_free_full', '2'),
  ('exam_hall.mock_mix_easy', '20'),
  ('exam_hall.mock_mix_medium', '50'),
  ('exam_hall.mock_mix_hard', '30')
ON CONFLICT ("key") DO NOTHING;

-- Content goes live after the automatic checks, without a click (D-2026-12-30-02). 0 = wait in Desk.
INSERT INTO "Setting" ("key", "value") VALUES
  ('content.auto_publish', '1'),
  ('papers.auto_publish', '1'),
  ('exam_alerts.auto_publish', '1')
ON CONFLICT ("key") DO NOTHING;

-- From legacy/32_pricing_features.sql.
-- Pro screen (round 22): what Pro gives, one line each, edited in Desk Settings without a release.
-- Prices stay in "Product" (Desk Finance).
INSERT INTO "Setting" ("key", "value") VALUES
  ('billing.pro_features', '"Unlimited practice and full mock tests\nFull Sunday Report and readiness trend\nAI doubt help\nOffline study packs\nDetailed study statistics"')
ON CONFLICT ("key") DO NOTHING;

-- From legacy/30_social_trophies.sql.
-- The starting catalogue. Staff may change titles, thresholds and rewards later; existing rows are never overwritten.
INSERT INTO "TrophyDef" ("code", "title", "description", "hint", "tier", "criteria", "threshold", "rewardPoints", "sortOrder") VALUES
  ('first_lamp',      'First lamp lit',        'You lit your first lamp on the Study Map.',           'Pass a Lit check on any topic.',                          'bronze', 'lamps_lit',         1,  10,  10),
  ('first_gold',      'First Gold',            'A lamp of yours turned Gold.',                        'Keep a lit topic steady until it earns Gold.',            'silver', 'gold_lamps',        1,  25,  20),
  ('subject_lit',     'A whole subject lit',   'Every lamp in one subject is lit.',                   'Light every topic of one subject.',                       'silver', 'event',             1,  25,  30),
  ('first_mock',      'First mock finished',   'You finished a mock in the Exam Hall.',               'Answer at least one question in a mock and submit it.',   'bronze', 'mocks_finished',    1,  10,  40),
  ('five_study_days', 'Five study days',       'You studied on five different days.',                 'Study on five different days. They need not be in a row.', 'bronze', 'study_days',        5,  15,  50),
  ('study_days_7',    'A week of study',       'You studied on seven different days.',                'Study on seven different days.',                          'silver', 'study_days',        7,  20,  55),
  ('study_days_30',   'Thirty study days',     'You studied on thirty different days.',               'Study on thirty different days.',                         'gold',   'study_days',        30, 60,  58),
  ('lamps_10',        'Ten lamps lit',         'Ten lamps are lit on your Study Map.',                'Light ten topics.',                                       'silver', 'lamps_lit',         10, 25,  60),
  ('lamps_50',        'Fifty lamps lit',       'Fifty lamps are lit on your Study Map.',              'Light fifty topics.',                                     'gold',   'lamps_lit',         50, 50,  65),
  ('mocks_5',         'Five mocks finished',   'You finished five mocks.',                            'Finish five mocks.',                                      'silver', 'mocks_finished',    5,  25,  70),
  ('mock_score_60',   'A mock above 60%',      'You scored 60% or more in a mock.',                   'Score 60% or more in one mock.',                          'silver', 'best_mock_percent', 60, 25,  75),
  ('mock_score_80',   'A mock above 80%',      'You scored 80% or more in a mock.',                   'Score 80% or more in one mock.',                          'gold',   'best_mock_percent', 80, 50,  78),
  ('level_5',         'Level 5',               'You reached level 5.',                                'Earn XP from lessons, checks and mocks.',                 'silver', 'level',             5,  25,  80),
  ('first_post',      'First post',            'You shared your first post with other learners.',     'Write a post in the feed.',                               'bronze', 'posts',             1,  10,  90),
  ('followers_10',    'Ten followers',         'Ten learners follow you.',                            'Share useful posts. Learners choose to follow you.',      'silver', 'followers',         10, 25,  95),
  ('followers_50',    'Fifty followers',       'Fifty learners follow you.',                          'Share useful posts. Learners choose to follow you.',      'gold',   'followers',         50, 50,  98),
  ('first_referral',  'First friend invited',  'A friend you invited has started studying.',          'Invite a friend. It counts once they have studied on a few days.', 'bronze', 'referrals',  1,  20,  100),
  ('referrals_5',     'Five friends invited',  'Five friends you invited have started studying.',     'Invite friends who then study on a few days.',            'gold',   'referrals',         5,  50,  105),
  ('expo_challenge',  'Expo Challenge finished', 'You finished the Expo Challenge.',                  'Finish the Expo Challenge at the stall.',                 'bronze', 'event',             1,  0,   110)
ON CONFLICT ("code") DO NOTHING;

-- From legacy/35_desk_ops.sql.
INSERT INTO "RolePermission" ("role", "permission") VALUES
  ('SUPPORT_AGENT', 'support.tickets'), ('SUPPORT_AGENT', 'codes.redeem'),
  ('MODERATOR', 'moderation.queue'), ('MODERATOR', 'feed.moderate'),
  ('REVIEWER', 'review.queue'), ('REVIEWER', 'papers.review'),
  ('PUBLISHER', 'studio.edit'), ('PUBLISHER', 'review.queue'), ('PUBLISHER', 'challenges.questions'),
  ('CREATOR', 'studio.edit'),
  ('OPS', 'ops.alerts'), ('OPS', 'ops.flags'), ('OPS', 'growth.view'), ('OPS', 'tracks.edit'), ('OPS', 'codes.redeem'),
  ('OPS', 'challenges.manage'), ('OPS', 'challenges.questions'),
  ('FINANCE', 'finance.view'), ('FINANCE', 'finance.export'), ('FINANCE', 'finance.refund'), ('FINANCE', 'growth.view'),
  ('INSTITUTION_ADMIN', 'institutions.own'),
  ('ADMIN', 'support.tickets'), ('ADMIN', 'moderation.queue'), ('ADMIN', 'feed.moderate'), ('ADMIN', 'review.queue'),
  ('ADMIN', 'papers.review'), ('ADMIN', 'studio.edit'), ('ADMIN', 'ops.alerts'), ('ADMIN', 'ops.flags'),
  ('ADMIN', 'growth.view'), ('ADMIN', 'tracks.edit'), ('ADMIN', 'finance.view'), ('ADMIN', 'finance.export'),
  ('ADMIN', 'finance.refund'), ('ADMIN', 'institutions.manage'), ('ADMIN', 'institutions.own'),
  ('ADMIN', 'staff.manage'), ('ADMIN', 'audit.view'), ('ADMIN', 'audit.export'), ('ADMIN', 'codes.redeem'),
  ('ADMIN', 'challenges.manage'), ('ADMIN', 'challenges.questions')
ON CONFLICT DO NOTHING;

-- From legacy/35_desk_ops.sql.
INSERT INTO "Challenge" ("id", "slug", "name", "venueTag", "setName", "startsAt", "endsAt", "passPercent", "questionCount",
  "timeLimitSeconds", "blockScreenshots", "maxLeaves", "codePrefix", "status", "perExamSets")
VALUES ('019a0000-0000-7000-8000-000000000e01', 'expo-challenge', 'Expo Challenge', 'expo', 'expo-challenge-1',
  '2026-11-27 00:00:00', '2027-12-31 00:00:00', 60, 10, 200, true, 1, 'HM', 'live', true)
ON CONFLICT DO NOTHING;

-- From legacy/40_engagement.sql.
-- Default nudge templates. Staff edit the wording in Desk.
INSERT INTO "NotifyTemplate" (key, trigger, category, title, body) VALUES
  ('nudge.return_pickup', 'bored', 'study', 'Pick up where you left off', 'Your last topic was {topic}. One short session is enough to get going again.'),
  ('nudge.mock_in_progress', 'behind', 'study', 'Your mock is still open', '{mock} is where you left it. Finish it to see your score and report.'),
  ('nudge.lit_check_pending', 'motivated', 'study', 'Ready to light {topic}?', 'You finished the lesson on {topic}. A short Lit check turns its lamp on.'),
  ('nudge.recall_due', 'behind', 'study', 'Time for a quick recall', '{lamps} due for recall, starting with {topic}. A recall keeps them bright.'),
  ('nudge.exam_soon', 'uncertain', 'exam', '{exam} in {days}', '{exam} is {days} away. Today''s plan shows what to cover first.'),
  ('nudge.plan_next', 'uncertain', 'study', 'Today''s next step', '{step}, about {minutes} minutes.'),
  ('nudge.weekly_report', 'curious', 'study', 'Your week in study', 'Your Sunday report is ready: what you lit, what dimmed and what to do next.'),
  ('nudge.trophy_close', 'motivated', 'study', 'Close to {trophy}', '{remaining} more to unlock {trophy}.'),
  ('nudge.social_new', 'lonely', 'social', 'New on your profile', '{social} in the last day.')
ON CONFLICT (key) DO NOTHING;

COMMIT;

-- Verify: every count above 0.
SELECT
  (SELECT count(*) FROM "Product") AS products,
  (SELECT count(*) FROM "Setting") AS settings,
  (SELECT count(*) FROM "TrophyDef") AS trophies,
  (SELECT count(*) FROM "RolePermission") AS role_permissions,
  (SELECT count(*) FROM "Challenge") AS challenges,
  (SELECT count(*) FROM "NotifyTemplate") AS notify_templates;
