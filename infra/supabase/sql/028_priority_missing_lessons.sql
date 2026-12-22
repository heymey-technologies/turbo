-- 028: lessons for the 23 TNPSC / CA / CS / UPSC / TET / TRB topics that had none. They arrive in review.
-- Safe to run again.
BEGIN;
INSERT INTO "Lesson" ("id","topicId","version","title","bodyMarkdown","readingMinutes","sourceCitation","status","createdAt","updatedAt")
SELECT 'b267156c-78c7-5534-a2fe-4284e5698362', t."id", 1, 'Answer writing basics', '# Answer writing basics

## What it is
A Mains answer is a short, organised argument written against the clock. The examiner rewards an answer that does exactly what the question asks.

## Key ideas
- Read the directive word first: discuss, examine, analyse, critically evaluate and comment ask for different things.
- Use a short introduction, a body with sub-headings and a brief way forward.
- One idea per point, supported by a fact, an Article, a report or an example you are sure of.
- Keep to the word limit and give each question its share of time.

## Example
Question: "Examine the role of local bodies in rural development." Introduce the 73rd Amendment, list what Panchayats do, show the limits (funds, functions, functionaries), then suggest improvements.

## Common trap
Writing everything you know about the topic instead of answering the question.

## Exam tip
Spend the first minute noting four or five points before you write.
', 2, 'HeyMey original study note.', 'in_review', now(), now()
FROM "Topic" t WHERE t."id" = 'c15fc90f-bc15-7bb2-8262-1b191f147a26' AND NOT EXISTS (SELECT 1 FROM "Lesson" l WHERE l."topicId" = t."id") ON CONFLICT ("id") DO NOTHING;
INSERT INTO "Lesson" ("id","topicId","version","title","bodyMarkdown","readingMinutes","sourceCitation","status","createdAt","updatedAt")
SELECT '4abca0d7-6d87-5c56-8fd7-383e6de715a4', t."id", 1, 'Essay writing', '# Essay writing

## What it is
The essay paper tests how you think about a theme, how well you organise it and how clearly you write.

## Key ideas
- Break the topic into its key words and decide what it is really asking.
- Choose one central line of argument.
- Look at it from several sides: social, economic, political, ethical, historical and environmental.
- Give the other view fairly before you conclude.
- Link paragraphs so each one follows from the last.

## Example
For a theme such as technology and society, open with a short, real everyday situation, set out benefits and risks, then argue what makes technology serve people.

## Common trap
A list of facts with headings but no argument.

## Exam tip
Plan for about 15 minutes before writing and keep the conclusion tied to your opening.
', 2, 'HeyMey original study note.', 'in_review', now(), now()
FROM "Topic" t WHERE t."id" = 'd1cbf577-9975-7f6c-87af-6a3412d65506' AND NOT EXISTS (SELECT 1 FROM "Lesson" l WHERE l."topicId" = t."id") ON CONFLICT ("id") DO NOTHING;
INSERT INTO "Lesson" ("id","topicId","version","title","bodyMarkdown","readingMinutes","sourceCitation","status","createdAt","updatedAt")
SELECT '021e390f-547e-53eb-aaf0-90df07f8e778', t."id", 1, 'Ethics, integrity and aptitude', '# Ethics, integrity and aptitude

## What it is
This paper asks how a public servant should think and act when values pull in different directions.

## Key ideas
- Ethics deals with what is right; integrity is doing it consistently, even unobserved.
- Core civil service values include impartiality, objectivity, accountability, empathy and dedication to public service.
- Emotional intelligence means recognising and managing your own and others'' feelings.
- In case studies, name the stakeholders, the dilemma, the options and their results.

## Example
An officer is pressed to speed up a relative''s file. The fair course is to declare the conflict of interest and let the file follow the normal queue.

## Common trap
Choosing an extreme option, or giving a moral speech with no practical action.

