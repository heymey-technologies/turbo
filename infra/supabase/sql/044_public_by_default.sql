-- 044_public_by_default: accounts are public unless the learner chose private (r30). Run after 039. Safe to run again.
-- Finding: "UserSocial" has no row for an account that never touched social settings, and the app reads that as
-- public. A row is written only when the learner saves a bio or flips a privacy switch, and the app sends only the
-- field that changed. There is no "chosen" marker and no row can be told apart as "private by default", so this file
-- changes NO existing account. It only pins the column default to public for any row created from now on.

BEGIN;

ALTER TABLE "UserSocial" ALTER COLUMN "isPrivate" SET DEFAULT false;

COMMIT;

-- Preview (read only): how many accounts are private today. These were set by the learner, so they stay private.
SELECT '044_public_by_default' AS file,
       count(*) FILTER (WHERE "isPrivate") AS private_accounts,
       count(*) FILTER (WHERE NOT "isPrivate") AS public_rows,
       count(*) FILTER (WHERE "isPrivate" AND "updatedAt" > (SELECT min("updatedAt") FROM "UserSocial")) AS private_rows_edited_later
FROM "UserSocial";
