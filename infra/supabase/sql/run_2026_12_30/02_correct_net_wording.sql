-- 02_correct_net_wording.sql: corrects the wording of 15 UGC NET questions (outdated laws, census dates, a wrong death year).
-- FOUNDER ACTION. The right option of every question stays the same, so no score or learner history changes. Nothing is deleted.
-- A row changes only while it still holds the old text, so an edit made in Desk is never overwritten.
-- The old text is kept in "FocusSnapshot"; undo/UNDO_02.sql puts it back. Safe to run again.

BEGIN;
CREATE TABLE IF NOT EXISTS "FocusSnapshot" (
  "id"        BIGSERIAL PRIMARY KEY,
  "step"      TEXT NOT NULL,
  "tableName" TEXT NOT NULL,
  "rowId"     UUID NOT NULL,
  "oldValues" JSONB NOT NULL,
  "changedAt" TIMESTAMPTZ NOT NULL DEFAULT now(),
  "undoneAt"  TIMESTAMPTZ
);
ALTER TABLE "FocusSnapshot" ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE "FocusSnapshot" FROM PUBLIC;

CREATE TEMP TABLE _fix ("id" uuid PRIMARY KEY, old_stem text, new_stem text, old_expl text, new_expl text) ON COMMIT DROP;
INSERT INTO _fix VALUES
  ('5e350000-0010-4000-8000-000000000092', 'MGNREGA guarantees up to how many days of wage employment a year to a rural household that asks for it?', 'As enacted in 2005, MGNREGA guaranteed up to how many days of wage employment a year to a rural household that asks for it?', 'The Act provides at least 100 days of unskilled manual work per household in a financial year.', 'The 2005 Act promised 100 days of unskilled manual work per rural household in a financial year. Parliament passed a new rural employment law in December 2025, so read the question for the Act it names.'),
  ('5e350000-0010-4000-8000-000000000187', 'Which argument form is modus ponens?', 'Which argument form is modus ponens?', 'Modus ponens affirms the antecedent to conclude the consequent; the first option is modus tollens.', 'Modus ponens affirms the antecedent to conclude the consequent; denying the consequent to deny the antecedent is modus tollens.'),
  ('5e350000-0011-4000-8000-000000000045', 'Noticing your own name in a conversation you were ignoring at a party illustrates:', 'Noticing your own name in a conversation you were ignoring at a party illustrates:', 'The cocktail party effect, studied by Cherry, shows that personally relevant information can break through selective attention.', 'Colin Cherry described the cocktail party problem in 1953. Neville Moray showed in 1959 that a person''s own name can break through from the message they are ignoring.'),
  ('5e350000-0011-4000-8000-000000000131', 'The Census of India is conducted:', 'By long practice, the Census of India is meant to be conducted:', 'India has held a decennial census since 1881.', 'India held a census every ten years from 1881 to 2011. The census due in 2021 was postponed.'),
  ('5e350000-0012-4000-8000-000000000062', 'The first synchronous census of India was held in:', 'The first synchronous census of India was held in:', 'The 1881 census covered British India on a single date, and one has been held every ten years since.', 'The 1881 census was the first taken across the country at one time. A census followed every ten years up to 2011, and the one due in 2021 was postponed.'),
  ('5e350000-0013-4000-8000-000000000065', 'The Mahatma Gandhi National Rural Employment Guarantee Act was passed in:', 'The Mahatma Gandhi National Rural Employment Guarantee Act was passed in:', 'MGNREGA, passed in 2005, promises up to 100 days of wage work a year to rural households that ask for it.', 'MGNREGA, passed in 2005, promised 100 days of wage work a year to rural households that asked for it. Parliament passed a new rural employment law in December 2025.'),
  ('5e350000-0013-4000-8000-000000000068', 'The Employees'' State Insurance Act, a social security law, was enacted in:', 'The Employees'' State Insurance Act, a social security law, was enacted in:', 'The ESI Act 1948 provides medical and cash benefits to covered employees.', 'The ESI Act 1948 gave medical and cash benefits to covered employees. Its provisions are now part of the Code on Social Security, 2020.'),
  ('5e350000-0013-4000-8000-000000000098', 'The Factories Act that requires welfare officers in large factories was enacted in:', 'The Factories Act that required welfare officers in large factories was enacted in:', 'The Factories Act 1948 requires a welfare officer in factories above a stated size, which opened a role for industrial social workers.', 'The Factories Act 1948 required a welfare officer in factories with 500 or more workers, which opened a role for industrial social workers. Its subject is now covered by the Occupational Safety, Health and Working Conditions Code, 2020.'),
  ('5e350000-0013-4000-8000-000000000112', '''On War'' was written by:', '''On War'' was written by:', 'Clausewitz''s On War was published after his death in 1832.', 'Clausewitz died in 1831. His wife, Marie von Clausewitz, had On War published from 1832.'),
  ('5e350000-0014-4000-8000-000000000164', 'MGNREGA guarantees a rural household how many days of wage employment a year?', 'Under the 2005 Act as passed, MGNREGA guaranteed a rural household how many days of wage employment a year?', 'The Act guarantees up to 100 days of unskilled manual work per rural household that asks for it.', 'The 2005 Act guaranteed 100 days of unskilled manual work a year to each rural household that asked for it. Parliament passed a new rural employment law in December 2025.'),
  ('5e350000-0015-4000-8000-000000000126', 'The Industrial Disputes Act, 1947 mainly provides for:', 'The Industrial Disputes Act, 1947 mainly provided for:', 'The Act sets up machinery such as conciliation, courts and tribunals to resolve disputes.', 'The Act set up machinery such as conciliation, courts and tribunals to resolve disputes. Its subject is now covered by the Industrial Relations Code, 2020.'),
  ('5e350000-0015-4000-8000-000000000127', 'The Trade Unions Act, 1926 provides for:', 'The Trade Unions Act, 1926 provided for:', 'The Act lays down how trade unions are registered and the rights and liabilities of registered unions.', 'The Act laid down how trade unions were registered and the rights and liabilities of registered unions. Its subject is now covered by the Industrial Relations Code, 2020.'),
  ('5e350000-0015-4000-8000-000000000200', 'The loan categories under the Pradhan Mantri MUDRA Yojana are:', 'The three original loan categories under the Pradhan Mantri MUDRA Yojana are:', 'MUDRA loans are grouped by stage of the business as Shishu, Kishor and Tarun.', 'MUDRA loans were first grouped by size and stage of the business as Shishu, Kishor and Tarun. A fourth category, Tarun Plus, was added in 2024.'),
  ('5e350000-0017-4000-8000-000000000102', 'Course in General Linguistics, the foundation of modern structural linguistics, was compiled from lectures by:', 'Course in General Linguistics, the foundation of modern structural linguistics, was compiled from lectures by:', 'Saussure''s students published the book after his death in 1916.', 'Saussure died in 1913. His colleagues Charles Bally and Albert Sechehaye compiled the book from students'' notes and published it in 1916.'),
  ('5e350000-0017-4000-8000-000000000171', 'The four major language families of India are:', 'The four major language groups of India are:', 'These four families cover the great majority of Indian languages.', 'These four groups cover the great majority of Indian languages. Indo-Aryan is a branch of the Indo-European family, and Tibeto-Burman is a branch of Sino-Tibetan.');

CREATE TEMP TABLE _rows ON COMMIT DROP AS
SELECT v."id", f.new_stem, f.new_expl, v."stem", v."explanationMarkdown"
FROM _fix f JOIN "Question" q ON q."id" = f."id" JOIN "QuestionVersion" v ON v."questionId" = q."id" AND v."version" = q."currentVersion"
WHERE v."stem" = f.old_stem AND v."explanationMarkdown" = f.old_expl;

INSERT INTO "FocusSnapshot" ("step", "tableName", "rowId", "oldValues")
SELECT 'wording', 'QuestionVersion', "id", jsonb_build_object('stem', "stem", 'explanationMarkdown', "explanationMarkdown", 'newStem', new_stem, 'newExplanation', new_expl) FROM _rows;
UPDATE "QuestionVersion" v SET "stem" = r.new_stem, "explanationMarkdown" = r.new_expl FROM _rows r WHERE r."id" = v."id";
COMMIT;

-- Result: corrected 15 (fewer means a question was already edited in Desk, or is not in this database).
SELECT count(*) AS corrected FROM "FocusSnapshot" WHERE "step" = 'wording' AND "undoneAt" IS NULL;