## Exam tip
Define the term, give one real-life style example, then apply it.
', 2, 'HeyMey original study note.', 'in_review', now(), now()
FROM "Topic" t WHERE t."id" = 'a9672b84-c243-7d7f-89c5-1a707f28d725' AND NOT EXISTS (SELECT 1 FROM "Lesson" l WHERE l."topicId" = t."id") ON CONFLICT ("id") DO NOTHING;
INSERT INTO "Lesson" ("id","topicId","version","title","bodyMarkdown","readingMinutes","sourceCitation","status","createdAt","updatedAt")
SELECT '7b7aec35-16d6-5ecc-bec4-1f1b31811a6f', t."id", 1, 'Governance and social justice', '# Governance and social justice

## What it is
Governance is how public decisions are made and carried out. Social justice is fair access to rights and opportunities, especially for disadvantaged groups.

## Key ideas
- Good governance: transparency, accountability, participation, rule of law, responsiveness.
- The Right to Information Act, 2005 supports transparency.
- The Directive Principles (Part IV) guide the state towards welfare.
- Policy answers should cover design, delivery, finance and feedback.

## Example
Social audit under rural employment work lets villagers check records against what was actually done.

## Common trap
Praising or attacking a scheme without saying who it serves and what blocks delivery.

## Exam tip
End with two or three practical reforms, not a general hope.
', 2, 'HeyMey original study note.', 'in_review', now(), now()
FROM "Topic" t WHERE t."id" = '6f99f472-5446-7a04-8300-7ad5e3fb43d0' AND NOT EXISTS (SELECT 1 FROM "Lesson" l WHERE l."topicId" = t."id") ON CONFLICT ("id") DO NOTHING;
INSERT INTO "Lesson" ("id","topicId","version","title","bodyMarkdown","readingMinutes","sourceCitation","status","createdAt","updatedAt")
SELECT '9fef6011-f7c0-5231-a26e-4828923ab1a5', t."id", 1, 'Indian society', '# Indian society

## What it is
This area studies the structure of Indian society and how it is changing.

## Key ideas
- Diversity of language, religion, region and custom.
- Institutions such as family, caste and village community.
- Processes: urbanisation, globalisation, modernisation and migration.
- Issues: gender inequality, poverty, communalism and regionalism.

## Example
Urban migration can raise a family''s income while weakening the support that a joint family gave to children and the elderly.

## Common trap
Treating a community or region as if everyone in it were the same.

## Exam tip
Show both continuity and change in one answer.
', 2, 'HeyMey original study note.', 'in_review', now(), now()
FROM "Topic" t WHERE t."id" = '8322e01a-ea5f-791c-868f-92553b9212a8' AND NOT EXISTS (SELECT 1 FROM "Lesson" l WHERE l."topicId" = t."id") ON CONFLICT ("id") DO NOTHING;
INSERT INTO "Lesson" ("id","topicId","version","title","bodyMarkdown","readingMinutes","sourceCitation","status","createdAt","updatedAt")
SELECT '42cf5888-4eb5-5a89-b4fc-fcd873424ff5', t."id", 1, 'Internal security and disaster management', '# Internal security and disaster management

## What it is
Internal security protects people and institutions inside the country. Disaster management reduces harm from natural and human-made events.

## Key ideas
- Security challenges include extremism, terrorism, organised crime, cyber attacks and money laundering.
- The Disaster Management Act, 2005 set up the NDMA, chaired by the Prime Minister.
- The cycle: prevention and mitigation, preparedness, response, recovery.
- The NDRF is the specialised response force.

## Example
For cyclones: early warning, shelters and drills before; rescue and relief during; restoring homes and livelihoods after.

## Common trap
Writing only about rescue and ignoring prevention.

## Exam tip
A small cycle diagram earns clarity quickly.
', 2, 'HeyMey original study note.', 'in_review', now(), now()
FROM "Topic" t WHERE t."id" = '2752158c-bae1-73c1-878e-e06d441b255a' AND NOT EXISTS (SELECT 1 FROM "Lesson" l WHERE l."topicId" = t."id") ON CONFLICT ("id") DO NOTHING;
INSERT INTO "Lesson" ("id","topicId","version","title","bodyMarkdown","readingMinutes","sourceCitation","status","createdAt","updatedAt")
SELECT '2e8fb908-e2f5-561e-bb28-dd945198fc71', t."id", 1, 'International relations', '# International relations

