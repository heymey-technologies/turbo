# TNPSC Group 4 official topic map (`g4-official.yaml`)

TNPSC Group 4 (exam code `tnpsc-group-4`, which also recruits Village Administrative Officers) is the first of the five
focus exams (`docs/content/FOCUS_EXAMS.md`). Its topics were spread over nine overlapping files. `g4-official.yaml` is
one clean map built line by line from the current official syllabus. It is `in_review`: a reviewer checks it against the
PDF in Desk before anything changes for learners. No other syllabus file was edited or deleted, and no SQL was written.

## (a) Official sources

Retrieved on 2026-12-14 (08:18 UTC) from `tnpsc.gov.in` at about one request per second with the generic crawler name
`HeyMeyResearchBot/1.0`. The site has no `robots.txt` (the request returns 404). Raw copies are in
`content/raw/tnpsc-g4/` (git-ignored).

| What | URL |
| --- | --- |
| Syllabus index (row "Combined Civil Services Examination - IV (Group-IV Services)") | https://tnpsc.gov.in/English/syllabus.html |
| Group IV syllabus PDF, code 496, "Dated: 12.12.2024". English text on pages 1-4, a Tamil version on pages 5-8 | https://tnpsc.gov.in/static_pdf/syllabus/496_Group%20IV%20Syllabus.pdf |
| Group II and IIA prelims syllabus PDF, code 495 (also dated 12.12.2024), read only to decide `shared_with` | https://tnpsc.gov.in/static_pdf/syllabus/495_Group%20II%20and%20IIA%20prelims.pdf |

What the PDF says about the paper: one OMR paper at SSLC standard with Part A General Studies (75 questions: Unit I 5,
Unit II 5, Unit III 10, Unit IV 15, Unit V 20, Unit VI 20), Part B Aptitude and Mental Ability (25: Aptitude 15,
Reasoning 10) and Part C Tamil Eligibility-cum-Scoring Test (100). Differently abled candidates take Part C General
English (100) instead. Negative marking, timing and marks are not in the syllabus PDF; take them from the notification.

## How the map is built

