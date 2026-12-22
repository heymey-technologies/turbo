BEGIN;
-- r35-ugc-net.yaml: 50 lessons
INSERT INTO "Lesson" ("id","topicId","version","title","bodyMarkdown","readingMinutes","sourceCitation","status","createdAt","updatedAt")
SELECT v.id::uuid, v.topic::uuid, 1, v.title, v.body, v.mins, 'HeyMey original lesson (R35, in review). Written from the official NTA UGC NET syllabus (ugcnet.nta.ac.in).', 'in_review', now(), now() FROM (VALUES
('a62ce52d-f149-573d-8948-fe5a4feec2a2', '028def67-f908-7aa2-8b9e-f3d8b500380d', 'Teaching aptitude', '# Teaching aptitude

Teaching is an organised effort to help learners gain knowledge, skills and values. Paper 1 asks about its purpose, its levels, its methods and how learning is checked.

## Levels and methods
- Memory level (Herbart) asks learners to recall facts.
- Understanding level (Morrison) asks them to see relations and principles.
- Reflective level (Hunt) asks them to solve problems and think critically.
- Common methods are lecture, discussion, demonstration, project work and the use of ICT.
- A good method matches the objective, the learners and the time available.

## Learners and evaluation
Learners differ in age, ability, interest and background, so a teacher adjusts pace and examples. Evaluation can be formative (during learning, to give feedback) or summative (at the end, to give a grade).

## Worked example
A teacher wants learners to apply a rule, not just repeat it. A lecture alone stays at the memory level. Giving a short problem to solve in pairs and then discussing answers moves the class toward the understanding or reflective level.

## Common traps
- Confusing the three levels of teaching with the levels of Bloom''s taxonomy.
- Treating the lecture as the only valid method.
- Calling a unit test formative when it is used only to assign final marks.

## Exam tip
Match the thinkers to the levels: Herbart to memory, Morrison to understanding, Hunt to reflective.', 3),
('fa51932b-ace7-5199-910f-aec9eb5141e5', '560a8b75-bc61-71d8-8aed-eaab1c9c3f51', 'Research aptitude', '# Research aptitude

Research is a planned search for answers using evidence. This unit covers types of research, steps, sampling, thesis writing and ethics.

## Types and steps
- Fundamental research builds theory. Applied research solves a practical problem. Action research improves one''s own practice.
- The usual steps are problem, review of literature, hypothesis, design, data collection, analysis and report.
- A hypothesis is a testable statement. The null hypothesis says there is no effect or difference.

## Sampling
Probability sampling gives every unit a known chance of selection: simple random, systematic, stratified and cluster. Non-probability sampling does not: convenience, quota, purposive and snowball.

## Worked example
A college has 600 students, 200 in each of three streams, and a researcher wants 60 of them with every stream represented equally. Drawing 20 at random from each stream is stratified sampling.

## Ethics
Researchers get informed consent, protect privacy, report results honestly and give credit to sources. Plagiarism and data fabrication are serious misconduct.

## Common traps
- Treating a hypothesis as proven before testing.
- Mixing up systematic sampling (every k-th unit) with stratified sampling (groups).

## Exam tip
If a question lists "snowball", "quota" or "purposive", the answer is almost always about non-probability sampling.', 3),
('fb06443b-fccf-5116-b04f-c93b39026cdc', '6fac17c1-24b8-7ede-8b36-95cea90dcc50', 'Comprehension', '# Comprehension

Comprehension questions test whether you understood a passage. Every answer must come from the passage, not from what you already know about the topic.

## How to read
1. Read the passage once for the main idea.
2. Note the author''s tone: for example critical, neutral or appreciative.
3. Read the questions, then return to the lines they point to.
4. Choose the option the passage supports.

## Question types
- Main idea: what the whole passage is about.
- Detail: a fact stated in a particular line.
- Inference: something that must be true given the text, though it is not stated.
- Vocabulary in context: the meaning a word has in that sentence.
- Tone or purpose: why the author wrote it.

## Worked example
Passage line: "The library extended its hours after students asked for quiet evening space." A valid inference is that students wanted evening study space. It is not valid to say that all students were unhappy before, because the passage does not say so.

## Common traps
- Picking an option that is true in real life but missing from the passage.
- Choosing an extreme option that uses words such as "always" or "never" when the text is cautious.
- Confusing the main idea with one supporting detail.

## Exam tip
For inference questions, eliminate options that go beyond the text before choosing between the rest.', 3),
('c11672e3-450c-5f10-a5a9-18a3032360b4', '636139d1-4ce9-7945-81e5-1c42b47dadfb', 'Communication', '# Communication

Communication is the exchange of a message between people so that it is understood. It is a process, not a single act.

## Elements of the process
- Sender (source) forms and sends the message.
- Encoding turns the idea into words, symbols or images.
- Channel carries the message, such as speech, writing or a screen.
- Receiver gets and decodes the message.
- Feedback tells the sender how the message was understood.
- Noise is anything that disturbs the message, for example a bad audio line or a distracted listener.

## Types and barriers
Verbal communication uses words, spoken or written. Non-verbal communication uses gestures, posture, expression and tone. Formal communication follows an official channel; informal communication does not. Barriers include language differences, jargon, emotion, poor listening and technical faults.

## Classroom link
In a class the teacher is the sender, the lesson is the message and student questions are feedback. Effective communication uses clear language, examples and checks for understanding.

## Common traps
- Treating feedback as optional. Without it the process is one-way.
- Thinking noise means only sound. Any disturbance to the message counts, including confusing jargon.

## Exam tip
Questions often ask which element is missing in a described situation. Look for whether feedback or a shared language is absent.', 3),
('d9b134d0-ba98-59e5-84f7-453c6b29c1bf', 'ddd467cd-f003-715e-89b4-f8778a531d74', 'Mathematical reasoning and aptitude', '# Mathematical reasoning and aptitude

This unit tests number sense: series, ratios, percentages, interest, profit and loss, and time, speed and distance.

## Formulas to know
- Percentage change = (new value - old value) / old value x 100.
- Profit % = profit / cost price x 100.
- Speed = distance / time.
- Simple interest = P x R x T / 100.
- Compound amount = P x (1 + R/100) raised to the power n.

## Worked example
Find the compound amount on 5000 at 10% a year for 2 years. After year 1 the amount is 5500. After year 2 it is 5500 x 1.1 = 6050. Simple interest on the same sum would give only 6000, because interest is not charged on interest.

## Series
In an arithmetic series the difference between terms is constant, as in 4, 7, 10, 13. In a geometric series the ratio is constant, as in 3, 6, 12, 24. When neither fits, check differences of differences or alternating patterns.

## Common traps
- Using the new value instead of the old value as the base for a percentage change.
- Forgetting to convert km/h to m/s by multiplying by 5/18.

## Exam tip
Estimate first. If your exact answer is far from the estimate, recheck the arithmetic.', 3),
('0770f616-0a2f-52c0-8bb2-531d14249373', 'c60d2c1b-45b3-7eb3-8f6b-f791c9179438', 'Logical reasoning', '# Logical reasoning

Logical reasoning checks whether a conclusion follows from the premises. An argument is valid when the conclusion must be true if the premises are true.

## Core ideas
- Deductive reasoning moves from general rules to a certain conclusion. Inductive reasoning moves from cases to a probable general claim.
- A categorical statement has four forms: A (all S are P), E (no S is P), I (some S are P) and O (some S are not P).
- Venn diagrams help test syllogisms.
- Indian logic recognises sources of valid knowledge called pramanas, such as pratyaksha (perception), anumana (inference), upamana (comparison) and shabda (testimony).

## Worked example
Premises: all poets are readers; some readers are teachers. Conclusion: some poets are teachers. This does not follow. The teachers who are readers may be outside the poets. Drawing the circles shows that it is possible, not certain.

## Fallacies
A fallacy is an error in reasoning. Examples are attacking the person instead of the argument, and arguing in a circle by using the conclusion as a premise.

## Common traps
- Reading "some" as "all".
- Accepting a conclusion because it is true in real life, even though the premises do not support it.

## Exam tip
In syllogism questions, ask only whether the conclusion must follow, never whether it sounds right.', 3),
('11dd40e2-bb40-5f19-9836-a33e953a264f', 'bc9e0231-4a1b-73ec-8c6c-2e5765abf001', 'Data interpretation', '# Data interpretation

Data interpretation means reading tables and charts and answering questions with simple arithmetic.

## Chart types
- Table: exact values in rows and columns.
- Bar chart: compares categories.
- Line graph: shows change over time.
- Pie chart: shows parts of a whole. A share of p% takes an angle of 360 x p / 100 degrees.

## Useful formulas
- Average = total / number of items.
- Percentage of a total = part / total x 100.
- Percentage change = (new - old) / old x 100.
- Ratio compares two quantities, for example 3:2.

## Worked example
A school had 400 students in 2022 and 460 in 2023. The change is 60, so the growth is 60 / 400 x 100 = 15%. In a pie chart a 25% share would be drawn as 90 degrees.

## Reading carefully
Check the title, the units (for example thousands or crores) and the years before you calculate. Questions often mix absolute numbers and percentages.

## Common traps
- Comparing percentages of different totals as if they were the same size.
- Missing the unit in the axis label.
- Dividing by the new value instead of the old for growth.

## Exam tip
Round numbers early to speed up calculation, then pick the closest option.', 3),
('b598811b-da2c-5e1c-afbe-5188189d7bec', 'f5b9d16a-8f6e-7044-8ca8-eed2705c0463', 'Information and communication technology (ICT)', '# Information and communication technology (ICT)

ICT covers the devices, software and networks used to create, store, share and use information.

## Basics
- A bit is a single 0 or 1. A byte is 8 bits.
- The internet is a global network of networks. The web is the set of pages reached through it using HTTP or HTTPS.
- A URL is a web address. An IP address identifies a device on a network.
- Email uses fields such as To, Cc (copy) and Bcc (hidden copy).

## ICT in education and governance
Learning platforms, recorded lectures, digital libraries and online courses extend teaching beyond the classroom. SWAYAM is the Government of India platform for free online courses. E-governance puts public services online.

## Safety
Use strong, different passwords. Be careful with links and attachments from unknown senders, since phishing tries to trick you into giving away details. Keep software updated and respect copyright when sharing material.

## Worked example
A file is 2048 bytes. At 1024 bytes per kilobyte it is 2 KB.

## Common traps
- Treating the internet and the web as the same thing.
- Mixing up bit (b) and byte (B).

## Exam tip
Learn the common full forms (HTTP, URL, HTML, CPU, RAM) because they are asked directly.', 3),
('17127e0c-5db3-5421-b690-0acc01437e1e', '6f832261-5fc7-788e-8891-b5ab0c8ad53b', 'People, development and environment', '# People, development and environment

This unit links human activity with natural resources. It covers pollution, energy, climate change and the laws and agreements that respond to them.

## Pollution and energy
Air, water, soil and noise pollution come from sources such as vehicles, industry, waste and farm chemicals. Renewable energy sources include solar, wind, hydro and biomass. Coal, oil and gas are non-renewable.

## Climate change
Greenhouse gases such as carbon dioxide, methane and nitrous oxide trap heat in the atmosphere. Burning fossil fuels and clearing forests raise their levels.

## Laws and agreements
- Water (Prevention and Control of Pollution) Act, 1974.
- Air (Prevention and Control of Pollution) Act, 1981.
- Environment (Protection) Act, 1986.
- Stockholm Conference 1972, Rio Earth Summit 1992, Montreal Protocol 1987 (on ozone-depleting substances), Kyoto Protocol 1997, Paris Agreement 2015.

## Sustainable development
Development that meets present needs without reducing the ability of future generations to meet theirs.

## Common traps
- Mixing up the ozone layer problem (Montreal Protocol) with global warming (Kyoto, Paris).
- Treating a nuclear power plant as a renewable source.

## Exam tip
Learn the three Indian pollution Acts in order of year: 1974, 1981, 1986.', 3),
('d770afe4-2991-5c6c-8f0f-eac9f9580370', '9ae04d0f-622b-7b92-829a-0b8cd31cd913', 'Higher education system', '# Higher education system

This unit covers how higher education in India grew and who runs it today.

## History
Ancient centres such as Takshashila and Nalanda drew scholars. Wood''s Despatch of 1854 shaped the modern university system, and universities were set up at Calcutta, Bombay and Madras in 1857. The Radhakrishnan Commission (1948-49) reviewed university education, and the Kothari Commission (1964-66) reviewed education at all levels.

## Bodies
- UGC, set up under the UGC Act 1956, funds universities and maintains standards.
- AICTE oversees technical education.
- NAAC assesses and accredits institutions.
- NTA conducts national entrance and eligibility tests.

## NEP 2020
The National Education Policy 2020 proposes multidisciplinary institutions, a four-year undergraduate programme with multiple exit points and an Academic Bank of Credits.

## Worked example
A student who completes one year of a programme can leave with a certificate and later return to continue, with earlier credits counted. This is the idea of multiple entry and exit.

## Common traps
- Crediting the UGC with accreditation, which is NAAC''s role.
- Mixing up the Radhakrishnan (university) and Kothari (all levels) commissions.

## Exam tip
For "who does what" questions, tie each body to one word: funds (UGC), technical (AICTE), accredits (NAAC).', 3),
('aa5395d2-d2ef-583b-89b4-3ef709561c6c', '901fc142-e83a-7d4b-8082-a494a6441afd', 'Business environment and international business', '# Business environment and international business

The business environment is everything outside and inside a firm that affects its decisions.

## Environment
The micro environment includes customers, suppliers, competitors and the firm''s own resources. The macro environment includes political, economic, social, technological, legal and ecological factors (PESTLE). India''s reforms of 1991 reduced licensing and opened the economy to trade and investment, often summed up as liberalisation, privatisation and globalisation.

## International business
- Modes of entry: exporting, licensing, franchising, joint ventures and wholly owned subsidiaries.
- FDI means an investor from one country holds a lasting stake in a business in another.
- Trade rules: GATT came in 1947 and the WTO replaced it in 1995. FEMA 1999 governs foreign exchange in India.
- The IMF and World Bank came out of the Bretton Woods conference of 1944.

## Worked example
A coffee brand lets a foreign partner make and sell its drinks under the brand name for a fee. That is licensing or franchising, since the brand owner puts in little capital.

## Common traps
- Treating FDI and portfolio investment as the same. Portfolio investment is a passive purchase of shares.
- Confusing the GATT (1947) with the WTO (1995).

## Exam tip
Tie each entry mode to the level of control and risk it gives the firm.', 3),
('53be6da6-3737-5368-9116-ab9333fd8861', 'c349392a-9e28-796d-88fa-66eed83347c2', 'Accounting and auditing', '# Accounting and auditing

Accounting records and reports a firm''s money transactions. Auditing checks that the reports are fair.

## Accounting basics
- The accounting equation is Assets = Liabilities + Capital.
- Double entry means every transaction has a debit and an equal credit.
- Golden rules: debit the receiver, credit the giver (personal); debit what comes in, credit what goes out (real); debit expenses and losses, credit incomes and gains (nominal).
- Indian companies follow the Indian Accounting Standards (Ind AS) where they apply.

## Depreciation
Straight-line method: annual depreciation = (cost - scrap value) / useful life. A machine costing 100000 with scrap value 10000 and a 5-year life loses (100000 - 10000) / 5 = 18000 each year.

## Auditing
An auditor examines records and gives an opinion on the financial statements: unmodified, qualified, adverse or a disclaimer of opinion. Vouching checks entries against documents. Internal audit is done within the firm; statutory audit is required by law for companies.

## Common traps
- Treating a drawing by the owner as a business expense.
- Confusing a qualified opinion (a limited problem) with an adverse one (statements are not fair).

## Exam tip
Write the debit and credit for every entry before choosing a ledger answer.', 3),
('ef37258c-dcbf-52d6-84a9-ab37f639e150', 'a705c5f6-4198-7bab-85e1-c5290b951532', 'Business economics', '# Business economics

Business economics applies economic ideas to decisions about price, output and cost.

## Demand and elasticity
The law of demand says that, other things equal, quantity demanded falls when price rises. Price elasticity of demand = percentage change in quantity / percentage change in price. If it is above 1, demand is elastic; below 1, inelastic.

## Costs
Fixed costs do not change with output. Variable costs do. Average cost = total cost / output. Marginal cost is the extra cost of one more unit.

## Market structures
- Perfect competition: many sellers, identical product, price taker.
- Monopoly: one seller with strong control over price.
- Monopolistic competition: many sellers with differentiated products.
- Oligopoly: a few large sellers whose choices affect each other.

## Worked example
Price rises from 10 to 12 (up 20%) and quantity falls from 100 to 80 (down 20%). Elasticity has a magnitude of 20 / 20 = 1, so demand is unit elastic. This simple percentage method uses the old values as the base. Revenue moves from 10 x 100 = 1000 to 12 x 80 = 960, and the small fall is because the midpoint method would give a value slightly different from 1.

## Common traps
- Ignoring the sign and base when computing elasticity.
- Confusing a shift of the demand curve with a movement along it.

## Exam tip
A profit-maximising firm produces where marginal revenue equals marginal cost.', 3),
('58c6379e-be62-5103-9cd7-ffef40cb8930', '2577aa2c-32b6-7f91-820f-62b3505da216', 'Business finance', '# Business finance

Business finance deals with raising money, investing it and rewarding owners.

## Time value of money
Money today is worth more than the same money later. Present value = future value / (1 + r) raised to n. At 10% a year, 1100 received in one year is worth 1000 today.

## Investment appraisal
- Payback period: time to recover the investment.
- Net present value (NPV): present value of inflows minus the outlay. Accept a project if NPV is above zero.
- Internal rate of return (IRR): the rate at which NPV equals zero.

## Capital structure and dividends
The weighted average cost of capital (WACC) blends the costs of debt and equity by their weights. Theories include net income, net operating income, the traditional view and Modigliani-Miller. Dividend theories include Walter, Gordon and Modigliani-Miller.

## Ratios
Current ratio = current assets / current liabilities. Debt-equity ratio = debt / equity.

## Common traps
- Treating payback as a measure of profit. It ignores cash flows after recovery and the time value of money.
- Mixing up IRR with the accounting rate of return.

## Exam tip
When NPV and IRR disagree on ranking, NPV is usually preferred because it measures the addition to value.', 3),
('c3ea1803-93f5-5198-aa01-d9f51c77c24a', 'b8e558a2-71e1-7e0f-8753-55cf15e425c6', 'Business statistics and research methods', '# Business statistics and research methods

Statistics summarises data and tests ideas. Research methods plan how to collect it.

## Summary measures
- Mean is the sum divided by the count. Median is the middle value. Mode is the most frequent value.
- Standard deviation measures spread around the mean.
- Correlation lies between -1 and +1. A value near +1 means the variables rise together; near -1 means one rises as the other falls.
- Regression estimates one variable from another.

## Hypothesis testing
A null hypothesis is tested against an alternative. A Type I error rejects a true null; a Type II error fails to reject a false one. Common tests are the t-test, chi-square test and ANOVA.

## Worked example
Data: 3, 5, 5, 7, 10. Mean = 30 / 5 = 6. Median = 5. Mode = 5. The mean is pulled up by the larger value 10.

## Research methods
Choose a design (descriptive, exploratory or experimental), a sampling method and a tool such as a questionnaire or interview. Check that the tool is reliable and valid.

## Common traps
- Reading correlation as proof of cause.
- Using the mean for data with extreme outliers when the median would describe it better.

## Exam tip
Remember Type I as a false alarm and Type II as a miss.', 3),
('970d45bc-a5b9-51a4-be9b-324865179528', 'b5e92c2b-8287-71fd-8197-576697bc557c', 'Business management and human resource management', '# Business management and human resource management

Management gets work done through people. Human resource management (HRM) looks after those people.

## Management thought
- Taylor''s scientific management studies tasks to raise efficiency.
- Fayol described five functions: planning, organising, commanding, coordinating and controlling. He also listed 14 principles.
- McGregor''s Theory X assumes people dislike work; Theory Y assumes they can enjoy it and take responsibility.

## Motivation
Maslow''s five needs run from physiological and safety to social, esteem and self-actualisation. Herzberg separated hygiene factors, which prevent dissatisfaction, from motivators, which create satisfaction.

## HRM
The HR cycle covers planning, recruitment, selection, training, performance appraisal, compensation and employee relations. Recruitment attracts candidates; selection chooses among them.

## Worked example
Good pay and a clean workplace are hygiene factors in Herzberg''s view. Their absence causes unhappiness, but their presence alone does not drive deep motivation. Recognition and growth do.

## Common traps
- Treating recruitment and selection as the same step.
- Placing Fayol''s and Taylor''s ideas in the wrong decade of thought without connecting them to their focus: Taylor on the shop floor, Fayol on whole-firm administration.

## Exam tip
Link each theorist to one phrase before the exam.', 3),
('a7e3442d-7379-5b6d-8eac-d634d7df9164', 'a7bad567-c557-76fd-8640-f9e9157f133e', 'Banking and financial institutions', '# Banking and financial institutions

Banks take deposits and give loans. Other institutions, such as regulators and development banks, support the financial system.

## Regulators and institutions
- The Reserve Bank of India (RBI) was set up in 1935 and nationalised in 1949.
- The Banking Regulation Act, 1949 governs banks.
- SEBI regulates securities markets. IRDAI regulates insurance.
- NABARD was set up in 1982 for agriculture and rural credit.
- The government nationalised 14 large banks in 1969 and 6 more in 1980.

## RBI tools
The cash reserve ratio (CRR) is the share of deposits banks keep with the RBI. The statutory liquidity ratio (SLR) is the share banks keep in liquid assets. The repo rate is the rate at which the RBI lends to banks against securities. Raising these tools usually tightens credit.

## Worked example
If the CRR is 4% and a bank has deposits of 1000 crore, it must keep 40 crore with the RBI.

## Basel norms
Basel norms set minimum capital that banks must hold against their risks.

## Common traps
- Mixing up CRR (held with the RBI) and SLR (held in the bank''s own liquid assets).
- Confusing the repo rate (RBI lends) with the reverse repo rate (RBI borrows).

## Exam tip
Learn the year of each institution and nationalisation round in one line.', 3),
('4ed9108d-b816-5b91-81fc-c5b62c85fc81', 'e088a8f9-e170-7dfe-8005-7b5a0c7b8bcb', 'Marketing management', '# Marketing management

Marketing finds customer needs and meets them at a profit.

## Marketing mix
The four Ps are product, price, place and promotion. Services add people, process and physical evidence, giving seven Ps.

## STP
Segmentation divides the market into groups. Targeting picks the groups to serve. Positioning fixes how the product is seen compared with rivals.

## Product life cycle
Products pass through introduction, growth, maturity and decline. Promotion is heavy at introduction; competition and price pressure rise at maturity.

## BCG matrix
Business units are placed by market growth and market share: stars (high growth, high share), cash cows (low growth, high share), question marks (high growth, low share) and dogs (low growth, low share).

## Worked example
A phone maker sells one model in a saturated market with a strong share. That is a cash cow, so the firm may harvest its profit to fund a new model in a fast-growing market (a question mark).

## Common traps
- Mixing selling and marketing. Selling focuses on the product; marketing begins with the customer.
- Treating segmentation and targeting as the same step.

## Exam tip
For BCG questions, look at the two axes first, then name the quadrant.', 3),
('2c337324-fd6c-551b-b93d-acec22b824ea', 'ef91eaf3-5ef4-72ee-87f3-9a83c4e20508', 'Legal aspects of business', '# Legal aspects of business

Business law sets the rules for contracts, sale of goods, companies and consumers.

## Indian Contract Act, 1872
A valid contract needs an offer, acceptance, lawful consideration, capacity of the parties, free consent and a lawful object. A void agreement has no legal effect. A voidable contract can be cancelled by one party, for example when consent was caused by coercion or fraud.

## Other laws to know
- Sale of Goods Act, 1930: contracts for the sale of goods, including conditions and warranties.
- Negotiable Instruments Act, 1881: cheques, promissory notes and bills of exchange.
- Companies Act, 2013: formation and running of companies.
- Consumer Protection Act, 2019: consumer rights and redress.

## Worked example
A person is pressed by threats into signing a contract. Their consent is not free, so the contract is voidable at that person''s option. It is not void.

## Common traps
- Calling a voidable contract void.
- Forgetting that a condition is essential to the contract while a warranty is secondary.

## Exam tip
Pair each Act with its year and its subject in one line.', 3),
('6d33860a-9c35-5b66-a037-9de0e7bc5484', 'becc6382-b628-7872-8963-005a839ad516', 'Income-tax and corporate tax planning', '# Income-tax and corporate tax planning

Income tax is levied on a person''s income. This lesson follows the structure used in the Income-tax Act, 1961. Check which Act the current NTA syllabus names, since section numbers may differ.

## Core terms
- The previous year is the year in which income is earned. The assessment year is the year after it, in which that income is assessed.
- Residential status can be resident, resident but not ordinarily resident, or non-resident, and it decides which income is taxed in India.
- Income is grouped under five heads: salary, income from house property, profits and gains of business or profession, capital gains, and income from other sources.

## Tax planning
Tax planning uses legal options, such as eligible deductions and the choice of form of business, to reduce tax. Tax avoidance uses the letter of the law against its purpose. Tax evasion is illegal, such as hiding income.

## Worked example
A person earns a salary in April 2024 to March 2025. April 2024 to March 2025 is the previous year, and the assessment year is 2025-26.

## Common traps
- Mixing up the previous year and the assessment year.
- Calling legal planning evasion.

## Exam tip
List the five heads from memory and place any given income under one of them before computing.', 3),
('ca7f233a-3b32-552d-9d80-92076a88fec1', '3741a9c9-78f5-71c5-8427-04c0f279cc67', 'Discrete structures and optimization', '# Discrete structures and optimization

Discrete mathematics deals with countable objects: sets, logic, relations, graphs and counting. Optimization finds the best value under limits.

## Core ideas
- A relation is an equivalence relation if it is reflexive, symmetric and transitive.
- Combinations: nCr = n! / (r! (n - r)!). Permutations count order: nPr = n! / (n - r)!.
- In any graph the sum of degrees equals twice the number of edges.
- A tree with n vertices has n - 1 edges.
- Propositional logic uses AND, OR, NOT and implication.

## Optimization
Linear programming maximises or minimises a linear objective under linear constraints. The best value lies at a corner point of the feasible region. The simplex method moves from corner to corner.

## Worked example
A graph has 5 vertices with degrees 2, 2, 3, 3 and 2. The sum is 12, so it has 6 edges.

## Common traps
- Using permutations when order does not matter.
- Forgetting that p implies q is false only when p is true and q is false.

## Exam tip
Check each equivalence property one at a time and look for a single counterexample.', 3),
('e26637fa-61bd-5887-a211-976970ab8c0c', '0d434af2-0103-7bbf-8ca5-e78348cb507c', 'Computer system architecture', '# Computer system architecture

Architecture describes how a computer''s parts are organised to run instructions.

## Number systems and logic
Computers use binary. Boolean algebra describes logic gates (AND, OR, NOT, NAND, NOR, XOR), and a Karnaugh map (K-map) helps simplify expressions. NAND and NOR are universal gates because any circuit can be built from either one.

## Processor and memory
- The instruction cycle is fetch, decode and execute.
- Registers are the fastest storage, then cache, then main memory, then disk.
- Pipelining overlaps the stages of several instructions to raise throughput.
- RISC uses a small set of simple instructions; CISC uses many complex ones.

## Worked example
Cache gives speed because programs reuse recent data and nearby addresses. If most accesses are found in cache (a cache hit), the average access time is close to the cache time rather than the slow memory time.

## Input and output
Data transfer can be by programmed I/O, interrupts or direct memory access (DMA). DMA lets a device move data to memory without using the processor for every word.

## Common traps
- Treating a pipeline as faster for one instruction. It improves the rate for many.
- Mixing up hit rate and miss rate.

## Exam tip
Convert between binary, octal and hex by grouping bits: 3 bits per octal digit, 4 bits per hex digit.', 3),
('26d32ed8-67f4-5559-b2c2-2c6c0ccd10f3', '1db5e6d0-3825-7ab1-89e3-19aeefe16453', 'Programming languages and computer graphics', '# Programming languages and computer graphics

This unit joins two areas: how languages are designed and how pictures are drawn by computers.

## Programming languages
- Paradigms include procedural, object-oriented, functional and logic programming.
- Object-oriented ideas: encapsulation, inheritance, polymorphism and abstraction.
- Parameters can be passed by value (a copy) or by reference (the address).
- Scope decides where a name is visible. Static scope uses the program text; dynamic scope uses the calling order.

## Computer graphics
- Line drawing algorithms include DDA and Bresenham''s. Bresenham''s uses only integer arithmetic.
- Basic 2D transformations are translation, rotation and scaling. Homogeneous coordinates let all of them be written as matrix multiplication.
- Clipping removes parts of a picture outside a window. The Cohen-Sutherland method does this for lines.

## Worked example
With pass by value, a function that doubles its parameter does not change the caller''s variable. With pass by reference, the caller''s variable changes.

## Common traps
- Mixing up overloading (same name, different parameters) and overriding (a subclass redefines a method).
- Thinking rotation in 2D needs a different method from other transformations once homogeneous coordinates are used.

## Exam tip
Name the paradigm by how it expresses computation: statements, objects, functions or rules.', 3),
('e2479f78-758d-5d75-acf1-aad1dc67b7a4', '4108cb84-6cb1-7e30-8adf-b82dd461b7bf', 'Database management systems', '# Database management systems

A DBMS stores data and lets many users read and change it safely.

## Models and design
The entity-relationship (ER) model describes entities, attributes and relationships. In the relational model, data sit in tables with keys. A primary key identifies a row. A foreign key links to another table.

## Normalisation
A functional dependency X -> Y means X determines Y. First normal form (1NF) needs atomic values. Second normal form (2NF) removes partial dependence on part of a key. Third normal form (3NF) removes dependence between non-key attributes. BCNF needs every determinant to be a candidate key.

## SQL and transactions
SQL commands include SELECT, INSERT, UPDATE and DELETE. A transaction should have the ACID properties: atomicity, consistency, isolation and durability. Two-phase locking is a concurrency control method.

## Worked example
Query: SELECT name FROM student WHERE marks > 80; returns the names of students with marks above 80.

## Common traps
- Treating a candidate key and the primary key as the same. The primary key is one chosen candidate key.
- Forgetting that WHERE filters rows before grouping and HAVING filters groups.

## Exam tip
For normal form questions, list the candidate keys first.', 3),
('f24c7cbb-67af-5e54-9b08-da5c0b6d279c', 'd0c52455-f9b5-70a3-8060-51e0133c0bef', 'System software and operating system', '# System software and operating system

System software runs the machine and supports other programs. The operating system (OS) is its main part.

## System software
An assembler turns assembly code into machine code. A compiler translates a whole program; an interpreter runs it line by line. A linker joins object modules and a loader places the program in memory.

## Processes and scheduling
A process is a program in execution. Common CPU scheduling methods are first come first served (FCFS), shortest job first (SJF), round robin and priority scheduling. Round robin gives each process a fixed time slice.

## Deadlock
Deadlock needs four conditions together: mutual exclusion, hold and wait, no preemption and circular wait. Removing any one prevents it.

## Memory
Paging splits memory into fixed-size frames and programs into pages. Page replacement methods include FIFO, LRU and optimal.

## Worked example
Jobs with burst times 5, 3 and 2 arriving together under FCFS in that order wait 0, 5 and 8, an average of 13/3 time units.

## Common traps
- Treating a process and a program as the same.
- Listing only three of the four deadlock conditions.

## Exam tip
Draw a Gantt chart for scheduling questions.', 3),
('0796816a-d30a-5362-8bff-f67fa32e13c7', 'a5cbdf1a-57f1-7680-80c4-8d8602bc6fab', 'Software engineering', '# Software engineering

Software engineering applies a disciplined process to build and maintain software.

## Process models
- Waterfall runs phases in order: requirements, design, coding, testing, maintenance.
- The spiral model repeats cycles with risk analysis.
- Agile builds in short iterations with frequent customer feedback.

## Design
Good design has high cohesion (a module does one job) and low coupling (modules depend little on each other).

## Testing
Black box testing checks behaviour without looking at code. White box testing uses the code structure. Levels run from unit to integration, system and acceptance testing.

## Metrics
Cyclomatic complexity V(G) = E - N + 2, where E is edges and N is nodes in the control flow graph. COCOMO is a model for estimating effort.

## Worked example
A control flow graph has 9 edges and 7 nodes. V(G) = 9 - 7 + 2 = 4, so four independent paths need testing.

## Common traps
- Treating waterfall as suitable when requirements change often.
- Reversing cohesion and coupling in the aim of good design.

## Exam tip
Match each model to its key word: waterfall (sequence), spiral (risk), agile (iteration).', 3),
('547731a7-0bb2-50f2-bf0d-826e08c3bfe5', '163ff80d-ca7b-7732-8aee-f67463ec613d', 'Data structures and algorithms', '# Data structures and algorithms

Data structures organise data. Algorithms are steps to solve a problem, judged by time and space.

## Structures
- Stack: last in, first out (LIFO). Queue: first in, first out (FIFO).
- A binary search tree keeps smaller keys on the left and larger on the right, so an inorder walk gives sorted order.
- A heap supports quick access to the maximum or minimum.
- Hashing maps keys to positions; collisions are handled by chaining or probing.

## Algorithms
- Binary search on a sorted array takes O(log n) time.
- Merge sort takes O(n log n) in all cases. Quick sort takes O(n log n) on average and O(n squared) in the worst case.
- Graph search uses breadth-first (BFS) or depth-first (DFS) traversal. Dijkstra''s algorithm finds shortest paths with non-negative weights.

## Worked example
Searching a sorted list of 1024 items by binary search takes at most about 10 comparisons, since 2 to the power 10 is 1024.

## Common traps
- Applying binary search to an unsorted list.
- Quoting best-case time when the question asks about the worst case.

## Exam tip
Learn the complexity of each sort as a short table.', 3),
('bd7338ba-1052-5e69-89f5-5507e1ec09bf', '5bc09a9c-99e3-7998-810f-db9b6362004a', 'Theory of computation and compilers', '# Theory of computation and compilers

Theory of computation asks what can be computed and how. Compilers turn source code into a form a machine can run.

## Automata and languages
- Finite automata (DFA and NFA) accept regular languages, which regular expressions also describe.
- Pushdown automata accept context-free languages, described by context-free grammars.
- Turing machines accept recursively enumerable languages.
- Chomsky hierarchy: Type 3 regular, Type 2 context-free, Type 1 context-sensitive, Type 0 unrestricted.

## Decidability
The halting problem, deciding whether any program stops on a given input, is undecidable.

## Compiler phases
Lexical analysis breaks text into tokens. Syntax analysis builds a parse tree. Semantic analysis checks meaning, such as types. Then come intermediate code generation, optimisation and code generation.

## Worked example
The language of strings with equal numbers of a followed by b (a to the n, b to the n) is context-free but not regular, since a finite automaton cannot count without limit.

## Common traps
- Mixing up the type numbers of the Chomsky hierarchy.
- Believing an NFA can accept more languages than a DFA. They accept the same class.

## Exam tip
Remember that each higher class in the hierarchy contains the one below it.', 3),
('17c567e7-bf3e-594c-b008-644333cec6b9', 'b84b2ea6-d8cb-7692-8f98-880e1b123820', 'Data communication and computer networks', '# Data communication and computer networks

Networks let computers share data. This unit covers layers, addressing and error control.

## OSI model
The seven layers from bottom to top are physical, data link, network, transport, session, presentation and application. The TCP/IP model groups them into fewer layers.

## Key roles
- Physical: bits on the medium.
- Data link: frames, error detection and local delivery.
- Network: addressing and routing, for example IP.
- Transport: end-to-end delivery, for example TCP (reliable) and UDP (fast, no guarantee).

## Addressing
An IPv4 address has 32 bits, usually written as four numbers from 0 to 255. IPv6 has 128 bits.

## Error detection
Parity bits and cyclic redundancy check (CRC) detect errors in transmitted data.

## Worked example
The address 192.168.1.10 has four 8-bit parts, so 4 x 8 = 32 bits.

## Common traps
- Placing routing at the transport layer. Routing belongs to the network layer.
- Thinking UDP guarantees delivery.

## Exam tip
Learn the OSI layers with a phrase of your own and check the order from the bottom.', 3),
('620f4dde-7fd2-57c7-9cd5-3f8fbeec867a', '10a694ee-c522-7f29-8c8e-1cce2888fad7', 'Artificial intelligence (AI)', '# Artificial intelligence (AI)

AI builds systems that act in ways we call intelligent, such as searching, reasoning and learning.

## Search
Uninformed search includes BFS and DFS. Informed search uses a heuristic. A* ranks nodes by f(n) = g(n) + h(n), where g is the cost so far and h is the estimated cost to the goal. A* finds an optimal path when h never overestimates (it is admissible).

## Knowledge and reasoning
Propositional and first-order logic represent facts. Inference rules, such as modus ponens (from p and p implies q, conclude q), derive new facts.

## Machine learning
Supervised learning uses labelled examples. Unsupervised learning finds patterns in unlabelled data. Reinforcement learning learns from rewards. Neural networks are layers of connected units trained to fit data.

## Worked example
A node has cost so far 4 and estimated remaining cost 3. Its f value is 4 + 3 = 7. A* expands the open node with the lowest f.

## Common traps
- Calling any heuristic admissible. It must never overestimate the true cost.
- Mixing up classification (a label) with clustering (groups found without labels).

## Exam tip
Decide first whether the data are labelled. That settles supervised or unsupervised.', 3),
('4cd48422-5a90-5a70-866d-7bd981a6b63b', '6bf7c176-cb07-7ec0-8b54-15a9bda9573a', 'Educational studies', '# Educational studies

This unit looks at what education is for and the thinkers behind it.

## Philosophies
- Idealism stresses ideas, values and the mind.
- Naturalism stresses nature and the child''s own growth.
- Pragmatism (Dewey) stresses learning by doing and solving real problems.
- Realism stresses the physical world and science.

## Thinkers
Rousseau wrote Emile and argued for natural development. Froebel started the kindergarten. Montessori designed prepared environments for self-directed learning. Gandhi proposed Basic Education (Nai Talim) in 1937, joining learning with craft work. Tagore founded Visva-Bharati in 1921, and Vivekananda stressed man-making education.

## Worked example
A class builds a small compost pit and measures how waste changes over weeks. Learning here comes through doing a real task, which matches the pragmatist view.

## Common traps
- Mixing up Froebel (kindergarten) with Montessori (prepared environment).
- Treating naturalism and pragmatism as the same because both value experience.

## Exam tip
Tie each thinker to one keyword: Dewey (doing), Gandhi (craft), Tagore (freedom), Rousseau (nature).', 3),
('2edeb6a8-b980-5598-99e1-dacae24470aa', 'c52b54c0-b81b-74bc-83a7-7df381ae356e', 'History, politics and economics of education', '# History, politics and economics of education

This unit follows how education policy in India developed and how it is funded.

## Timeline
- Macaulay''s Minute, 1835, favoured English-medium education.
- Wood''s Despatch, 1854, planned a system from primary schools to universities.
- Hunter Commission, 1882, looked at primary and secondary education.
- Sargent Report, 1944, planned post-war educational development.
- Radhakrishnan Commission, 1948-49, on university education.
- Kothari Commission, 1964-66, which recommended a common school pattern and led to the National Policy on Education of 1968.
- NPE 1986 and the Programme of Action 1992.
- NEP 2020.

## Law
Article 21A, added by the 86th Amendment in 2002, makes education a fundamental right for children aged 6 to 14. The Right to Education Act, 2009 gives it effect and came into force in 2010.

## Economics
Education is both a consumption good and an investment in human capital. Public spending on education is shared by the Union and the states.

## Common traps
- Confusing Article 21A (right) with the RTE Act (the law that makes it work).
- Mixing up the two commissions of the late 1940s and mid-1960s.

## Exam tip
Memorise the sequence of years as a single timeline.', 3),
('ca82b78d-88ab-525f-93d0-639743157cee', '3d3f109e-9acf-7e6d-8a80-26cfe4820c08', 'Learner and learning process', '# Learner and learning process

This unit covers how people grow and learn.

## Development
Piaget described four stages: sensorimotor (about 0 to 2 years), preoperational (2 to 7), concrete operational (7 to 11) and formal operational (11 onward). Erikson described eight psychosocial stages across life. Kohlberg described three levels of moral reasoning: pre-conventional, conventional and post-conventional.

## Learning theories
- Pavlov: classical conditioning.
- Skinner: operant conditioning, where behaviour is shaped by reinforcement.
- Thorndike: trial and error, with laws such as the law of effect.
- Bandura: social learning through observation.
- Vygotsky: learning with help from others within the zone of proximal development (ZPD), the gap between what a learner can do alone and with support.

## Intelligence
Gardner proposed multiple intelligences, such as linguistic, logical-mathematical, spatial and interpersonal.

## Worked example
A child cannot solve a puzzle alone but can with hints from a teacher. The puzzle lies within the ZPD, so scaffolding is the right strategy.

## Common traps
- Mixing up classical conditioning (association) and operant conditioning (consequences).
- Treating Piaget''s ages as exact for every child.

## Exam tip
Link each theorist to one word: Pavlov (association), Skinner (reinforcement), Bandura (observation), Vygotsky (support).', 3),
('d710839b-3763-5959-a208-055205deb375', '7ecab357-330d-7f7b-850b-6e0b30752e4e', 'Teacher education', '# Teacher education

Teacher education prepares people to teach and keeps them learning during service.

## Structure
Pre-service education includes programmes such as the D.El.Ed for elementary teaching and the B.Ed for secondary teaching. In-service education refreshes the skills of working teachers through workshops and courses.

## Regulation
The National Council for Teacher Education (NCTE) is the statutory body for standards in teacher education. It was set up under the NCTE Act, 1993 and became statutory in 1995. The National Curriculum Framework for Teacher Education was released in 2009. NEP 2020 proposes a four-year integrated teacher education programme.

## Practice
Microteaching is a short, small-scale teaching session that practises one skill, such as questioning or explaining, followed by feedback. Practice teaching and an internship give classroom experience.

## Worked example
A trainee gives a five-minute lesson using only the skill of questioning to a small group. A peer observes, and the trainee teaches again after feedback. This is the microteaching cycle.

## Common traps
- Treating NCTE as a body that runs schools. It sets standards for teacher education.
- Confusing pre-service with in-service education.

## Exam tip
Describe microteaching as plan, teach, feedback, replan, reteach.', 3),
('66495d81-0602-5993-9e86-1a784ba5ec78', 'ad0336f9-4874-7b15-8c48-40198d77d3ef', 'Curriculum studies', '# Curriculum studies

The curriculum is the planned set of learning experiences a school offers.

## Concepts
- The formal curriculum is written and planned. The hidden curriculum is what students learn from school culture and routine.
- A core curriculum is common to all learners.
- Curriculum development covers aims, content, methods and evaluation.

## Models
Tyler''s rationale asks four questions: what purposes the school should seek, what experiences serve them, how to organise them and how to check results. Taba''s model builds the curriculum from the classroom up, starting with teachers'' needs analysis.

## Frameworks
The National Curriculum Framework (NCF) 2005 stressed learning without burden and constructivism. The NCF for School Education was released in 2023 under NEP 2020.

## Worked example
A school wants to teach water conservation. Following Tyler, it first states the aim, then picks activities such as a local water audit, then plans their order and lastly decides how to judge whether students learned.

## Common traps
- Treating the syllabus and the curriculum as the same. The syllabus is the list of topics, a part of the curriculum.
- Ignoring the hidden curriculum.

## Exam tip
Remember Tyler by his four steps: objectives, experiences, organisation, evaluation.', 3),
('2912d4c3-a928-5a1f-a6b1-1d3eddbdd9a5', '226e29cf-49ee-7e24-81b4-366ec0fc1f42', 'Research in education', '# Research in education

Educational research studies teaching and learning with evidence.

## Types
- Descriptive research describes the present state, for example through a survey.
- Experimental research changes one variable and measures the effect on another.
- Historical research studies the past through records.
- Ex post facto research studies effects after they have happened, without control over the cause.

## Variables and tools
The independent variable is the cause being tested. The dependent variable is the effect measured. Tools include questionnaires, interviews, observation schedules and tests.

## Quality of tools
Reliability means consistent results. Validity means the tool measures what it claims to measure. A tool can be reliable without being valid.

## Worked example
A researcher tests whether a new reading method raises scores. The method is the independent variable. The reading score is the dependent variable.

## Common traps
- Treating a survey as an experiment.
- Assuming a reliable tool is also valid.

## Exam tip
Ask what the researcher controls. If nothing is controlled, it is not a true experiment.', 3),
('5e831ee8-ba16-5ae3-952c-12affc3e6729', 'ebf7f7b8-7324-7aa6-8285-0831e7bd94ac', 'Pedagogy, andragogy and assessment', '# Pedagogy, andragogy and assessment

Pedagogy is the art and science of teaching children. Andragogy is the approach for adult learners, developed by Malcolm Knowles.

## Andragogy
Adults tend to be self-directed, bring experience, learn when they see a need, prefer problem-centred learning and are motivated from within.

## Assessment
- Formative assessment gives feedback during learning. Summative assessment judges results at the end.
- Norm-referenced tests compare a learner with others. Criterion-referenced tests compare a learner with a fixed standard.
- Rubrics describe levels of quality for each criterion.

## Bloom''s taxonomy
The revised version (2001) lists remember, understand, apply, analyse, evaluate and create.

## Worked example
A mid-unit quiz that returns comments but carries no grade is formative. A board examination that decides promotion is summative.

## Common traps
- Reading "norm" as "normal". Norm-referenced means relative to a group.
- Treating assessment as the same as testing. Tests are one tool among many.

## Exam tip
Ask whether the result is used to help the learner now or to record achievement later.', 3),
('05604cc2-dad0-5859-b18b-35c4660ffa28', 'eb6b1d5e-c06b-74c7-851e-d529a4ed6622', 'Technology in and for education', '# Technology in and for education

Technology in education covers teaching with tools and teaching about tools.

## Concepts
- E-learning delivers learning online. Blended learning mixes online and face-to-face study.
- A learning management system organises courses, content and records.
- Open educational resources (OER) are free to use and often to adapt.
- SWAYAM offers open online courses from the Government of India.
- Assistive technology helps learners with disabilities take part, for example screen readers.

## Instructional design
The ADDIE model has five steps: analysis, design, development, implementation and evaluation.

## Worked example
A teacher records a ten-minute explanation for homework and uses class time for problem solving. This is a blended approach, since online and face-to-face work are joined.

## Common traps
- Treating any use of a computer as e-learning.
- Choosing technology before the learning objective.

## Exam tip
Technology should serve the objective. In case questions pick the answer that starts with learner needs.', 3),
('e75fb263-c078-53de-95c9-8fcbf8e2ea1f', '5ec6902a-e1a2-7492-8171-a19d2afa8ebf', 'Educational management, administration and leadership', '# Educational management, administration and leadership

Educational management runs institutions so that learning goals are met.

## Functions
Gulick described the functions of management as POSDCORB: planning, organising, staffing, directing, coordinating, reporting and budgeting. Supervision observes and supports teaching. Institutional planning sets goals and resources for a school or college.

## Leadership styles
Lewin described three styles. The autocratic leader decides alone. The democratic leader involves the group. The laissez-faire leader gives little direction.

## Tools
A SWOT analysis lists strengths, weaknesses, opportunities and threats. Total quality management (TQM) aims at continuous improvement with everyone taking part.

## Worked example
A principal asks teachers to help draw up the term timetable and decide the rules for it. That is the democratic style, because decisions come through shared discussion.

## Common traps
- Treating administration and management as unrelated. Both concern organising work, with administration often linked to policy and management to day-to-day execution.
- Calling laissez-faire leadership democratic.

## Exam tip
Spell out POSDCORB letter by letter and match each to a school task.', 3),
('c7b67ed1-a4fa-548e-850a-23c01db0e4f6', '6e96a4b3-abb8-73f8-8ac7-f541905461cb', 'Inclusive education', '# Inclusive education

Inclusive education brings all learners, including those with disabilities, into the same classrooms with the support they need.

## Key ideas
- Segregation places learners in separate settings. Integration places them in regular classes with little change to the class. Inclusion changes the school so that every learner can take part.
- The Salamanca Statement of 1994 supported inclusive schooling worldwide.
- The Rights of Persons with Disabilities Act, 2016 recognises 21 categories of disability.
- Universal Design for Learning plans lessons with several ways to present, practise and show learning.
- An Individualised Education Plan (IEP) sets goals for one learner.

## Classroom practice
Teachers can adapt materials, give extra time, use peer support and work with special educators and families.

## Worked example
A class has a learner with low vision. The teacher shares large-print notes and seats the learner near the board. These are adjustments that keep the learner in the same lesson.

## Common traps
- Treating inclusion as the same as integration.
- Assuming inclusive education is only about disability. It also covers gender, language, caste and poverty.

## Exam tip
If the question asks who changes, in inclusion the school and system change.', 3),
('d51b06af-1909-5671-8275-d3e3e52cdd70', 'b007f426-82db-7fba-826b-28958c857ce2', 'Micro economics', '# Micro economics

Microeconomics studies the choices of consumers, firms and markets.

## Consumer
The law of diminishing marginal utility says each extra unit gives less added satisfaction. An indifference curve joins bundles that give the same satisfaction. The consumer is in equilibrium where the marginal rate of substitution equals the price ratio, MRS = Px / Py.

## Producer
A firm maximises profit where marginal revenue equals marginal cost, with marginal cost cutting marginal revenue from below. In perfect competition, price equals marginal revenue.

## Markets and welfare
Perfect competition, monopoly, monopolistic competition and oligopoly differ in the number of sellers and the product. A situation is Pareto efficient when no one can be made better off without making someone else worse off.

## Worked example
If MRS is 3 and the price ratio Px / Py is 2, the consumer values good X more than the market does. The consumer buys more of X until MRS falls to 2.

## Common traps
- Confusing a movement along a demand curve (price change) with a shift (income, tastes or other prices change).
- Applying MR = MC without checking the second-order condition.

## Exam tip
Draw the curve before you reason about the change.', 3),
('ffc4eb17-f1e8-5048-93a2-5295ae81c990', 'cdb6dd09-4cff-7ed2-815e-2f8642622621', 'Macro economics', '# Macro economics

Macroeconomics studies the economy as a whole: output, employment, prices and money.

## National income
GDP is the value of final goods and services produced within a country in a year. GNP adds net income from abroad. Real GDP removes the effect of price changes.

## Keynesian model
Output depends on aggregate demand. The multiplier = 1 / (1 - MPC), where MPC is the marginal propensity to consume. The IS-LM model shows equilibrium in the goods market (IS) and the money market (LM).

## Inflation and unemployment
Inflation is a sustained rise in the general price level. The Phillips curve described an inverse link between inflation and unemployment in the short run.

## Worked example
If MPC is 0.8, the multiplier is 1 / (1 - 0.8) = 5. An extra 100 of spending raises income by up to 500.

## Common traps
- Using MPS instead of MPC in the multiplier formula. The formula can be written 1 / MPS, since MPS = 1 - MPC.
- Mixing nominal and real values.

## Exam tip
Check whether a question is in the short run or long run before you pick the Phillips curve answer.', 3),
('78086a5c-dc8b-534b-9ae7-0d5e1e49b8ea', 'a7d71373-7c5d-7b7a-8668-4adb4925a62c', 'Statistics and econometrics', '# Statistics and econometrics

Econometrics uses statistics to test economic ideas with data.

## Regression
The ordinary least squares (OLS) method chooses coefficients that minimise the sum of squared errors. By the Gauss-Markov theorem, OLS is the best linear unbiased estimator (BLUE) when its classical assumptions hold. R squared shows the share of variation explained by the model.

## Problems
- Multicollinearity: explanatory variables move closely together.
- Heteroscedasticity: the error variance is not constant.
- Autocorrelation: errors are related over time. The Durbin-Watson statistic tests for it.

## Testing
A t-test checks one coefficient. An F-test checks the model as a whole. A small p-value is evidence against the null hypothesis.

## Worked example
A regression of spending on income gives a slope of 0.7. A one-unit rise in income is linked to a 0.7 rise in spending, on average, in that sample.

## Common traps
- Reading a high R squared as proof of cause.
- Forgetting that multicollinearity makes individual coefficients unstable, though it does not bias them.

## Exam tip
Match each problem to its common test or symptom before you choose a remedy.', 3),
('322e82af-c535-56f0-94cf-6f043235ebf0', '5dd3e5da-4a08-761b-801e-bf613a5fdf0f', 'Mathematical economics', '# Mathematical economics

Mathematical economics states economic ideas as equations so that results can be derived exactly.

## Tools
- Derivatives give marginal values, such as marginal cost from a cost function.
- Unconstrained optimisation sets the first derivative to zero. For a maximum the second derivative is negative.
- The Lagrange method handles optimisation under a constraint.
- Matrices and determinants solve systems of linear equations.
- Leontief''s input-output model shows how industries use each other''s output.
- Game theory studies strategic choice. A Nash equilibrium is where no player gains by changing strategy alone.

## Worked example
Profit = 20q - q squared. The first derivative is 20 - 2q = 0, so q = 10. The second derivative is -2, which is negative, so profit is a maximum. Profit at q = 10 is 200 - 100 = 100.

## Common traps
- Stopping at the first-order condition without checking the second.
- Treating a Nash equilibrium as the best joint outcome. The prisoner''s dilemma shows that it may not be.

## Exam tip
Write the objective and the constraint separately before setting up a Lagrangian.', 3),
('07595315-320a-5c2b-aa42-e45b0f2385f4', '483c1af4-1331-7b82-8c24-5852f88dc506', 'International economics', '# International economics

International economics explains why countries trade and how trade and money flows are managed.

## Trade theory
Adam Smith argued for absolute advantage. Ricardo showed that trade can benefit both countries when each specialises where its opportunity cost is lower, which is comparative advantage. The Heckscher-Ohlin theory says a country exports goods that use its abundant factor intensively.

## Policy
A tariff is a tax on imports. A quota limits their quantity. The WTO sets rules for trade among members.

## Payments
The balance of payments records a country''s transactions with the rest of the world, in the current account and the capital account. The exchange rate is the price of one currency in terms of another.

## Worked example
Country A makes 1 unit of cloth with 2 units of labour and 1 unit of wheat with 1 unit of labour. Country B needs 3 for cloth and 2 for wheat. A''s opportunity cost of cloth is 2 wheat; B''s is 1.5. B has the comparative advantage in cloth.

## Common traps
- Mixing up absolute and comparative advantage.
- Reading a current account deficit as automatically bad.

## Exam tip
Compare opportunity costs, not total labour hours.', 3),
('995f6ef9-7351-5e9d-9071-0c07cbbb4592', '041a9d42-ae0b-770b-8f51-73aacfcc70c1', 'Public economics', '# Public economics

Public economics studies what governments do through taxes and spending.

## Why governments act
Public goods are non-rival and non-excludable, so private markets under-supply them. Musgrave described three functions of the budget: allocation, distribution and stabilisation.

## Taxes
Direct taxes, such as income tax, fall on the person who bears them. Indirect taxes are charged on goods and services. The Goods and Services Tax (GST) began on 1 July 2017 after the 101st Constitutional Amendment.

## Deficits
Fiscal deficit = total expenditure minus total receipts excluding borrowing. Primary deficit = fiscal deficit minus interest payments. The FRBM Act, 2003 sets rules for fiscal discipline.

## Federal finance
Finance Commissions, appointed under Article 280, recommend how tax revenue is shared between the Union and the states.

## Worked example
If the fiscal deficit is 6 lakh crore and interest payments are 4 lakh crore, the primary deficit is 2 lakh crore.

## Common traps
- Calling any government-provided good a public good. Public goods are defined by non-rivalry and non-excludability.
- Mixing up revenue deficit and fiscal deficit.

## Exam tip
Write each deficit as a one-line formula.', 3),
('f5f2409b-bad2-5aee-90f7-4a9a1172dddc', '76cd84b1-9cb7-70cf-8d4c-519bd0dabd2b', 'Money and banking', '# Money and banking

This unit covers what money is, how its supply is set and how a central bank steers the economy.

## Money
Money acts as a medium of exchange, a unit of account and a store of value. The quantity theory of money is written MV = PT. A bank deposit can support loans several times its size: with a simple reserve ratio the multiplier is 1 / reserve ratio.

## Central bank tools
The RBI uses the repo rate, the cash reserve ratio, the statutory liquidity ratio and open market operations. A six-member Monetary Policy Committee, set up under the RBI Act after the 2016 amendment, decides the policy rate.

## Worked example
With a reserve ratio of 10%, the simple money multiplier is 1 / 0.10 = 10. A new deposit of 100 can support up to 1000 in total deposits.

## Common traps
- Treating the simple multiplier as exact. Cash held by the public lowers it.
- Mixing up the repo rate and the CRR as tools.

## Exam tip
State the direction: raising the repo rate makes borrowing dearer and tends to cool demand.', 3),
('9ac7235a-d2f2-5470-8108-3fa4fdca8632', '097fe144-7e0a-72c1-8472-cd4ce3cac744', 'Growth and development economics', '# Growth and development economics

Growth is a rise in output. Development also includes health, education and wider choices.

## Growth models
The Harrod-Domar model links growth to the saving rate and the capital-output ratio: g = s / v. The Solow model adds labour and technology, and shows an economy moving to a steady state where capital per worker is constant. Endogenous growth models, by Romer and Lucas, explain technology and human capital as results of choices inside the economy.

## Development ideas
Lewis described a dual economy with a surplus labour sector. Rostow described five stages of growth. Kuznets proposed that inequality first rises, then falls as income grows. Amartya Sen stressed capabilities.

## Measures
The Human Development Index (HDI) combines health, education and income.

## Worked example
If the saving rate is 20% and the capital-output ratio is 4, the Harrod-Domar growth rate is 0.20 / 4 = 5%.

## Common traps
- Using GDP growth alone as a sign of development.
- Confusing exogenous technology in Solow with endogenous technology in newer models.

## Exam tip
Learn the formula g = s / v and what each symbol stands for.', 3),
('2d3c9c46-9064-5a23-ad68-922f7bcad86b', 'e0b392ed-77c3-7940-86b7-093678683902', 'Environmental economics and demography', '# Environmental economics and demography

Environmental economics values nature and designs policy. Demography studies populations.

## Environment
An externality is a cost or benefit that falls on others. Pollution is a negative externality. A Pigouvian tax sets a charge equal to the harm. The Coase theorem says that with clear property rights and low bargaining costs, parties can settle externalities by themselves. Hardin''s tragedy of the commons (1968) describes overuse of shared resources.

## Demography
Birth rate and death rate give natural growth. The demographic transition moves a population from high birth and death rates to low ones. The total fertility rate that keeps a population steady is about 2.1 children per woman. Census 2011 counted about 121 crore people in India. Malthus argued that population grows faster than food.

## Worked example
A factory dumps waste in a river. A tax equal to the damage makes the factory pay the full social cost, so it cuts output or cleans its process.

## Common traps
- Treating a Pigouvian tax and a licence fee as the same.
- Taking the replacement level fertility figure as exact for every country.

## Exam tip
Tag each name to an idea: Pigou (tax), Coase (bargaining), Hardin (commons), Malthus (population).', 3),
('daf29d15-1657-50c9-a34f-72c5e272f689', '50169774-10a3-7c35-888e-9df8cd477401', 'Indian economy', '# Indian economy

This unit follows how India''s economy is planned, reformed and structured.

## Planning
The first Five Year Plan ran from 1951 to 1956. The second plan used the Mahalanobis model with a stress on heavy industry. NITI Aayog replaced the Planning Commission on 1 January 2015.

## Reforms
The 1991 reforms cut licensing, lowered trade barriers and opened sectors to foreign investment.

## Sectors
Agriculture still employs a large share of workers but contributes a smaller share of output. The Green Revolution raised wheat and rice output from the 1960s. Services form the largest part of GDP.

## Tax
GST, introduced on 1 July 2017, unified most indirect taxes.

## Worked example
Employment share and output share can differ. If a sector has 40% of workers but produces 15% of output, its output per worker is well below the national average.

## Common traps
- Treating NITI Aayog as a body with the same planning powers as the old Planning Commission.
- Mixing up the Green Revolution crops (mainly wheat and rice) with later changes in other crops.

## Exam tip
Learn four anchor years: 1951 (first plan), 1991 (reforms), 2015 (NITI Aayog), 2017 (GST).', 3)
) AS v(id, topic, title, body, mins) WHERE EXISTS (SELECT 1 FROM "Topic" t WHERE t."id" = v.topic::uuid)
ON CONFLICT DO NOTHING;
COMMIT;