## What it is
International relations studies how India deals with other countries and global organisations.

## Key ideas
- Aims of foreign policy: security, development, strategic autonomy.
- Panchsheel (1954) sets out five principles of peaceful coexistence.
- Neighbourhood ties cover trade, water, borders and connectivity.
- Groupings include the United Nations, SAARC, BIMSTEC, BRICS and the G20.

## Example
A water-sharing question needs the treaty position, each side''s interest and a cooperative way forward.

## Common trap
Quoting recent events from memory without checking them.

## Exam tip
Answer from India''s interest while stating the partner''s concern fairly.
', 2, 'HeyMey original study note.', 'in_review', now(), now()
FROM "Topic" t WHERE t."id" = '5dfe47b9-b3c4-7b66-8c9a-4256eafc49eb' AND NOT EXISTS (SELECT 1 FROM "Lesson" l WHERE l."topicId" = t."id") ON CONFLICT ("id") DO NOTHING;
INSERT INTO "Lesson" ("id","topicId","version","title","bodyMarkdown","readingMinutes","sourceCitation","status","createdAt","updatedAt")
SELECT 'f0bc4e0c-3700-5c0c-8904-bb4c06ef912d', t."id", 1, 'Mains answer writing practice', '# Mains answer writing practice

## What it is
Regular timed practice turns knowledge into marks.

## Key ideas
- Write one or two answers a day under a time limit.
- Check: did I follow the directive word, stay within words and give evidence?
- Rewrite your weakest answer after a day.
- Practise previous papers published by the exam body.

## Example
Set a timer for 7 to 9 minutes, write a 150-word answer, then mark where you drifted from the question.

## Common trap
Reading model answers without writing your own.

## Exam tip
Keep a notebook of facts and examples that fit many questions.
', 2, 'HeyMey original study note.', 'in_review', now(), now()
FROM "Topic" t WHERE t."id" = '521adaaa-016d-77ee-84bf-04e85624e640' AND NOT EXISTS (SELECT 1 FROM "Lesson" l WHERE l."topicId" = t."id") ON CONFLICT ("id") DO NOTHING;
INSERT INTO "Lesson" ("id","topicId","version","title","bodyMarkdown","readingMinutes","sourceCitation","status","createdAt","updatedAt")
SELECT '5a6fe4c1-a201-5f78-8531-de6f9d7328ad', t."id", 1, 'Optional subject planning', '# Optional subject planning

## What it is
Where an exam has an optional subject, choosing and planning it well matters because it carries many marks. Check the current notification to see whether your exam has one.

## Key ideas
- Prefer a subject you understand and can study for months.
- Read the official syllabus and recent papers before deciding.
- Check that you can get reliable books and practise answers.
- Split the syllabus into weekly units with revision.

## Example
Shortlist two subjects, read three years of papers for each and attempt a few questions before choosing.

## Common trap
Choosing only because someone else scored well in it.

## Exam tip
Decide early and avoid switching late.
', 2, 'HeyMey original study note.', 'in_review', now(), now()
FROM "Topic" t WHERE t."id" = '62406405-6e34-7ebe-8acc-f7a22fea19fd' AND NOT EXISTS (SELECT 1 FROM "Lesson" l WHERE l."topicId" = t."id") ON CONFLICT ("id") DO NOTHING;
INSERT INTO "Lesson" ("id","topicId","version","title","bodyMarkdown","readingMinutes","sourceCitation","status","createdAt","updatedAt")
SELECT '60d21479-daf2-5a21-94a4-1cb96f12f211', t."id", 1, 'How to study appointments', '# How to study appointments

## What it is
Questions ask who holds a post. Names change, so this lesson teaches how posts are filled. Learn current holders from official sources close to your exam.

## Key ideas
- The President appoints the Prime Minister, Governors, Supreme Court judges and the Chief Election Commissioner as the law provides.
- The Governor appoints the Chief Minister.
- Record each appointment as: person, post, date, source.

## Example
The Comptroller and Auditor General is appointed by the President under Article 148.

## Common trap
Memorising a name from an old list.