- **One topic per official line**, or per natural group where a line is a few words (for example "Union Executive,
  Union Legislature"). Each topic's `source` is the PDF URL with `#page=N`.
- **Subjects:** one per unit of Part A (`g4-tn-gs-u1` to `u6`), two for Part B (`g4-tn-apt-u1`, `g4-tn-apt-u2`), one
  for Part C Tamil (`g4-tn-tamil`) and one for Part C General English (`g4-tn-english`).
- **Ids:** an existing id is reused whenever an existing topic clearly covers the same line, keeping its original
  `code`, so learners' lamps and the attached lessons and questions stay with it. The order of preference was the R29
  official ids, then the `full-*` and `v2-*` ids. No id is used twice in the map. Only the `name` is rewritten to follow
  the official wording.
- **New ids** follow the R29 convention (`scripts/content/syllabus-r29/lib.mjs`, same as `tools/gen-syllabi-v2.mjs`):
  `code = <subject code>.<slug(name)>` and `id = sha256("heymey-topic:" + code)` shaped as a UUIDv7. They are stable
  as long as the code does not change.
- **`shared_with`:** `tnpsc-group-2` and `tnpsc-group-2a` on every Part A line that also appears in the Group II/IIA
  prelims syllabus (495). The only Part A line that does not is "food adulterants". Part B also carries `tnpsc-group-1`,
  because R29 already established that the Part B text is the same in the Group 1 prelims syllabus (497). Part C General
  English is word for word the same as the 495 Part C General English, so it is shared with 2 and 2A. Part C Tamil is
  not shared, because its Tamil text could not be compared.
- **Part C Tamil:** the detail is Tamil script in a legacy font that `pdftotext` cannot read. The map keeps only the
  seven R29 unit headings, with the question counts per unit (25, 15, 15, 10, 15, 5, 15), which do extract. **A person
  must type the detailed Tamil headings from pages 2-3 of the PDF** before this part can be split line by line.
  Nothing was guessed.
- **Current affairs:** Units I, II, IV and V each end with "Current affairs", and Unit V also has "Current
  socio-economic issues". Each is one topic (4 new ids) so that the daily current-affairs sets can be attached per unit.

Counts: **107 topics** (Part A 64, Part B 15, Part C Tamil 7, Part C General English 21). **101 reused ids** (47 from
`full-tnpsc-gs.yaml`, 22 from `r29-tnpsc.yaml`, 21 from `full-tnpsc-general-english.yaml`, 11 from
`full-tamil-nadu.yaml`) and **6 new ids**.

Points for the reviewer:
- `417bea63` (old name "Indian National Congress and the emergence of leaders") now covers only the Indian National
  Congress, and the named leaders are a separate new topic, because the Group 4 line lists 14 leaders by name
  (including Muthulakshmi Ammaiyar and Muvalur Ramamirtham, who are not in the Group 2 list). Its existing lesson
  covers both, so either trim the lesson or merge the two topics back.
- `17498c3a` comes from `full-tamil-nadu.yaml` ("Political parties and the political system in Tamil Nadu"). The
  official line covers Tamil Nadu and India.
- Part B reuses the R29 ids, as asked. The `v2-quant` and `v2-reasoning` duplicates hold far more questions (12 to 14
  each, against 1 to 3 on the R29 ids), and `tools/gen-content-sql.mjs` (REMAP) currently sends the old seed
  questions to those `v2-*` ids. Before the `v2-*` topics lose their Group 4 tag, move their Group 4 questions to the
  R29 ids, or learners will lose them.

## (b) Mapping: official line to topic id

| # | Part / unit | Official line (PDF page) | Topic | Topic id | Reused from |
| --- | --- | --- | --- | --- | --- |
| 1 | Part A General Studies · Unit I General Science | Nature of Universe - Measurement of physical quantities (p. 1) | Nature of the universe and measurement of physical quantities | `d67877b1-38d5-7372-8cc1-c0a23ac6d92b` | `full-tnpsc-gs.yaml` (`tnpsc-gs.nature-of-the-universe-and-measurement-of-physical-quantities`) |
| 2 | Part A General Studies · Unit I General Science | General scientific laws in motion - force, pressure, and energy (p. 1) | General scientific laws of motion: force, pressure and energy | `0dc6c3c4-951e-70bb-845f-3c7177c4b512` | `full-tnpsc-gs.yaml` (`tnpsc-gs.laws-of-motion-force-pressure-and-energy`) |
| 3 | Part A General Studies · Unit I General Science | Everyday application of the basic principles of mechanics, electricity, magnetism, light, sound, heat, and nuclear physics in our daily life (p. 1) | Everyday applications of mechanics, electricity, magnetism, light, sound, heat and nuclear physics | `34db051a-0569-739a-8bf3-d11d894ee4d1` | `full-tnpsc-gs.yaml` (`tnpsc-gs.mechanics-electricity-magnetism-light-sound-and-heat-in-daily-life`) |
| 4 | Part A General Studies · Unit I General Science | Elements and compounds, acids, bases, salts (p. 1) | Elements and compounds, acids, bases and salts | `aea5ee9a-828e-7f51-8bda-d1668b782a13` | `full-tnpsc-gs.yaml` (`tnpsc-gs.elements-compounds-acids-bases-and-salts`) |
| 5 | Part A General Studies · Unit I General Science | petroleum products, fertilizers, pesticides, metallurgy (p. 1) | Petroleum products, fertilizers, pesticides and metallurgy | `07ef2248-ee8e-7cbb-86f5-86200cbd37e5` | `full-tnpsc-gs.yaml` (`tnpsc-gs.petroleum-products-fertilisers-pesticides-and-metallurgy`) |
| 6 | Part A General Studies · Unit I General Science | food adulterants (p. 1) | Food adulterants | `14dfddfa-0672-70c9-8459-dc973d724a4e` | **new** (`g4-tn-gs-u1.food-adulterants`) |
| 7 | Part A General Studies · Unit I General Science | main concepts of life science, classification of living organisms (p. 1) | Main concepts of life science and classification of living organisms | `60ac45e7-37fd-7427-85af-088c52d75c09` | `full-tnpsc-gs.yaml` (`tnpsc-gs.classification-of-living-organisms`) |
| 8 | Part A General Studies · Unit I General Science | evolution, genetics, physiology (p. 1) | Evolution, genetics and physiology | `2b8318d0-e90d-738e-830b-bd9764a508f9` | `full-tnpsc-gs.yaml` (`tnpsc-gs.evolution-genetics-and-physiology`) |
| 9 | Part A General Studies · Unit I General Science | nutrition, health and hygiene, human diseases (p. 1) | Nutrition, health and hygiene, and human diseases | `8bda9636-f938-7196-8803-ccb6f50b1c86` | `full-tnpsc-gs.yaml` (`tnpsc-gs.nutrition-health-hygiene-and-human-diseases`) |
| 10 | Part A General Studies · Unit I General Science | Environmental science (p. 1) | Environmental science | `6ae3358c-fe57-7d56-8d70-d99c42590ea0` | `full-tnpsc-gs.yaml` (`tnpsc-gs.environmental-science-and-ecology`) |
| 11 | Part A General Studies · Unit I General Science | Latest inventions in science and technology (p. 1) | Latest inventions in science and technology | `2d106f96-57e3-7578-8a7b-350d0d30d8b2` | `full-tnpsc-gs.yaml` (`tnpsc-gs.latest-inventions-in-science-and-technology`) |
| 12 | Part A General Studies · Unit I General Science | Current affairs (p. 1) | Current affairs in science | `f02de9d5-e329-7c4d-84aa-30092b606155` | **new** (`g4-tn-gs-u1.current-affairs-in-science`) |
| 13 | Part A General Studies · Unit II Geography | Earth location - Physical features (p. 1) | Location and physical features | `b67158d0-d3b3-7b61-811a-1e8813de3597` | `full-tnpsc-gs.yaml` (`tnpsc-gs.location-and-physical-features-of-india`) |
| 14 | Part A General Studies · Unit II Geography | Monsoon, rainfall, weather, and climate (p. 1) | Monsoon, rainfall, weather and climate | `4ac3765f-88fc-7313-816c-4118f9caea73` | `full-tnpsc-gs.yaml` (`tnpsc-gs.monsoon-rainfall-weather-and-climate`) |
| 15 | Part A General Studies · Unit II Geography | Water resources - Rivers (p. 1) | Water resources and rivers | `483fc958-f23d-7ff4-8a06-aec07cb68462` | `full-tnpsc-gs.yaml` (`tnpsc-gs.rivers-and-water-resources`) |
| 16 | Part A General Studies · Unit II Geography | Soil, Minerals, and Natural resources (p. 1) | Soil, minerals and natural resources | `bff3c1ce-de4d-78d5-8f3e-51c6794228a5` | `full-tnpsc-gs.yaml` (`tnpsc-gs.soil-minerals-and-natural-resources`) |
| 17 | Part A General Studies · Unit II Geography | Forest and Wildlife (p. 1) | Forest and wildlife | `df50e9ae-8648-7ac3-8025-9f673fd95cf8` | `full-tnpsc-gs.yaml` (`tnpsc-gs.forest-and-wildlife`) |
| 18 | Part A General Studies · Unit II Geography | Agriculture pattern (p. 1) | Agricultural pattern | `985d3fb4-f71e-7e55-8944-d92b7f83d837` | `full-tnpsc-gs.yaml` (`tnpsc-gs.agricultural-pattern`) |
| 19 | Part A General Studies · Unit II Geography | Transport - Communication (p. 1) | Transport and communication | `939c4c1d-acc7-7c06-83fb-7d99b00359cf` | `full-tnpsc-gs.yaml` (`tnpsc-gs.transport-and-communication`) |
| 20 | Part A General Studies · Unit II Geography | Population density and distribution in Tamil Nadu and India (p. 1) | Population density and distribution in Tamil Nadu and India | `9eae7ed6-0e23-7397-8fe6-de9041a11bbb` | `full-tnpsc-gs.yaml` (`tnpsc-gs.population-density-and-distribution`) |
| 21 | Part A General Studies · Unit II Geography | Calamities - Disaster management - Environment - Climate change (p. 1) | Calamities, disaster management, environment and climate change | `41df019f-7505-71a4-81aa-da0f7434d95a` | `full-tnpsc-gs.yaml` (`tnpsc-gs.calamities-disaster-management-and-climate-change`) |
| 22 | Part A General Studies · Unit II Geography | Geographical landmarks (p. 1) | Geographical landmarks | `68bf80c1-253e-757a-85cf-f5f6a37928d3` | `full-tnpsc-gs.yaml` (`tnpsc-gs.geographical-landmarks`) |
| 23 | Part A General Studies · Unit II Geography | Current affairs (p. 1) | Current affairs in geography | `b5d6d77c-03b9-73d4-8090-d20f21bf40b3` | **new** (`g4-tn-gs-u2.current-affairs-in-geography`) |
| 24 | Part A General Studies · Unit III History, Culture of India and Indian National Movement | Indus Valley Civilization (p. 1) | Indus Valley Civilization | `e6a278bb-2536-7ce7-84a8-78aab9ff7c92` | `full-tnpsc-gs.yaml` (`tnpsc-gs.indus-valley-civilisation`) |
| 25 | Part A General Studies · Unit III History, Culture of India and Indian National Movement | Guptas, Delhi Sultans, Mughals, and Marathas (p. 1) | Guptas, Delhi Sultans, Mughals and Marathas | `2751e944-8f8d-76f8-8728-d964bad20851` | `full-tnpsc-gs.yaml` (`tnpsc-gs.guptas-delhi-sultans-mughals-and-marathas`) |
| 26 | Part A General Studies · Unit III History, Culture of India and Indian National Movement | South Indian History (p. 1) | South Indian history | `a337bd43-a277-7d86-8424-5950b0e7339a` | `full-tnpsc-gs.yaml` (`tnpsc-gs.south-indian-history`) |
| 27 | Part A General Studies · Unit III History, Culture of India and Indian National Movement | National Renaissance - Early uprising against British Rule (p. 1) | National renaissance and early uprisings against British rule | `7d717c5b-f66a-761c-8aa9-f80ee6f175a2` | `full-tnpsc-gs.yaml` (`tnpsc-gs.national-renaissance-and-early-uprisings-against-british-rule`) |
| 28 | Part A General Studies · Unit III History, Culture of India and Indian National Movement | Indian National Congress (p. 1) | Indian National Congress | `417bea63-9f9a-705f-8d43-4b33356b47dc` | `full-tnpsc-gs.yaml` (`tnpsc-gs.indian-national-congress-and-the-emergence-of-leaders`) |
| 29 | Part A General Studies · Unit III History, Culture of India and Indian National Movement | Emergence of Leaders - B.R.Ambedkar, Bhagat Singh, Bharathiar, V.O.Chidambaranar, Thanthai Periyar, Jawaharlal Nehru, Rabindranath Tagore, Kamarajar, Mahatma Gandhi, Maulana Abul Kalam Azad, Rajaji, Subhash Chandra Bose, Muthulaksmi Ammaiyar, Muvalur Ramamirtham, and other National Leaders (p. 1) | Emergence of leaders: Ambedkar, Bhagat Singh, Bharathiar, V.O. Chidambaranar, Periyar, Nehru, Tagore, Kamarajar, Gandhi, Azad, Rajaji, Bose, Muthulakshmi Ammaiyar, Muvalur Ramamirtham and others | `9d72d80e-58ef-78fc-8999-d3806b1c5cba` | **new** (`g4-tn-gs-u3.emergence-of-leaders-ambedkar-bhagat-singh-bharathia`) |
| 30 | Part A General Studies · Unit III History, Culture of India and Indian National Movement | Different modes of agitation of Tamil Nadu and movements (p. 1) | Different modes of agitation in Tamil Nadu and movements | `a893e028-df78-70de-8482-6da5e1ebd466` | `full-tnpsc-gs.yaml` (`tnpsc-gs.different-modes-of-agitation-in-the-freedom-struggle`) |
| 31 | Part A General Studies · Unit III History, Culture of India and Indian National Movement | Characteristics of Indian Culture, Unity in Diversity - Race, Language, Custom (p. 1) | Characteristics of Indian culture; unity in diversity: race, language, custom | `9ffdc563-8ac6-77fe-844a-9636696edfdf` | `full-tnpsc-gs.yaml` (`tnpsc-gs.characteristics-of-indian-culture-and-unity-in-diversity`) |
| 32 | Part A General Studies · Unit III History, Culture of India and Indian National Movement | India as a secular state (p. 1) | India as a secular state | `650add24-6763-760e-8325-6269812b4d45` | `full-tnpsc-gs.yaml` (`tnpsc-gs.india-as-a-secular-state`) |
| 33 | Part A General Studies · Unit IV Indian Polity | Constitution of India - Preamble to the Constitution - Salient features of the Constitution (p. 1) | Constitution of India: Preamble and salient features | `de1019f6-8e16-7948-8022-b9c5b12ec9c9` | `full-tnpsc-gs.yaml` (`tnpsc-gs.preamble-and-salient-features-of-the-constitution`) |
| 34 | Part A General Studies · Unit IV Indian Polity | Union, State, and Union Territory (p. 1) | Union, State and Union Territory | `f5352206-d1f3-7ff0-8349-52ab01784d8d` | `full-tnpsc-gs.yaml` (`tnpsc-gs.union-states-and-union-territories`) |
| 35 | Part A General Studies · Unit IV Indian Polity | Citizenship, Fundamental Rights, Fundamental Duties, Directive Principles of State Policy (p. 1) | Citizenship, Fundamental Rights, Fundamental Duties and Directive Principles of State Policy | `7beeb3a9-d3a2-7db8-8cd1-54df7a9c62c4` | `full-tnpsc-gs.yaml` (`tnpsc-gs.citizenship-fundamental-rights-fundamental-duties-and-directive-principles`) |
| 36 | Part A General Studies · Unit IV Indian Polity | Union Executive, Union Legislature (p. 1) | Union Executive and Union Legislature | `a084ee3d-bd34-71a5-8611-c5de77e9eaeb` | `full-tnpsc-gs.yaml` (`tnpsc-gs.union-executive-and-union-legislature`) |
| 37 | Part A General Studies · Unit IV Indian Polity | State Executive, State Legislature (p. 1) | State Executive and State Legislature | `aff08488-d1eb-7c5a-8970-97547dd138ce` | `full-tnpsc-gs.yaml` (`tnpsc-gs.state-executive-and-state-legislature`) |
| 38 | Part A General Studies · Unit IV Indian Polity | Local Governments, Panchayat Raj (p. 1) | Local governments and Panchayat Raj | `60dfc9fd-7f5b-7bcc-8ff5-ccf6a3756872` | `full-tnpsc-gs.yaml` (`tnpsc-gs.local-governments-and-panchayat-raj`) |
| 39 | Part A General Studies · Unit IV Indian Polity | Spirit of federalism: Centre - State relationships (p. 1) | Spirit of federalism: Centre-State relationships | `56e1c24a-ebc5-73c5-83ee-f6f17bc1529f` | `full-tnpsc-gs.yaml` (`tnpsc-gs.centre-state-relations-and-the-spirit-of-federalism`) |
| 40 | Part A General Studies · Unit IV Indian Polity | Election - Judiciary in India - Rule of Law (p. 1) | Elections, the judiciary in India and the rule of law | `e9ac55e0-6c59-74ff-87d8-4aa8bd35c9f0` | `full-tnpsc-gs.yaml` (`tnpsc-gs.elections-the-judiciary-and-the-rule-of-law`) |
| 41 | Part A General Studies · Unit IV Indian Polity | Corruption in public life - Anti-Corruption measures - Lokpal and Lokayukta (p. 1) | Corruption in public life, anti-corruption measures, Lokpal and Lokayukta | `2e84f75f-b51c-7e79-8712-85506bd4a697` | `full-tnpsc-gs.yaml` (`tnpsc-gs.corruption-in-public-life-lokpal-and-lokayukta`) |
| 42 | Part A General Studies · Unit IV Indian Polity | Right to Information - Consumer Protection Forums - Human Rights Charter (p. 1) | Right to Information, Consumer Protection Forums and the Human Rights Charter | `4c63347a-d5f7-7d4b-85da-4175eb597233` | `full-tnpsc-gs.yaml` (`tnpsc-gs.right-to-information-consumer-protection-and-human-rights`) |
| 43 | Part A General Studies · Unit IV Indian Polity | Empowerment of Women (p. 1) | Empowerment of women | `d93eb79f-9fe9-7c1b-8729-79fffb813429` | `full-tnpsc-gs.yaml` (`tnpsc-gs.empowerment-of-women`) |
| 44 | Part A General Studies · Unit IV Indian Polity | Political parties and political system in Tamil Nadu and India (p. 1) | Political parties and the political system in Tamil Nadu and India | `17498c3a-0910-7c8c-84d1-b5fabac929b6` | `full-tamil-nadu.yaml` (`tamil-nadu.political-parties-and-the-political-system-in-tamil-nadu`) |
| 45 | Part A General Studies · Unit IV Indian Polity | Current affairs (p. 1) | Current affairs in polity | `1054944b-2c20-7636-8e58-7e79b24558f6` | **new** (`g4-tn-gs-u4.current-affairs-in-polity`) |
| 46 | Part A General Studies · Unit V Indian Economy and Development Administration in Tamil Nadu | Nature of Indian economy (p. 1) | Nature of the Indian economy | `7f9c51f6-b6e1-7ff0-8f5e-3173df9b752c` | `full-tnpsc-gs.yaml` (`tnpsc-gs.nature-of-the-indian-economy`) |
| 47 | Part A General Studies · Unit V Indian Economy and Development Administration in Tamil Nadu | Five-year plan models - an assessment - Planning Commission and Niti Aayog (p. 1) | Five-year plan models (an assessment), Planning Commission and NITI Aayog | `1412a1a2-a07f-7245-8e71-6ae3e42197d4` | `full-tnpsc-gs.yaml` (`tnpsc-gs.five-year-plans-the-planning-commission-and-niti-aayog`) |
| 48 | Part A General Studies · Unit V Indian Economy and Development Administration in Tamil Nadu | Sources of revenue - Reserve Bank of India - Finance Commission (p. 1) | Sources of revenue, Reserve Bank of India and Finance Commission | `002bc0bc-2b12-7176-89c6-54291a3fdfe3` | `full-tnpsc-gs.yaml` (`tnpsc-gs.sources-of-revenue-the-reserve-bank-of-india-and-the-finance-commission`) |
| 49 | Part A General Studies · Unit V Indian Economy and Development Administration in Tamil Nadu | Resource sharing between Union and State Governments - Goods and Services Tax (p. 1) | Resource sharing between Union and State Governments; Goods and Services Tax | `1df37c49-40a8-7a49-896a-6d47618fb85e` | `full-tnpsc-gs.yaml` (`tnpsc-gs.goods-and-services-tax-and-union-state-resource-sharing`) |
| 50 | Part A General Studies · Unit V Indian Economy and Development Administration in Tamil Nadu | Economic trends - Employment generation, Land reforms and Agriculture (p. 1) | Economic trends: employment generation, land reforms and agriculture | `af67278d-13d1-7839-801b-8c62c7cb461b` | `full-tnpsc-gs.yaml` (`tnpsc-gs.employment-generation-land-reforms-and-agriculture`) |
| 51 | Part A General Studies · Unit V Indian Economy and Development Administration in Tamil Nadu | Application of Science and Technology in Agriculture (p. 1) | Application of science and technology in agriculture | `aeb551f0-68ea-7771-861f-255d336c8b3a` | `full-tnpsc-gs.yaml` (`tnpsc-gs.science-and-technology-in-agriculture`) |
| 52 | Part A General Studies · Unit V Indian Economy and Development Administration in Tamil Nadu | Industrial growth - Rural Welfare oriented programmes (p. 1) | Industrial growth and rural welfare oriented programmes | `e5182bc6-92ad-7afd-8cad-837d47799acb` | `full-tnpsc-gs.yaml` (`tnpsc-gs.industrial-growth-and-rural-welfare-programmes`) |
| 53 | Part A General Studies · Unit V Indian Economy and Development Administration in Tamil Nadu | Social problems - Population, Education, Health, Employment, Poverty (p. 1) | Social problems: population, education, health, employment and poverty | `8b172cea-619a-76a6-8291-f042eca9ce84` | `full-tnpsc-gs.yaml` (`tnpsc-gs.social-problems-population-education-health-employment-and-poverty`) |
| 54 | Part A General Studies · Unit V Indian Economy and Development Administration in Tamil Nadu | Social Justice and Social Harmony as the cornerstones of socio-economic development (p. 1) | Social justice and social harmony as the cornerstones of socio-economic development | `acd8f3e4-07bf-7ec4-8d10-1dff5b2a8ecc` | `full-tamil-nadu.yaml` (`tamil-nadu.social-justice-and-the-tamil-nadu-development-model`) |
| 55 | Part A General Studies · Unit V Indian Economy and Development Administration in Tamil Nadu | Education and Health systems in Tamil Nadu (p. 1) | Education and health systems in Tamil Nadu | `d7ffc03a-b7b1-774d-8316-ca14e581643f` | `full-tamil-nadu.yaml` (`tamil-nadu.education-and-health-systems-in-tamil-nadu`) |
| 56 | Part A General Studies · Unit V Indian Economy and Development Administration in Tamil Nadu | Geography of Tamil Nadu and its impact on economic growth (p. 1) | Geography of Tamil Nadu and its impact on economic growth | `93fc2214-7ac6-726f-8f5f-925a11d895a5` | `full-tamil-nadu.yaml` (`tamil-nadu.geography-of-tamil-nadu-and-its-economic-impact`) |
| 57 | Part A General Studies · Unit V Indian Economy and Development Administration in Tamil Nadu | Welfare schemes of Government (p. 1) | Welfare schemes of the Government | `47871eff-0e8a-7be0-81af-bd391ff6f06e` | `full-tamil-nadu.yaml` (`tamil-nadu.welfare-schemes-of-tamil-nadu`) |
| 58 | Part A General Studies · Unit V Indian Economy and Development Administration in Tamil Nadu | Current socio-economic issues; Current affairs (p. 1) | Current socio-economic issues and current affairs | `8afabc37-4467-7a62-8eea-3689d0cbbd12` | **new** (`g4-tn-gs-u5.current-socio-economic-issues-and-current-affairs`) |
| 59 | Part A General Studies · Unit VI History, Culture, Heritage and Socio-Political Movements of Tamil Nadu | History of Tamil Society, related archaeological discoveries (p. 1) | History of Tamil society and related archaeological discoveries | `9549dc40-48b6-7626-863f-10029fb9c465` | `full-tamil-nadu.yaml` (`tamil-nadu.history-of-tamil-society-and-archaeological-discoveries`) |
| 60 | Part A General Studies · Unit VI History, Culture, Heritage and Socio-Political Movements of Tamil Nadu | Tamil Literature from Sangam age till contemporary times (p. 1) | Tamil literature from the Sangam age till contemporary times | `66dd2807-9cf7-7f96-8c05-ff8a5e593572` | `full-tamil-nadu.yaml` (`tamil-nadu.tamil-literature-from-the-sangam-age-to-today`) |
| 61 | Part A General Studies · Unit VI History, Culture, Heritage and Socio-Political Movements of Tamil Nadu | Thirukkural - Significance as a Secular Literature - Relevance to everyday life - Impact of Thirukkural on Humanity - Thirukkural and Universal Values - Relevance to Socio-politico-economic affairs - Philosophical content in Thirukkural (p. 1) | Thirukkural: secular literature, relevance to everyday life, impact on humanity, universal values, socio-politico-economic relevance and philosophical content | `18a705a3-c505-799a-86ea-6c03b8cdc46d` | `full-tamil-nadu.yaml` (`tamil-nadu.thirukkural`) |
| 62 | Part A General Studies · Unit VI History, Culture, Heritage and Socio-Political Movements of Tamil Nadu | Role of Tamil Nadu in freedom struggle - Early agitations against British Rule (p. 1-2) | Role of Tamil Nadu in the freedom struggle and early agitations against British rule | `a1b18a95-6026-7a01-877c-f0575b92f3c7` | `full-tamil-nadu.yaml` (`tamil-nadu.role-of-tamil-nadu-in-the-freedom-struggle`) |
| 63 | Part A General Studies · Unit VI History, Culture, Heritage and Socio-Political Movements of Tamil Nadu | Role of women in freedom struggle (p. 2) | Role of women in the freedom struggle | `11dff37e-5668-7168-814f-8b7a81f43d6d` | `full-tamil-nadu.yaml` (`tamil-nadu.role-of-women-in-the-freedom-struggle`) |
| 64 | Part A General Studies · Unit VI History, Culture, Heritage and Socio-Political Movements of Tamil Nadu | Various Social reformers, Social reform movements and Social transformation of Tamil Nadu (p. 2) | Social reformers, social reform movements and social transformation of Tamil Nadu | `2f6eaa81-9ab0-71a6-8d6b-39278aade8eb` | `full-tamil-nadu.yaml` (`tamil-nadu.social-reform-movements-in-tamil-nadu`) |
| 65 | Part B Aptitude and Mental Ability · Unit I Aptitude | Simplification (p. 2) | Simplification | `1f0649f5-7838-70f4-8a69-785bfa491def` | `r29-tnpsc.yaml` (`r29-tn-common-pre-aptitude.simplification`) |
| 66 | Part B Aptitude and Mental Ability · Unit I Aptitude | Percentage (p. 2) | Percentage | `9b707e95-3152-7621-8d52-ce93048751b2` | `r29-tnpsc.yaml` (`r29-tn-common-pre-aptitude.percentage`) |
| 67 | Part B Aptitude and Mental Ability · Unit I Aptitude | Highest Common Factor (HCF) - Lowest Common Multiple (LCM) (p. 2) | Highest Common Factor and Lowest Common Multiple | `81a9cd9a-138d-7a38-8aef-0a88597de8ec` | `r29-tnpsc.yaml` (`r29-tn-common-pre-aptitude.highest-common-factor-and-lowest-common-multiple`) |
| 68 | Part B Aptitude and Mental Ability · Unit I Aptitude | Ratio and Proportion (p. 2) | Ratio and Proportion | `287d2142-a7b9-7703-87cd-c757810aa45f` | `r29-tnpsc.yaml` (`r29-tn-common-pre-aptitude.ratio-and-proportion`) |
| 69 | Part B Aptitude and Mental Ability · Unit I Aptitude | Simple Interest (p. 2) | Simple Interest | `a7f21a9c-b310-743a-830c-7b1b68632e5b` | `r29-tnpsc.yaml` (`r29-tn-common-pre-aptitude.simple-interest`) |
| 70 | Part B Aptitude and Mental Ability · Unit I Aptitude | Compound Interest (p. 2) | Compound Interest | `74c77852-9aec-7fa9-8750-809178e2be06` | `r29-tnpsc.yaml` (`r29-tn-common-pre-aptitude.compound-interest`) |
| 71 | Part B Aptitude and Mental Ability · Unit I Aptitude | Area (p. 2) | Area | `d82ed3f0-a49d-7ac2-8c44-4fef44a21a6c` | `r29-tnpsc.yaml` (`r29-tn-common-pre-aptitude.area`) |
| 72 | Part B Aptitude and Mental Ability · Unit I Aptitude | Volume (p. 2) | Volume | `535b727d-c344-739c-8ca9-bc8085677230` | `r29-tnpsc.yaml` (`r29-tn-common-pre-aptitude.volume`) |
| 73 | Part B Aptitude and Mental Ability · Unit I Aptitude | Time and Work (p. 2) | Time and Work | `53ebb4c2-0a60-7e7c-8fe0-25e4c6cf47b7` | `r29-tnpsc.yaml` (`r29-tn-common-pre-aptitude.time-and-work`) |
| 74 | Part B Aptitude and Mental Ability · Unit II Reasoning | Logical Reasoning (p. 2) | Logical Reasoning | `6823ae94-ce23-716f-817a-a11a8c918a8c` | `r29-tnpsc.yaml` (`r29-tn-common-pre-aptitude.logical-reasoning`) |
| 75 | Part B Aptitude and Mental Ability · Unit II Reasoning | Puzzles (p. 2) | Puzzles | `4c01650e-fc36-7e87-8e52-51c7d40c16ed` | `r29-tnpsc.yaml` (`r29-tn-common-pre-aptitude.puzzles`) |
| 76 | Part B Aptitude and Mental Ability · Unit II Reasoning | Dice (p. 2) | Dice | `5e6887cd-652a-7ac1-8099-db3b49eb597e` | `r29-tnpsc.yaml` (`r29-tn-common-pre-aptitude.dice`) |
| 77 | Part B Aptitude and Mental Ability · Unit II Reasoning | Visual Reasoning (p. 2) | Visual Reasoning | `1c01533b-a56b-72be-8b5b-f3929f8c5380` | `r29-tnpsc.yaml` (`r29-tn-common-pre-aptitude.visual-reasoning`) |
| 78 | Part B Aptitude and Mental Ability · Unit II Reasoning | Alpha numeric reasoning (p. 2) | Alpha-numeric Reasoning | `43e55aa6-7bd3-7c2c-8efb-f29c5f7cb7ef` | `r29-tnpsc.yaml` (`r29-tn-common-pre-aptitude.alpha-numeric-reasoning`) |
| 79 | Part B Aptitude and Mental Ability · Unit II Reasoning | Number Series (p. 2) | Number Series | `ba36c42f-d621-771f-8eb7-242b830eb3c5` | `r29-tnpsc.yaml` (`r29-tn-common-pre-aptitude.number-series`) |
| 80 | Part C Tamil Eligibility-cum-Scoring Test | Unit I · Grammar (25 questions) (p. 2-3) | Unit I · Grammar (25 questions) | `240d78ad-c459-72ae-8333-698f3309dcca` | `r29-tnpsc.yaml` (`r29-tn-g4-tamil.u01-grammar`) |
| 81 | Part C Tamil Eligibility-cum-Scoring Test | Unit II · Vocabulary (15 questions) (p. 2-3) | Unit II · Vocabulary (15 questions) | `9c78c780-66d9-75c1-858c-377994800c95` | `r29-tnpsc.yaml` (`r29-tn-g4-tamil.u02-vocabulary`) |
| 82 | Part C Tamil Eligibility-cum-Scoring Test | Unit III · Writing Skills (15 questions) (p. 2-3) | Unit III · Writing Skills (15 questions) | `b03ed0ae-734a-745a-89b8-19d742852ada` | `r29-tnpsc.yaml` (`r29-tn-g4-tamil.u03-writing-skills`) |
| 83 | Part C Tamil Eligibility-cum-Scoring Test | Unit IV · Technical and Arts Terms (10 questions) (p. 2-3) | Unit IV · Technical and Arts Terms (10 questions) | `8eef898a-9bf7-7935-85fd-e27695fa5c52` | `r29-tnpsc.yaml` (`r29-tn-g4-tamil.u04-technical-and-arts-terms`) |
| 84 | Part C Tamil Eligibility-cum-Scoring Test | Unit V · Reading Comprehension (15 questions) (p. 2-3) | Unit V · Reading Comprehension (15 questions) | `10b51c1c-721a-70ec-819c-eca56e00a87b` | `r29-tnpsc.yaml` (`r29-tn-g4-tamil.u05-reading-comprehension`) |
| 85 | Part C Tamil Eligibility-cum-Scoring Test | Unit VI · Simple Translation (5 questions) (p. 2-3) | Unit VI · Simple Translation (5 questions) | `3bc877d0-1fa2-7bf6-8cdf-a2bcc2859554` | `r29-tnpsc.yaml` (`r29-tn-g4-tamil.u06-simple-translation`) |
| 86 | Part C Tamil Eligibility-cum-Scoring Test | Unit VII · Literature, Tamil Scholars and Service to Tamil (including Thirukkural) (15 questions) (p. 2-3) | Unit VII · Literature, Tamil Scholars and Service to Tamil (including Thirukkural) (15 questions) | `7a81ab96-894b-7f15-8ad5-a6da2e2905b7` | `r29-tnpsc.yaml` (`r29-tn-g4-tamil.u07-literature-tamil-scholars-and-service-to-tamil-inclu`) |
| 87 | Part C General English | Unit I Grammar: Parts of speech, Concord (p. 3) | Grammar: parts of speech and concord | `e953ff74-e2a9-754b-8b86-de3d60b3bfd3` | `full-tnpsc-general-english.yaml` (`tnpsc-english.parts-of-speech-and-concord`) |
| 88 | Part C General English | Unit I Grammar: Tense (p. 3) | Grammar: tense | `e5c72008-2968-746f-8cac-0bb858cb4539` | `full-tnpsc-general-english.yaml` (`tnpsc-english.tenses`) |
| 89 | Part C General English | Unit I Grammar: Active voice and passive voice (p. 3) | Grammar: active voice and passive voice | `9aee64e9-9ecf-76ec-8631-543dafbed66b` | `full-tnpsc-general-english.yaml` (`tnpsc-english.active-and-passive-voice`) |
| 90 | Part C General English | Unit I Grammar: Types of sentences (Statement, Interrogative, Imperative, Exclamatory) and their transformations (p. 3) | Grammar: types of sentences and their transformation | `a46373bb-da10-7a40-8431-6a7c9b0db760` | `full-tnpsc-general-english.yaml` (`tnpsc-english.types-of-sentences-and-their-transformation`) |
| 91 | Part C General English | Unit I Grammar: Verbs, Main Verbs and Auxiliary Verbs, Regular and Irregular Verbs, Infinitives, Gerunds, Participles (p. 3) | Grammar: main and auxiliary verbs, regular and irregular verbs, infinitives, gerunds and participles | `0e12206a-45a1-7e86-81be-c1beba75b82e` | `full-tnpsc-general-english.yaml` (`tnpsc-english.main-and-auxiliary-verbs-infinitives-gerunds-and-participles`) |
| 92 | Part C General English | Unit I Grammar: Question tags, Sentence patterns (p. 3) | Grammar: question tags and sentence patterns | `a720c40f-45df-78df-8681-28a54684aaa2` | `full-tnpsc-general-english.yaml` (`tnpsc-english.question-tags-and-sentence-patterns`) |
| 93 | Part C General English | Unit I Grammar: Simple, Compound and Complex sentences, Phrases and clauses (p. 3) | Grammar: simple, compound and complex sentences; phrases and clauses | `6016314e-5a1a-77de-8730-57e407b1ca8e` | `full-tnpsc-general-english.yaml` (`tnpsc-english.simple-compound-and-complex-sentences`) |
| 94 | Part C General English | Unit I Grammar: Degrees of comparison (p. 3) | Grammar: degrees of comparison | `fd9ba0e5-485d-7253-8170-fe26915fa724` | `full-tnpsc-general-english.yaml` (`tnpsc-english.degrees-of-comparison`) |
| 95 | Part C General English | Unit I Grammar: Direct into Indirect and Indirect to Direct (p. 3) | Grammar: direct and indirect speech | `6518e21c-7e4e-755c-8946-4e9f32a7f93f` | `full-tnpsc-general-english.yaml` (`tnpsc-english.direct-and-indirect-speech`) |
| 96 | Part C General English | Unit I Grammar: Synthesis of sentences, Punctuations (p. 3) | Grammar: synthesis of sentences and punctuation | `cf041fea-675f-7b2a-82a2-4fb23a6a7bbe` | `full-tnpsc-general-english.yaml` (`tnpsc-english.synthesis-of-sentences-and-punctuation`) |
| 97 | Part C General English | Unit II Vocabulary: Synonyms, Antonyms, Homonyms, Homophones (p. 3) | Vocabulary: synonyms, antonyms, homonyms and homophones | `1c792152-c313-7a9e-81e2-dc9f9603923a` | `full-tnpsc-general-english.yaml` (`tnpsc-english.synonyms-antonyms-homonyms-and-homophones`) |
| 98 | Part C General English | Unit II Vocabulary: Collocations, Idioms & Phrases, Phrasal verbs (p. 3) | Vocabulary: collocations, idioms and phrases, phrasal verbs | `5aa8f5e4-acdc-7a3b-8ec3-9cedc08f667a` | `full-tnpsc-general-english.yaml` (`tnpsc-english.collocations-idioms-phrases-and-phrasal-verbs`) |
| 99 | Part C General English | Unit II Vocabulary: Spelling of words, Correct usage of words, One word substitution, Word creation (p. 3) | Vocabulary: spelling, correct usage, one-word substitution and word creation | `bcf73698-81dc-79b4-8fb5-4682315ce726` | `full-tnpsc-general-english.yaml` (`tnpsc-english.one-word-substitution-and-correct-usage-of-words`) |
| 100 | Part C General English | Unit II Vocabulary: Singular and plural (including Zero plural), Derivatives, Abbreviations, British and American English, Compound words (p. 3-4) | Vocabulary: singular and plural, derivatives, abbreviations, British and American English, compound words | `2f8b053a-09d3-7ecd-8359-1f53bf4fea21` | `full-tnpsc-general-english.yaml` (`tnpsc-english.singular-and-plural-abbreviations-and-compound-words`) |
| 101 | Part C General English | Unit III Writing Skills: Letter writing, Jumbled sentences, Order of sentences, Making queries, Inferences, Blanks, Substitutions (p. 4) | Writing skills: letters, jumbled sentences, sentence order, queries, inferences, blanks and substitutions | `4b2b8f17-f995-7ffa-835b-74d1706742ac` | `full-tnpsc-general-english.yaml` (`tnpsc-english.letter-writing-and-jumbled-sentences`) |
| 102 | Part C General English | Unit IV Technical Terms: Administrative Terms, Department related, General and Official terms, Official Correspondence (only basics) (p. 4) | Technical terms: administrative, departmental, general and official terms, official correspondence | `707481c0-a38b-7a5a-8abf-debc50736b56` | `full-tnpsc-general-english.yaml` (`tnpsc-english.administrative-and-official-technical-terms`) |
| 103 | Part C General English | Unit V Reading Comprehension: Unseen passages (News Paper, Headlines, Editorials, Government related News) and question types (p. 4) | Reading comprehension: unseen passages from newspapers, headlines, editorials and government news | `f09b0412-1cb5-764c-8d6d-da58b8c2feed` | `full-tnpsc-general-english.yaml` (`tnpsc-english.reading-comprehension-news-headlines-and-editorials`) |
| 104 | Part C General English | Unit VI Translation: Word Translation, Sentence Translation, Tense / Voice related tasks (p. 4) | Translation: words, sentences, tense and voice | `96347979-7377-7649-8ba0-9e5bc9f84c68` | `full-tnpsc-general-english.yaml` (`tnpsc-english.translation-words-sentences-tense-and-voice`) |
| 105 | Part C General English | Unit II Vocabulary: Figures of speech; Unit VII Literary Works: Figures of Speech (p. 3-4) | Figures of speech | `9fa88157-80cf-73ad-8917-44dd0919ca49` | `full-tnpsc-general-english.yaml` (`tnpsc-english.figures-of-speech`) |
| 106 | Part C General English | Unit VII Literary Works: Appreciation and Analysis of Poetry; Lines of Significance; Poems (30 SSLC textbook poems listed) (p. 4) | Literary works: appreciation and analysis of the SSLC textbook poems | `cad56252-2fdb-799a-87ba-1967c2a76824` | `full-tnpsc-general-english.yaml` (`tnpsc-english.poetry-appreciation-sslc-textbook-poems`) |
| 107 | Part C General English | Unit VII Literary Works: Prose (31 SSLC textbook prose and drama lessons listed) (p. 4) | Literary works: SSLC textbook prose and drama | `3324ac00-0198-7e5d-8afd-13c12c18ca83` | `full-tnpsc-general-english.yaml` (`tnpsc-english.prose-and-drama-sslc-textbook-lessons`) |


## (c) Retire candidates: Group 4-tagged topics the official map does not use

184 topics in other files carry the `tnpsc-group-4` tag (through `exam.code`, the subject `exam` or `shared_with`).
The map uses 101 of them. The **83** below are candidates for a later Desk step: 50 duplicates and 33 that are not in
the Group 4 syllabus. **Retiring here means removing the Group 4 tag only.** Many of these topics are shared with
Group 2/2A, SSC, banking and other exams, and must stay for those exams. Move any questions and lessons to the target
id before untagging. Nothing was deleted or edited.

"Questions in content/" counts the questions in `content/questions/*.yaml` that point at the id. It does not include
the seed questions that `tools/gen-content-sql.mjs` remaps.

| # | File | Topic code (id) | Name | Questions in content/ | Verdict |
| --- | --- | --- | --- | --- | --- |
| 1 | `full-tamil-language.yaml` | `tamil-language.tamil-letters-and-words` (`6572cc14-a9dd-72f0-8e16-be3aca5ba5d8`) | Tamil letters and words | 3 | duplicate of `240d78ad-c459-72ae-8333-698f3309dcca`. Letters and words are taught under Tamil Grammar |
| 2 | `full-tamil-language.yaml` | `tamil-language.tamil-grammar` (`28e0c334-24a0-740d-8e6d-e46b05e60b59`) | Tamil grammar | 3 | duplicate of `240d78ad-c459-72ae-8333-698f3309dcca` |
| 3 | `full-tamil-language.yaml` | `tamil-language.tamil-literature` (`c7b4725b-56fc-7b97-8323-4ec5e95e8615`) | Tamil literature | 3 | duplicate of `7a81ab96-894b-7f15-8ad5-a6da2e2905b7` |
| 4 | `full-tamil-language.yaml` | `tamil-language.tamil-scholars-and-their-works` (`4653d907-5c4b-789a-880b-4cdfdcab4c39`) | Tamil scholars and their works | 3 | duplicate of `7a81ab96-894b-7f15-8ad5-a6da2e2905b7` |
| 5 | `full-tamil-language.yaml` | `tamil-language.tamil-paper-practice` (`2e2085a1-ec05-760c-893d-cd7067c14d53`) | Tamil paper practice | 3 | not in the official syllabus. Practice container, not a syllabus line |
| 6 | `full-tamil-nadu.yaml` | `tamil-nadu.tamil-nadu-at-a-glance` (`a8f88476-8857-7570-823c-9c0b7f749277`) | Tamil Nadu at a glance | 6 | not in the official syllabus. No such line; Tamil Nadu geography is 93fc2214 |
| 7 | `full-tamil-nadu.yaml` | `tamil-nadu.history-culture-and-heritage-of-tamil-nadu` (`3e01540b-c809-7673-8526-d360df67d26d`) | History, culture and heritage of Tamil Nadu | 6 | duplicate of `9549dc40-48b6-7626-863f-10029fb9c465`. Broad umbrella over the Unit VI topics |
| 8 | `full-tamil-nadu.yaml` | `tamil-nadu.development-administration-in-tamil-nadu` (`169cb874-5435-7dea-85fc-e2a953a2401f`) | Development administration in Tamil Nadu | 6 | duplicate of the `g4-tn-gs-u5` topics. Unit title used as a topic; covered by the Unit V topics |
| 9 | `full-tamil-nadu.yaml` | `tamil-nadu.justice-party-self-respect-and-dravidian-movements` (`6b239eea-b88b-7add-8658-0cb57606a25b`) | Justice Party, Self-Respect and Dravidian movements | 6 | not in the official syllabus. A Group 2/2A Unit VI line; for Group 4 it falls under 2f6eaa81 (social reform movements) |
| 10 | `full-tamil-nadu.yaml` | `tamil-nadu.contributions-of-thanthai-periyar-and-perarignar-anna` (`874edc1b-8614-79ff-83d7-78c494b8b763`) | Contributions of Thanthai Periyar and Perarignar Anna | 6 | not in the official syllabus. A Group 2/2A Unit VI line; for Group 4 it falls under 2f6eaa81 and the leaders topic |
| 11 | `full-tamil-nadu.yaml` | `tamil-nadu.human-development-indicators-in-tamil-nadu` (`45dff361-b0dc-72cf-8340-aea5e261e51f`) | Human development indicators in Tamil Nadu | 6 | not in the official syllabus. A Group 2/2A Unit V line |
| 12 | `full-tamil-nadu.yaml` | `tamil-nadu.reservation-policy-and-access-to-social-resources` (`c80efcd4-f390-7a61-89dc-fd82661142e9`) | Reservation policy and access to social resources | 6 | not in the official syllabus. A Group 2/2A Unit V line |
| 13 | `full-tamil-nadu.yaml` | `tamil-nadu.e-governance-in-tamil-nadu` (`d2bee243-520e-78e5-8cd3-37d44f7a335a`) | e-Governance in Tamil Nadu | 6 | not in the official syllabus. A Group 2/2A Unit V line |
| 14 | `full-tamil-nadu.yaml` | `tamil-nadu.achievements-of-tamil-nadu-in-various-fields` (`b37006a9-abfb-7142-85bf-f1bb156349a1`) | Achievements of Tamil Nadu in various fields | 6 | not in the official syllabus. A Group 2/2A Unit V line |
| 15 | `full-tamil-nadu.yaml` | `tamil-nadu.tamil-nadu-units-practice` (`20170601-6edb-76ba-86bc-ded8e3cb3b32`) | Tamil Nadu units practice | 6 | not in the official syllabus. Practice container, not a syllabus line |
| 16 | `full-tnpsc-general-english.yaml` | `tnpsc-english.tnpsc-general-english-practice` (`e9a3b261-238e-7a0a-8c62-2fb5bc3f2254`) | TNPSC General English practice | 8 | not in the official syllabus. Practice container, not a syllabus line |
| 17 | `full-tnpsc-gs.yaml` | `tnpsc-gs.scientific-temper-reasoning-and-conceptual-learning` (`06ef06ed-d236-72e1-8758-21737625ac85`) | Scientific temper, reasoning and conceptual learning | 4 | not in the official syllabus. A Group 2/2A Unit I line, not in Group 4 |
| 18 | `full-tnpsc-gs.yaml` | `tnpsc-gs.laser-electronics-and-communications` (`bed0b7bb-977e-7f25-859c-1e0ad6588956`) | Laser, electronics and communications | 4 | not in the official syllabus. Laser, electronics and communications are in Group 2/2A Unit I, not in Group 4 |
| 19 | `full-tnpsc-gs.yaml` | `tnpsc-gs.racial-and-linguistic-groups-and-major-tribes` (`668dc05a-aeb7-759f-80b6-0b668eca3e72`) | Racial and linguistic groups and major tribes | 5 | not in the official syllabus. A Group 2/2A Unit II line |
| 20 | `full-tnpsc-gs.yaml` | `tnpsc-gs.environmental-pollution-climate-change-and-green-energy` (`98772a39-c90c-7adf-8b70-b2b7fe344aa6`) | Environmental pollution, climate change and green energy | 5 | duplicate of `41df019f-7505-71a4-81aa-da0f7434d95a`. Group 4 has environment and climate change in the calamities line; pollution and green energy are Group 2/2A only |
| 21 | `full-tnpsc-gs.yaml` | `tnpsc-gs.age-of-vijayanagara-and-bahmani-kingdoms` (`c3156598-2f8e-7d8c-8b5c-0666b0b0ecc7`) | Age of Vijayanagara and Bahmani kingdoms | 5 | not in the official syllabus. Vijayanagaram and Bahmani kingdoms are named in Group 2/2A, not in Group 4 |
| 22 | `full-tnpsc-gs.yaml` | `tnpsc-gs.growth-of-satyagraha-and-militant-movements` (`df093797-cd38-750b-81b1-e9d213ac1b0b`) | Growth of Satyagraha and militant movements | 5 | duplicate of `a893e028-df78-70de-8482-6da5e1ebd466`. Group 4 names only the modes of agitation |
| 23 | `full-tnpsc-gs.yaml` | `tnpsc-gs.communalism-and-partition` (`219d31f9-c1fc-7bde-818b-a39fdbb3af20`) | Communalism and partition | 4 | not in the official syllabus. A Group 2/2A Unit III line |
| 24 | `full-tnpsc-gs.yaml` | `tnpsc-gs.change-and-continuity-in-the-socio-cultural-history-of-india` (`0e8a08a6-1627-7012-84d5-e1b6f206c03b`) | Change and continuity in the socio-cultural history of India | 5 | not in the official syllabus. A Group 2/2A Unit III line |
| 25 | `full-tnpsc-gs.yaml` | `tnpsc-gs.prominent-personalities-in-arts-science-literature-and-philosophy` (`4a51d76a-2878-7cd1-8554-8f6cdcfb0e6c`) | Prominent personalities in arts, science, literature and philosophy | 5 | not in the official syllabus. A Group 2/2A Unit III line |
| 26 | `full-tnpsc-gs.yaml` | `tnpsc-gs.fiscal-policy-and-monetary-policy` (`493bf821-4312-7f70-842e-446975923011`) | Fiscal policy and monetary policy | 5 | not in the official syllabus. Fiscal and monetary policy are named in Group 2/2A, not in Group 4 |
| 27 | `full-tnpsc-gs.yaml` | `tnpsc-gs.structure-of-the-indian-economy` (`71f26cb2-a637-774e-8d95-e0aa5f2b57d6`) | Structure of the Indian economy | 5 | not in the official syllabus. A Group 2/2A Unit V line (Group 4 has only Nature of Indian economy) |
| 28 | `full-tnpsc-gs.yaml` | `tnpsc-gs.public-delivery-systems-and-general-administration` (`4a3c7584-10ce-7186-8032-a12fc2181e1b`) | Public delivery systems and general administration | 5 | not in the official syllabus. A Group 2/2A Unit V line |
| 29 | `full-tnpsc-gs.yaml` | `tnpsc-gs.tnpsc-general-studies-unit-tests` (`0f988072-6aee-7462-8496-8414b8524c90`) | TNPSC General Studies unit tests | 4 | not in the official syllabus. Practice container, not a syllabus line |
| 30 | `r29-tnpsc.yaml` | `r29-tn-g4-gs.u01-general-science` (`3cf40396-fe82-74e7-85ac-015c6df05db1`) | Unit I · General Science | 2 | duplicate of the `g4-tn-gs-u1` topics. Unit-level umbrella; split into the 12 Unit I topics |
| 31 | `r29-tnpsc.yaml` | `r29-tn-g4-gs.u02-geography` (`df331b54-e37f-74dc-82fd-7b02cade860a`) | Unit II · Geography | 2 | duplicate of the `g4-tn-gs-u2` topics. Unit-level umbrella; split into the 11 Unit II topics |
| 32 | `r29-tnpsc.yaml` | `r29-tn-g4-gs.u03-history-culture-of-india-and-indian-national-movemen` (`56295c3e-be89-738e-8e3e-26583e109159`) | Unit III · History, Culture of India and Indian National Movement | 2 | duplicate of the `g4-tn-gs-u3` topics. Unit-level umbrella; split into the 9 Unit III topics |
| 33 | `r29-tnpsc.yaml` | `r29-tn-g4-gs.u04-indian-polity` (`5e6e1ea3-3bb8-7f63-855a-b7cbcbb1e5e1`) | Unit IV · Indian Polity | 3 | duplicate of the `g4-tn-gs-u4` topics. Unit-level umbrella; split into the 13 Unit IV topics |
| 34 | `r29-tnpsc.yaml` | `r29-tn-g4-gs.u05-indian-economy-and-development-administration-in-tam` (`3b34d26d-e374-7c30-8ede-1d3d792a2c12`) | Unit V · Indian Economy and Development Administration in Tamil Nadu | 3 | duplicate of the `g4-tn-gs-u5` topics. Unit-level umbrella; split into the 13 Unit V topics |
| 35 | `r29-tnpsc.yaml` | `r29-tn-g4-gs.u06-history-culture-heritage-and-socio-political-movemen` (`8caefdb7-5588-7053-85e7-da28ad42f905`) | Unit VI · History, Culture, Heritage and Socio-Political Movements of Tamil Nadu | 3 | duplicate of the `g4-tn-gs-u6` topics. Unit-level umbrella; split into the 6 Unit VI topics |
| 36 | `tnpsc-group-4.yaml` | `polity.preamble` (`0199f5a0-0101-7000-8000-000000000101`) | The Preamble | 22 | duplicate of `de1019f6-8e16-7948-8022-b9c5b12ec9c9`. Seed id; already remapped in tools/gen-content-sql.mjs |
| 37 | `tnpsc-group-4.yaml` | `polity.fundamental-rights` (`0199f5a0-0102-7000-8000-000000000102`) | Fundamental Rights | 23 | duplicate of `7beeb3a9-d3a2-7db8-8cd1-54df7a9c62c4`. Seed id; already remapped |
| 38 | `tnpsc-group-4.yaml` | `polity.directive-principles` (`0199f5a0-0103-7000-8000-000000000103`) | Directive Principles of State Policy | 22 | duplicate of `7beeb3a9-d3a2-7db8-8cd1-54df7a9c62c4`. Seed id; already remapped |
| 39 | `tnpsc-group-4.yaml` | `polity.parliament` (`0199f5a0-0104-7000-8000-000000000104`) | Parliament | 23 | duplicate of `a084ee3d-bd34-71a5-8611-c5de77e9eaeb`. Seed id; already remapped |
| 40 | `tnpsc-group-4.yaml` | `polity.local-government` (`0199f5a0-0105-7000-8000-000000000105`) | Local government (Panchayati Raj) | 23 | duplicate of `60dfc9fd-7f5b-7bcc-8ff5-ccf6a3756872`. Seed id; already remapped |
| 41 | `tnpsc-group-4.yaml` | `history.harappan-civilisation` (`0199f5a0-0201-7000-8000-000000000201`) | Harappan (Indus Valley) Civilisation | 23 | duplicate of `e6a278bb-2536-7ce7-84a8-78aab9ff7c92`. Seed id; already remapped |
| 42 | `tnpsc-group-4.yaml` | `history.mauryan-empire` (`0199f5a0-0202-7000-8000-000000000202`) | The Mauryan Empire | 23 | not in the official syllabus. The Mauryas are not named in the Group 4 syllabus; seed id remapped to 51e2e79e (v2-general-studies) |
| 43 | `tnpsc-group-4.yaml` | `history.delhi-sultanate` (`0199f5a0-0203-7000-8000-000000000203`) | The Delhi Sultanate | 23 | duplicate of `2751e944-8f8d-76f8-8728-d964bad20851`. Seed id; already remapped |
| 44 | `tnpsc-group-4.yaml` | `history.national-movement` (`0199f5a0-0204-7000-8000-000000000204`) | Indian National Movement (1885-1947) | 25 | duplicate of `417bea63-9f9a-705f-8d43-4b33356b47dc`. Seed id; already remapped |
| 45 | `tnpsc-group-4.yaml` | `geography.physical-features` (`0199f5a0-0301-7000-8000-000000000301`) | Physical features of India | 22 | duplicate of `b67158d0-d3b3-7b61-811a-1e8813de3597`. Seed id; already remapped |
| 46 | `tnpsc-group-4.yaml` | `geography.rivers` (`0199f5a0-0302-7000-8000-000000000302`) | Rivers of India | 23 | duplicate of `483fc958-f23d-7ff4-8a06-aec07cb68462`. Seed id; already remapped |
| 47 | `tnpsc-group-4.yaml` | `geography.climate-monsoon` (`0199f5a0-0303-7000-8000-000000000303`) | Climate and the monsoon | 22 | duplicate of `4ac3765f-88fc-7313-816c-4118f9caea73`. Seed id; already remapped |
| 48 | `tnpsc-group-4.yaml` | `geography.tamil-nadu` (`0199f5a0-0304-7000-8000-000000000304`) | Geography of Tamil Nadu | 24 | duplicate of `93fc2214-7ac6-726f-8f5f-925a11d895a5`. Seed id; already remapped |
| 49 | `tnpsc-group-4.yaml` | `economy.planning` (`0199f5a0-0401-7000-8000-000000000401`) | Five-Year Plans and NITI Aayog | 22 | duplicate of `1412a1a2-a07f-7245-8e71-6ae3e42197d4`. Seed id; already remapped |
| 50 | `tnpsc-group-4.yaml` | `economy.national-income` (`0199f5a0-0402-7000-8000-000000000402`) | National income | 23 | not in the official syllabus. National income is not named in the Group 4 syllabus; seed id remapped to 71f26cb2 |
| 51 | `tnpsc-group-4.yaml` | `economy.gst` (`0199f5a0-0403-7000-8000-000000000403`) | Goods and Services Tax (GST) | 23 | duplicate of `1df37c49-40a8-7a49-896a-6d47618fb85e`. Seed id; already remapped |
| 52 | `tnpsc-group-4.yaml` | `science.human-body` (`0199f5a0-0501-7000-8000-000000000501`) | Human body systems | 18 | duplicate of `2b8318d0-e90d-738e-830b-bd9764a508f9`. Seed id; already remapped |
| 53 | `tnpsc-group-4.yaml` | `science.light` (`0199f5a0-0502-7000-8000-000000000502`) | Light | 22 | duplicate of `34db051a-0569-739a-8bf3-d11d894ee4d1`. Seed id; already remapped |
| 54 | `tnpsc-group-4.yaml` | `science.electricity` (`0199f5a0-0503-7000-8000-000000000503`) | Electricity | 23 | duplicate of `34db051a-0569-739a-8bf3-d11d894ee4d1`. Seed id; already remapped |
| 55 | `tnpsc-group-4.yaml` | `science.nutrition-health` (`0199f5a0-0504-7000-8000-000000000504`) | Nutrition and health | 20 | duplicate of `8bda9636-f938-7196-8803-ccb6f50b1c86`. Seed id; already remapped |
| 56 | `tnpsc-group-4.yaml` | `aptitude.percentage` (`0199f5a0-0601-7000-8000-000000000601`) | Percentage | 17 | duplicate of `9b707e95-3152-7621-8d52-ce93048751b2`. Seed id; remapped to v2-quant 0613ed56 today, which is itself a duplicate |
| 57 | `tnpsc-group-4.yaml` | `aptitude.ratio-proportion` (`0199f5a0-0602-7000-8000-000000000602`) | Ratio and proportion | 17 | duplicate of `287d2142-a7b9-7703-87cd-c757810aa45f`. Seed id; remapped to v2-quant 3408fe2b today |
| 58 | `tnpsc-group-4.yaml` | `aptitude.interest` (`0199f5a0-0603-7000-8000-000000000603`) | Simple and compound interest | 18 | duplicate of `a7f21a9c-b310-743a-830c-7b1b68632e5b` and `74c77852-9aec-7fa9-8750-809178e2be06`. Seed id; remapped to v2-quant 4a525576 today |
| 59 | `tnpsc-group-4.yaml` | `aptitude.number-series` (`0199f5a0-0604-7000-8000-000000000604`) | Number series | 17 | duplicate of `ba36c42f-d621-771f-8eb7-242b830eb3c5`. Seed id; remapped to v2-reasoning a6eac529 today |
| 60 | `tnpsc-group-4.yaml` | `aptitude.time-work` (`0199f5a0-0605-7000-8000-000000000605`) | Time and work | 17 | duplicate of `53ebb4c2-0a60-7e7c-8fe0-25e4c6cf47b7`. Seed id; remapped to v2-quant 72d981e9 today |
| 61 | `v2-current-affairs.yaml` | `current-affairs.important-days` (`25824ab3-a5aa-71e9-878b-91796230c103`) | Important days | 3 | not in the official syllabus. Not a separate line; current affairs are tested inside Units I, II, IV and V |
| 62 | `v2-current-affairs.yaml` | `current-affairs.books-and-authors` (`40089de6-fee1-74f7-84e5-e39631c64344`) | Books and authors | 3 | not in the official syllabus. Not a separate line in Group 4 |
| 63 | `v2-current-affairs.yaml` | `current-affairs.awards-and-honours` (`5983cc02-81ea-7e17-8518-80920d4a4f41`) | Awards and honours | 3 | not in the official syllabus. Not a separate line in Group 4 |
| 64 | `v2-current-affairs.yaml` | `current-affairs.sports` (`57531b00-8629-7609-85cc-0a12072d6ba5`) | Sports | 3 | not in the official syllabus. Not a separate line in Group 4 |
| 65 | `v2-current-affairs.yaml` | `current-affairs.national-events` (`163c6d64-aa90-7744-8740-e35d4c167a54`) | National events | 3 | not in the official syllabus. Not a separate line; see the four per-unit current affairs topics |
| 66 | `v2-current-affairs.yaml` | `current-affairs.international-events` (`b6712ed2-5606-745d-8bb1-de7bccf6b027`) | International events | 3 | not in the official syllabus. Not a separate line in Group 4 |
| 67 | `v2-current-affairs.yaml` | `current-affairs.government-schemes` (`2176e004-21f6-7cc0-87ba-2596a8dfcf22`) | Government schemes | 3 | duplicate of `47871eff-0e8a-7be0-81af-bd391ff6f06e`. Unit V: Welfare schemes of Government |
| 68 | `v2-current-affairs.yaml` | `current-affairs.appointments` (`40bf75d7-f4df-73ac-8711-c822ef5fae01`) | Appointments | 3 | not in the official syllabus. Not a separate line in Group 4 |
| 69 | `v2-current-affairs.yaml` | `current-affairs.monthly-current-affairs-review` (`78bfa76e-ea02-78c6-8da0-5060abcc09e1`) | Monthly current affairs review | 2 | not in the official syllabus. Practice container, not a syllabus line |
| 70 | `v2-quant.yaml` | `quant.simplification-and-approximation` (`f6d91b35-e833-751a-88af-ca2f11fcf825`) | Simplification and approximation | 13 | duplicate of `1f0649f5-7838-70f4-8a69-785bfa491def` |
| 71 | `v2-quant.yaml` | `quant.hcf-and-lcm` (`7218455b-f237-7ee2-8300-57246a98e8ea`) | HCF and LCM | 12 | duplicate of `81a9cd9a-138d-7a38-8aef-0a88597de8ec` |
| 72 | `v2-quant.yaml` | `quant.percentage` (`0613ed56-0be2-75ee-8a2d-b79e7c3f68a2`) | Percentage | 13 | duplicate of `9b707e95-3152-7621-8d52-ce93048751b2` |
| 73 | `v2-quant.yaml` | `quant.ratio-and-proportion` (`3408fe2b-caa9-7037-89e1-72fbca40096a`) | Ratio and proportion | 13 | duplicate of `287d2142-a7b9-7703-87cd-c757810aa45f` |
| 74 | `v2-quant.yaml` | `quant.simple-and-compound-interest` (`4a525576-e13f-75e8-8b68-3a922f24de9d`) | Simple and compound interest | 12 | duplicate of `a7f21a9c-b310-743a-830c-7b1b68632e5b` and `74c77852-9aec-7fa9-8750-809178e2be06` |
| 75 | `v2-quant.yaml` | `quant.time-and-work` (`72d981e9-65c3-7009-83de-12dd50fbfcc5`) | Time and work | 13 | duplicate of `53ebb4c2-0a60-7e7c-8fe0-25e4c6cf47b7` |
| 76 | `v2-quant.yaml` | `quant.mensuration` (`ae0782ce-1071-7f91-8531-932fb436ac4a`) | Mensuration | 13 | duplicate of `d82ed3f0-a49d-7ac2-8c44-4fef44a21a6c` and `535b727d-c344-739c-8ca9-bc8085677230`. Area and Volume |
| 77 | `v2-reasoning.yaml` | `reasoning.number-and-letter-series` (`a6eac529-7aec-7a2c-881c-9278b76c9c6d`) | Number and letter series | 8 | duplicate of `ba36c42f-d621-771f-8eb7-242b830eb3c5`. Letter series sits under alpha-numeric reasoning |
| 78 | `v2-reasoning.yaml` | `reasoning.coding-and-decoding` (`6d36e52f-a002-7353-8e75-38a529cbb317`) | Coding and decoding | 14 | not in the official syllabus. Coding and decoding is not named in Group 4 Part B |
| 79 | `v2-reasoning.yaml` | `reasoning.statements-and-conclusions` (`9fbfdda3-c16c-713b-8e61-996366a821d7`) | Statements and conclusions | 14 | not in the official syllabus. Statements and conclusions is not named in Group 4 Part B |
| 80 | `v2-reasoning.yaml` | `reasoning.dice` (`64814f32-6517-7923-8382-d4d547330046`) | Dice | 14 | duplicate of `5e6887cd-652a-7ac1-8099-db3b49eb597e` |
| 81 | `v2-reasoning.yaml` | `reasoning.visual-reasoning` (`010b2ffd-ca5a-7330-8467-83c37c550f80`) | Visual reasoning | 14 | duplicate of `1c01533b-a56b-72be-8b5b-f3929f8c5380` |
| 82 | `v2-reasoning.yaml` | `reasoning.alpha-numeric-reasoning` (`0006d7c5-ec89-79f2-8d45-f8756abdcaad`) | Alpha-numeric reasoning | 14 | duplicate of `43e55aa6-7bd3-7c2c-8efb-f29c5f7cb7ef` |
| 83 | `v2-reasoning.yaml` | `reasoning.puzzles` (`49d60712-16b1-7a2c-815f-13b082b9da73`) | Puzzles | 14 | duplicate of `4c01650e-fc36-7e87-8e52-51c7d40c16ed` |

## (d) Official Group 4 and VAO papers and answer keys on tnpsc.gov.in

These are listed for cross-checking `services/papers/sources.yaml` (`tnpsc-previous-questions`, `tnpsc-answer-keys`)
and `infra/supabase/sql/020_seed_paper_sources.sql`. They were not downloaded. Each URL marked "ok" answered a 1 KB
range GET with HTTP 206 and `application/pdf` on 2026-12-14. Base: `https://www.tnpsc.gov.in/`.

Findings for the papers service:
- **HEAD requests return 404 on these PDFs, but GET works.** A link checker that uses HEAD will wrongly report them as
  missing.
- `English/previous-questions.html` lists only the 2011 Group IV and VAO papers. Everything since 2012 is reached
  through `english/answerkeys.aspx`, then one level down on `english/Tentativesubjects.aspx?key=<guid>` (one page per
  exam). Relative links resolve from `/english/`, so `../Tentative/Document/x.pdf` becomes `/Tentative/Document/x.pdf`.
- For four exams (2012 VAO, 2013 Group IV, 2014 VAO, 2014 Group IV) the tentative-key page links an unrelated file,
  `Tentative/Document/EO_Grade III_2014-2017_Memo_OT_Dated_18.12.2018.pdf`. Only the final keys are usable for those.

Answer-key table columns on `answerkeys.aspx`: notification date, post, exam date, tentative key date, final key date.

| Exam (exam date) | Tentative answer keys (subject) | Final answer key | Checked |
| --- | --- | --- | --- |
| CCSE IV, Group IV, notified 25/04/2025 (12/07/2025) | `Tentative/Document/07_2025_GENEARAL_ENGLISH_GS.pdf` (General English with GS, subject code 004); `Tentative/Document/07_2025_GENEAL_TAMIL_GS.pdf` (Tamil Eligibility-cum-Scoring Test with GS, code 496) | `Document/Answerkeyfinalresult/07_2025_CCSE_IV_FINAL_ANSWER_KEY.pdf` | ok, all 3 |
| CCSE IV, Group IV, notified 30/01/2024 (09/06/2024) | `Tentative/Document/01_2024_GR_IV_GENERAL_ENGLISH.pdf` (code 004); `Tentative/Document/01_2024_GR_IV_GENERAL_TAMIL.pdf` (Tamil Eligibility Test with GS, code 003) | `Document/Answerkeyfinalresult/01_2024_Final%20_Answer_Key_GT_GE.pdf` | ok, all 3 |
| CCSE IV, Group IV, notified 30/03/2022 (24/07/2022) | `Tentative/Document/CCS4T_2022_OPT.pdf` (General Tamil with GS, code 003) | `Document/Answerkeyfinalresult/07_22_GR_IV_FINAL_KEY.pdf` | ok, both |
| Group IV 2018-2020, notified 14/06/2019 (01/09/2019) | `Tentative/Document/10_09_2019_GS.pdf`, `10_09_2019_GE.pdf`, `10_09_2019_GT.pdf` | `Document/Answerkeyfinalresult/2019_19_GR_IV_FINANS_KEY.pdf` | ok, all 4 |
| Group IV 2015-2018, notified 14/11/2017 (11/02/2018) | `Tentative/Document/14_02_2018_CCSE_IV_GS.pdf`, `14_02_2018_CCSE_IV_GE.pdf`, `23_2017_GR_IV_SERVICES_GT.pdf` | `Document/Answerkeyfinalresult/GROUP_IV_FIN_ANS_KEY_23_2017.pdf` | ok, all 4 |
| Group IV 2015-16, notified 09/08/2016 (06/11/2016) | `Tentative/Document/06_11_2016_g4_gs.pdf`, `06_11_2016_g4_ge.pdf`, `06_11_2016_g4_gt.pdf` | `Document/Answerkeyfinalresult/06_11_2016_GROUP_IV_FIN_ANS_KEYS.pdf` | ok, all 4 |
| VAO 2014-2015, notified 12/11/2015 (28/02/2016) | `Tentative/Document/28_02_2016_vao2k14_gs.pdf` (GS and Basics of Village Administration), `28_02_2016_vao2k14_ge.pdf`, `28_02_2016_vao2k14_gt.pdf` | `Document/Answerkeyfinalresult/vao_fin_anskeys_2k16.pdf` | ok: gs and final; ge and gt listed, not checked |
| Group IV 2013-14 and 2014-15, notified 14/10/2014 (21/12/2014) | the page links the unrelated EO Grade III memo | `Document/Answerkeyfinalresult/21_12_2014_g4_2015_fin_anskeys.pdf` | ok |
| VAO 2013-2014, notified 17/03/2014 (14/06/2014) | the page links the unrelated EO Grade III memo | `Document/Answerkeyfinalresult/14_06_2014_vao_fin_anskeys.pdf` | ok |
| Group IV 2013-2014, notified 14/06/2013 (25/08/2013) | the page links the unrelated EO Grade III memo | `Document/Answerkeyfinalresult/FINanskeys_25_08_2013_new.pdf` | ok |
| VAO, notified 09/07/2012 (30/09/2012) | the page links the unrelated EO Grade III memo | `Document/Answerkeyfinalresult/30_09_2012_VAO_final_answerkeys.pdf` | ok |
| Group IV, notified 27/04/2012 (07/07/2012) | `Tentative/Document/GK_07_07_2012_NEW.pdf` (General Knowledge, updated), `GE_07_07_2012.pdf`, `GT_07_07_2012_NEW.pdf`, `HR_07_07_2012.pdf` (Hindu Religious, Saivam and Vainavam) | none listed | ok: GK; others listed, not checked |

Previous question papers (`English/previous-questions.html`), all 2011:

| Paper | URL | Checked |
| --- | --- | --- |
| Group IV, differently abled persons, General Knowledge with General English | `static_pdf/dptpreviousyearquestion/DICT.pdf` | ok |
| Group IV, differently abled persons, General Knowledge with General Tamil | `static_pdf/dptpreviousyearquestion/SAMU.pdf` | ok |
| VAO, General Knowledge with General English | `static_pdf/dptpreviousyearquestion/HANU.pdf` | ok |
| VAO, General Knowledge with General Tamil | `static_pdf/dptpreviousyearquestion/KALI.pdf` | ok |

The current syllabus is dated 12.12.2024, and older papers follow earlier patterns and subject splits (for example the
2012 General Knowledge paper and the 2016 VAO paper with Basics of Village Administration). Record each paper's
pattern from its own notification before using it in mocks that follow the current pattern.