## Exam tip
Use PIB releases and the Gazette to confirm current holders.
', 2, 'HeyMey original study note.', 'in_review', now(), now()
FROM "Topic" t WHERE t."id" = '40bf75d7-f4df-73ac-8711-c822ef5fae01' AND NOT EXISTS (SELECT 1 FROM "Lesson" l WHERE l."topicId" = t."id") ON CONFLICT ("id") DO NOTHING;
INSERT INTO "Lesson" ("id","topicId","version","title","bodyMarkdown","readingMinutes","sourceCitation","status","createdAt","updatedAt")
SELECT '3d0953a2-3740-5a1c-8804-7430a6f9ae60', t."id", 1, 'Awards and honours', '# Awards and honours

## What it is
Awards questions test the field of an award and who gives it. Check this year''s winners on official sources.

## Key ideas
- Bharat Ratna is India''s highest civilian award.
- Padma Vibhushan, Padma Bhushan and Padma Shri follow it.
- Param Vir Chakra is the highest wartime gallantry award; Ashoka Chakra is the highest in peacetime.
- Jnanpith honours Indian literature; Dadasaheb Phalke honours cinema.

## Example
Memory hook: Param Vir for war, Ashoka for peace.

## Common trap
Mixing up the Sahitya Akademi Award with the Jnanpith Award.

## Exam tip
Group awards by field before learning winners.
', 2, 'HeyMey original study note.', 'in_review', now(), now()
FROM "Topic" t WHERE t."id" = '5983cc02-81ea-7e17-8518-80920d4a4f41' AND NOT EXISTS (SELECT 1 FROM "Lesson" l WHERE l."topicId" = t."id") ON CONFLICT ("id") DO NOTHING;
INSERT INTO "Lesson" ("id","topicId","version","title","bodyMarkdown","readingMinutes","sourceCitation","status","createdAt","updatedAt")
SELECT 'd1d0c677-ba64-5567-baa2-aa350ba67e70', t."id", 1, 'Books and authors', '# Books and authors

## What it is
Questions match a work with its author.

## Key ideas
- Arthashastra: Kautilya.
- The Discovery of India: Jawaharlal Nehru.
- Gitanjali: Rabindranath Tagore.
- Annihilation of Caste: B. R. Ambedkar.
- Thirukkural: Thiruvalluvar.
- The Story of My Experiments with Truth: M. K. Gandhi.

## Example
Make two-column flash cards: work on one side, author on the other.

## Common trap
Confusing a translator with the author.

## Exam tip
Add recent books only from reliable, dated sources.
', 2, 'HeyMey original study note.', 'in_review', now(), now()
FROM "Topic" t WHERE t."id" = '40089de6-fee1-74f7-84e5-e39631c64344' AND NOT EXISTS (SELECT 1 FROM "Lesson" l WHERE l."topicId" = t."id") ON CONFLICT ("id") DO NOTHING;
INSERT INTO "Lesson" ("id","topicId","version","title","bodyMarkdown","readingMinutes","sourceCitation","status","createdAt","updatedAt")
SELECT '677d908e-782f-58c3-b02a-2a918fe8dae8', t."id", 1, 'How to study government schemes', '# How to study government schemes

## What it is
Scheme questions ask about the purpose, the ministry and who benefits. Details change, so confirm them on the official scheme page.

## Key ideas
- Note for each scheme: aim, beneficiary, ministry, funding pattern, launch year.
- Central sector schemes are fully funded by the Union.
- Centrally sponsored schemes share cost with the states.
- Group schemes by theme: health, education, farming, work, housing.

## Example
MGNREGA (2005) gives a legal guarantee of wage employment to rural households whose adults volunteer for unskilled manual work.

## Common trap
Learning only the scheme name.

## Exam tip
Revise by theme and compare schemes with similar aims.
', 2, 'HeyMey original study note.', 'in_review', now(), now()
FROM "Topic" t WHERE t."id" = '2176e004-21f6-7cc0-87ba-2596a8dfcf22' AND NOT EXISTS (SELECT 1 FROM "Lesson" l WHERE l."topicId" = t."id") ON CONFLICT ("id") DO NOTHING;
INSERT INTO "Lesson" ("id","topicId","version","title","bodyMarkdown","readingMinutes","sourceCitation","status","createdAt","updatedAt")
SELECT 'c5557a37-516e-5f92-a7d4-cec3a4588d48', t."id", 1, 'Important days', '# Important days

## What it is
Some days have fixed dates and are asked often.

## Key ideas
- 12 January: National Youth Day.
- 26 January: Republic Day.
- 28 February: National Science Day.
- 8 March: International Women''s Day.
- 22 April: Earth Day.
- 5 June: World Environment Day.
- 5 September: Teachers'' Day.
- 26 November: Constitution Day.
- 10 December: Human Rights Day.

## Example
Hook: National Science Day marks C. V. Raman''s announcement of the Raman Effect.

## Common trap
Mixing up Constitution Day (adoption, 1949) with Republic Day (commencement, 1950).

## Exam tip
Learn the person or event behind the day.
', 2, 'HeyMey original study note.', 'in_review', now(), now()
FROM "Topic" t WHERE t."id" = '25824ab3-a5aa-71e9-878b-91796230c103' AND NOT EXISTS (SELECT 1 FROM "Lesson" l WHERE l."topicId" = t."id") ON CONFLICT ("id") DO NOTHING;
INSERT INTO "Lesson" ("id","topicId","version","title","bodyMarkdown","readingMinutes","sourceCitation","status","createdAt","updatedAt")
SELECT '7db1cd93-0cba-535f-b2e0-53b89e07ec11', t."id", 1, 'How to study international events', '# How to study international events

## What it is
Questions cover summits, agreements and organisations. Learn the lasting facts first, then add dated events from reliable sources.

## Key ideas
- United Nations: founded 1945, headquarters in New York.
- WHO: Geneva. IMF and World Bank: Washington, D.C.
- UNESCO: Paris.
- For each event note: who, where, when, outcome and India''s role.

## Example
The Paris Agreement on climate change was adopted in 2015.

## Common trap
Trusting forwarded messages as news.

## Exam tip
Make one short monthly page of events with sources.
', 2, 'HeyMey original study note.', 'in_review', now(), now()
FROM "Topic" t WHERE t."id" = 'b6712ed2-5606-745d-8bb1-de7bccf6b027' AND NOT EXISTS (SELECT 1 FROM "Lesson" l WHERE l."topicId" = t."id") ON CONFLICT ("id") DO NOTHING;
INSERT INTO "Lesson" ("id","topicId","version","title","bodyMarkdown","readingMinutes","sourceCitation","status","createdAt","updatedAt")
SELECT 'aacb2bb8-9e2e-5d67-b855-996b873834df', t."id", 1, 'Monthly current affairs review', '# Monthly current affairs review

## What it is
A monthly review stops news from fading before the exam.

## Key ideas
- Collect from official sources such as PIB and government releases.
- Sort into national, international, economy, science, environment, sports and awards.
- Write one line per item and why it matters.
- Revisit after a week and again after a month.

## Example
On the last Sunday, cover your notes and recall five items per heading, then check.

## Common trap
Collecting far more than you can revise.

## Exam tip
Short notes revised three times beat long notes read once.
', 2, 'HeyMey original study note.', 'in_review', now(), now()
FROM "Topic" t WHERE t."id" = '78bfa76e-ea02-78c6-8da0-5060abcc09e1' AND NOT EXISTS (SELECT 1 FROM "Lesson" l WHERE l."topicId" = t."id") ON CONFLICT ("id") DO NOTHING;
INSERT INTO "Lesson" ("id","topicId","version","title","bodyMarkdown","readingMinutes","sourceCitation","status","createdAt","updatedAt")
SELECT 'e9c15dc3-b87f-5e62-ae1f-b6cdb934cafe', t."id", 1, 'How to study national events', '# How to study national events

## What it is
National events questions link news to the Constitution, the economy or institutions.

## Key ideas
- For each event ask: which body, which law, which people.
- A Money Bill is introduced only in the Lok Sabha.
- Constitutional amendments are made under Article 368.
- Confirm dates from PIB or the Gazette.

## Example
When a new law is in the news, note its aim, the ministry and the Article or subject it rests on.

## Common trap
Remembering the headline but not the institution behind it.

## Exam tip
Connect each item to a syllabus topic.
', 2, 'HeyMey original study note.', 'in_review', now(), now()
FROM "Topic" t WHERE t."id" = '163c6d64-aa90-7744-8740-e35d4c167a54' AND NOT EXISTS (SELECT 1 FROM "Lesson" l WHERE l."topicId" = t."id") ON CONFLICT ("id") DO NOTHING;
INSERT INTO "Lesson" ("id","topicId","version","title","bodyMarkdown","readingMinutes","sourceCitation","status","createdAt","updatedAt")
SELECT '7fcab012-cfdc-51e0-8836-42bf18705168', t."id", 1, 'Sports basics', '# Sports basics

## What it is
Sports questions cover team sizes, trophies and events. Check recent winners on official sources.

## Key ideas
- Cricket: 11 players a side. Football: 11. Hockey: 11. Kabaddi: 7. Volleyball: 6.
- Summer Olympics are normally held every four years.
- Ranji Trophy: cricket. Santosh Trophy: football. Thomas Cup: badminton. Davis Cup: tennis.
- National Sports Day, 29 August, marks the birth of Major Dhyan Chand.

## Example
Hook: Thomas and Uber Cups are the men''s and women''s badminton team events.

## Common trap
Mixing trophy names across sports.

## Exam tip
Keep a one-page table of sport, team size and trophy.
', 2, 'HeyMey original study note.', 'in_review', now(), now()
FROM "Topic" t WHERE t."id" = '57531b00-8629-7609-85cc-0a12072d6ba5' AND NOT EXISTS (SELECT 1 FROM "Lesson" l WHERE l."topicId" = t."id") ON CONFLICT ("id") DO NOTHING;
INSERT INTO "Lesson" ("id","topicId","version","title","bodyMarkdown","readingMinutes","sourceCitation","status","createdAt","updatedAt")
SELECT 'fc927f89-fc9b-525a-a0bc-c5ef7ab6a657', t."id", 1, 'Tamil grammar', '# Tamil grammar

## What it is
Tamil grammar (இலக்கணம்) is traditionally studied in five parts.

## Key ideas
- எழுத்து (letters), சொல் (words), பொருள் (subject matter), யாப்பு (prosody), அணி (figures of speech).
- Words are grouped as பெயர்ச்சொல் (noun), வினைச்சொல் (verb), இடைச்சொல் and உரிச்சொல்.
- Tolkappiyam is the oldest surviving Tamil grammar.
- Nannul, by Pavananti, treats எழுத்து and சொல்.

## Example
In "கண்ணன் பாடினான்", கண்ணன் is a noun and பாடினான் is a verb.

## Common trap
Mixing up the five parts with the four kinds of words.

## Exam tip
Practise identifying the word class in short sentences.
', 2, 'HeyMey original study note.', 'in_review', now(), now()
FROM "Topic" t WHERE t."id" = '28e0c334-24a0-740d-8e6d-e46b05e60b59' AND NOT EXISTS (SELECT 1 FROM "Lesson" l WHERE l."topicId" = t."id") ON CONFLICT ("id") DO NOTHING;
INSERT INTO "Lesson" ("id","topicId","version","title","bodyMarkdown","readingMinutes","sourceCitation","status","createdAt","updatedAt")
SELECT 'c5f7f83f-bfcd-504b-85f2-da4dac68176a', t."id", 1, 'Tamil letters and words', '# Tamil letters and words

## What it is
Tamil letters begin with vowels and consonants that combine into compound letters.

## Key ideas
- உயிர் எழுத்துகள் (vowels): 12.
- மெய் எழுத்துகள் (consonants): 18.
- உயிர்மெய் எழுத்துகள்: 12 × 18 = 216.
- ஆய்த எழுத்து (ஃ): 1. Total: 247.

## Example
க் + அ = க. A consonant and a vowel make a compound letter.

## Common trap
Counting Grantha letters such as ஜ and ஷ in the 247.

## Exam tip
Learn short (குறில்) and long (நெடில்) vowel pairs.
', 2, 'HeyMey original study note.', 'in_review', now(), now()
FROM "Topic" t WHERE t."id" = '6572cc14-a9dd-72f0-8e16-be3aca5ba5d8' AND NOT EXISTS (SELECT 1 FROM "Lesson" l WHERE l."topicId" = t."id") ON CONFLICT ("id") DO NOTHING;
INSERT INTO "Lesson" ("id","topicId","version","title","bodyMarkdown","readingMinutes","sourceCitation","status","createdAt","updatedAt")
SELECT '2bb7760e-7c94-5d53-a712-6c7679183323', t."id", 1, 'Tamil literature', '# Tamil literature

## What it is
Tamil literature runs from Sangam poetry to modern writing.

## Key ideas
- Sangam works include the எட்டுத்தொகை (Eight Anthologies) and பத்துப்பாட்டு (Ten Idylls).
- Thirukkural has 133 chapters of 10 couplets each, 1,330 couplets.
- Silappathikaram is by Ilango Adigal.
- Manimekalai is by Seethalai Saathanar.
- Kamban wrote the Tamil Ramayana, the Ramavataram.

## Example
Hook: Silappathikaram tells of Kannagi; Manimekalai follows Madhavi''s daughter.

## Common trap
Swapping the authors of the two epics.

## Exam tip
Learn period, author and theme together.
', 2, 'HeyMey original study note.', 'in_review', now(), now()
FROM "Topic" t WHERE t."id" = 'c7b4725b-56fc-7b97-8323-4ec5e95e8615' AND NOT EXISTS (SELECT 1 FROM "Lesson" l WHERE l."topicId" = t."id") ON CONFLICT ("id") DO NOTHING;
INSERT INTO "Lesson" ("id","topicId","version","title","bodyMarkdown","readingMinutes","sourceCitation","status","createdAt","updatedAt")
SELECT '41b2da1f-7053-518b-9d17-90b8dbc54fde', t."id", 1, 'Tamil paper practice', '# Tamil paper practice

## What it is
The Tamil paper rewards steady practice in grammar, literature and comprehension. Check the current notification for its pattern and qualifying mark.

## Key ideas
- Use Samacheer Kalvi Tamil textbooks as your base.
- Practise previous official papers.
- Revise grammar a little every day.
- Keep a list of authors, works and titles.

## Example
A daily plan: 15 minutes grammar, 15 minutes literature, one reading passage.

## Common trap
Leaving the Tamil paper until the end because it feels familiar.

## Exam tip
Time yourself and review every wrong answer.
', 2, 'HeyMey original study note.', 'in_review', now(), now()
FROM "Topic" t WHERE t."id" = '2e2085a1-ec05-760c-893d-cd7067c14d53' AND NOT EXISTS (SELECT 1 FROM "Lesson" l WHERE l."topicId" = t."id") ON CONFLICT ("id") DO NOTHING;
INSERT INTO "Lesson" ("id","topicId","version","title","bodyMarkdown","readingMinutes","sourceCitation","status","createdAt","updatedAt")
SELECT '7b338935-22b3-5545-a022-4b9565f1d722', t."id", 1, 'Tamil scholars and their works', '# Tamil scholars and their works

## What it is
Questions match Tamil writers and scholars with their works and titles.

## Key ideas
- Subramania Bharati: Panchali Sabatham, Kuyil Pattu.
- Bharathidasan: Pandiyan Parisu, Kudumba Vilakku.
- U. V. Swaminatha Iyer recovered and published many old texts.
- Maraimalai Adigal led the Pure Tamil movement.
- Manonmaniam was written by P. Sundaram Pillai.

## Example
Hook: U. Ve. Sa. is called தமிழ்த் தாத்தா (grand old man of Tamil).

## Common trap
Mixing Bharati''s works with Bharathidasan''s.

## Exam tip
Make a table of writer, title and major works.
', 2, 'HeyMey original study note.', 'in_review', now(), now()
FROM "Topic" t WHERE t."id" = '4653d907-5c4b-789a-880b-4cdfdcab4c39' AND NOT EXISTS (SELECT 1 FROM "Lesson" l WHERE l."topicId" = t."id") ON CONFLICT ("id") DO NOTHING;
COMMIT;
