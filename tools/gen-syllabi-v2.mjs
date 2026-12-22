// Syllabus outlines for every track in the catalogue, written ONCE here and shared across exams (plan v2 Phase 3,
// r21 bolt B). Each subject is laid out from first steps to exam practice in four levels: basics, core, advanced and
// practice. Outlines follow the subject areas in each body's official scheme of examination (source links in the
// YAML). They are topic NAMES only (no questions, no copied text). review_status stays "draft" until the content team
// checks them against the current notification. Topic ids are stable (derived from the topic code), UUIDv7-shaped,
// so renaming a topic here never moves a learner's lamps; never change a topic's code.
//
// Writes content/syllabus/v2-*.yaml and full-*.yaml (local/staging seeding) and
// infra/supabase/sql/016_seed_syllabus.sql (staging and production, run in the Supabase SQL editor).
// Run: node tools/gen-syllabi-v2.mjs
import { createHash } from "node:crypto";
import { readFileSync, readdirSync, writeFileSync } from "node:fs";

export const LEVELS = ["basics", "core", "advanced", "practice"];

const SSC = ["ssc-cgl", "ssc-chsl", "ssc-mts", "ssc-gd"];
const BANK = ["ibps-po", "ibps-clerk", "sbi-po", "sbi-clerk", "rbi-grade-b", "rbi-assistant"];
const RAIL = ["rrb-ntpc", "rrb-group-d", "rrb-alp"];
// State PSC civil services other than TNPSC (founder catalogue 2026-12-02).
const STATE_PSC = ["kpsc-kas", "kerala-psc-kas", "appsc-group-1", "tgpsc-group-1", "mpsc-rajyaseva", "uppsc-pcs", "bpsc-cce",
  "rpsc-ras", "wbpsc-wbcs", "mppsc-sse"];
const DEFENCE = ["cds", "afcat", "nda"];
const ALL_GOVT = [...SSC, ...BANK, ...RAIL, "upsc-cse", "cds", "afcat", ...STATE_PSC];
// TNPSC Group 4, 2, 2A and 1 share the "Aptitude and Mental Ability" unit (tnpsc.gov.in scheme of examination).
const TNPSC = ["tnpsc-group-4", "tnpsc-group-2", "tnpsc-group-2a", "tnpsc-group-1"];
// Every TNPSC exam that sets the General Studies units (syllabus codes 495, 496 and 497, dated 12.12.2024).
const TNPSC_GS = [...TNPSC, "tnpsc-group-3", "tnpsc-group-7", "tnpsc-group-8", "tnpsc-ctse"];
const TNPSC_ALL = [...TNPSC_GS, "tnpsc-group-5a"];
const TET = ["ctet", "tn-tet"];
const TRB = ["tn-trb-pg", "tn-trb-bt", "tn-trb-poly"];
const TNPSC_SRC = "https://tnpsc.gov.in/english/syllabus.html";
const JEE = ["jee", "jee-repeater"];
const NEET = ["neet-ug", "neet-repeater"];
const S12 = "school-12-science";

/** Topic names per level. */
const L = (basics, core, advanced, practice) => ({ basics, core, advanced, practice });

/** Subject areas. `exams` = every exam whose official syllabus lists the area. `extra` adds exams to single topics. */
const AREAS = [
  // ------------------------------------------------------------------ shared aptitude, language and GS
  {
    file: "v2-reasoning", owner: "ssc-cgl", source: "https://ssc.gov.in/",
    subject: { code: "reasoning", name: "Reasoning" },
    exams: [...SSC, ...BANK, ...RAIL, "afcat", "placements", "cat", "cds", "clat", "cuet-ug", "gate"],
    topics: L(
      ["Analogies", "Classification (odd one out)", "Number and letter series", "Coding and decoding", "Direction sense"],
      ["Blood relations", "Order and ranking", "Syllogism", "Venn diagrams", "Statements and conclusions", "Calendar and clock",
        "Mirror and water images", "Paper folding and cutting", "Embedded figures", "Dice", "Visual reasoning",
        "Alpha-numeric reasoning"],
      ["Seating arrangement", "Puzzles", "Inequalities", "Input and output"],
      ["Mixed reasoning sets"],
    ),
    // TNPSC Part B, Unit II Reasoning: logical reasoning, puzzles, dice, visual reasoning, alpha-numeric reasoning, number series.
    extra: { "Coding and decoding": TNPSC, Puzzles: TNPSC_GS, Dice: TNPSC_GS, "Visual reasoning": TNPSC_GS, "Alpha-numeric reasoning": TNPSC_GS,
      "Number and letter series": TNPSC_GS, "Statements and conclusions": TNPSC_GS, Syllogism: ["csir-net"] },
  },
  {
    file: "v2-quant", owner: "ssc-cgl", source: "https://ssc.gov.in/",
    subject: { code: "quant", name: "Quantitative Aptitude" },
    exams: [...SSC, ...BANK, ...RAIL, "afcat", "placements", "cat", "cds", "clat", "cuet-ug", "gate"],
    topics: L(
      ["Number system", "Simplification and approximation", "HCF and LCM", "Percentage", "Ratio and proportion", "Average"],
      ["Profit, loss and discount", "Simple and compound interest", "Time and work", "Pipes and cisterns",
        "Time, speed and distance", "Boats and streams", "Mixtures and alligation", "Algebra", "Mensuration"],
      ["Quadratic equations", "Geometry", "Trigonometry", "Heights and distances", "Statistics", "Probability",
        "Permutations and combinations", "Data interpretation"],
      ["Mixed quantitative practice"],
    ),
    // TNPSC Part B, Unit I Aptitude: simplification, percentage, HCF, LCM, ratio and proportion, simple and compound
    // interest, area, volume, time and work.
    extra: { "Simplification and approximation": TNPSC_GS, "HCF and LCM": TNPSC_GS, Mensuration: TNPSC_GS, Percentage: TNPSC_GS,
      "Ratio and proportion": TNPSC_GS, "Simple and compound interest": TNPSC_GS, "Time and work": TNPSC_GS,
      "Data interpretation": ["csir-net"] },
  },
  {
    file: "v2-english", owner: "ssc-cgl", source: "https://ssc.gov.in/",
    subject: { code: "english", name: "English Language" },
    exams: [...SSC, ...BANK, ...RAIL, "cds", "afcat", "nda", "clat", "cat", "cuet-ug", "gate", "ielts", "language-learning", "ug-college"],
    topics: L(
      ["Spelling", "Vocabulary: synonyms and antonyms", "Fill in the blanks"],
      ["One-word substitution", "Idioms and phrases", "Error spotting", "Sentence improvement", "Active and passive voice",
        "Direct and indirect speech", "Reading comprehension"],
      ["Cloze test", "Para jumbles"],
      ["Mixed English practice"],
    ),
  },
  {
    file: "v2-general-studies", owner: "upsc-cse", source: "https://upsc.gov.in/",
    subject: { code: "general-studies", name: "General Studies" },
    exams: [...ALL_GOVT, "nda", "ctet", "judicial-services", "tnpsc-group-1", ...TRB],
    topics: L(
      ["Ancient India", "Physical geography", "Indian economy basics", "Physics in daily life", "Chemistry in daily life", "Biology and health"],
      ["Medieval India", "Modern India", "Indian national movement", "Art and culture", "Indian geography", "World geography",
        "Indian Constitution", "Union and state government", "Panchayati Raj and local bodies", "Budget, taxes and banking",
        "Planning and growth"],
      ["World history", "Rights issues and public policy", "Science and technology developments",
        // UPSC Prelims GS Paper I: "Economic and Social Development - Sustainable Development, Poverty, Inclusion,
        // Demographics, Social Sector initiatives".
        "Sustainable development, poverty and inclusion", "Demographics and social sector initiatives"],
      ["General studies previous-pattern practice"],
    ),
  },
  {
    file: "v2-environment", owner: "upsc-cse", source: "https://upsc.gov.in/",
    subject: { code: "environment", name: "Environment and Ecology" },
    exams: ["upsc-cse", "rbi-grade-b", "cds", "ctet", "tnpsc-group-1", ...STATE_PSC],
    topics: L(["Ecology and ecosystems"], ["Biodiversity and conservation", "Pollution", "Climate change"], ["Environmental laws and bodies"], []),
  },
  {
    file: "v2-current-affairs", owner: "upsc-cse", source: "https://pib.gov.in/",
    subject: { code: "current-affairs", name: "Current Affairs" },
    exams: [...ALL_GOVT, "clat", "nda", "cuet-ug", ...TNPSC_ALL, "cs-foundation"],
    topics: L(
      ["Important days", "Books and authors", "Awards and honours", "Sports"],
      ["National events", "International events", "Government schemes", "Appointments"],
      [],
      ["Monthly current affairs review"],
    ),
  },
  {
    file: "v2-csat", owner: "upsc-cse", source: "https://upsc.gov.in/",
    subject: { code: "csat", name: "CSAT (Civil Services Aptitude)" },
    // State prelims with a CSAT-style aptitude paper: UPPSC GS II, MPSC Paper II, MPPSC General Aptitude Test, APPSC Paper II.
    exams: ["upsc-cse", "uppsc-pcs", "mpsc-rajyaseva", "mppsc-sse", "appsc-group-1"],
    topics: L(
      ["Basic numeracy", "Comprehension"],
      ["Logical reasoning and analytical ability", "General mental ability", "Data interpretation (Class X level)"],
      ["Interpersonal and communication skills", "Decision making and problem solving"],
      ["CSAT paper practice"],
    ),
  },
  {
    file: "v2-banking", owner: "ibps-po", source: "https://www.ibps.in/",
    subject: { code: "banking-awareness", name: "Banking and Financial Awareness" },
    exams: BANK,
    topics: L(
      ["History and structure of Indian banking", "Banking terms and abbreviations"],
      ["RBI and monetary policy", "Types of accounts and loans", "Digital payments", "Financial inclusion schemes"],
      ["Insurance and capital markets"],
      [],
    ),
  },
  {
    file: "v2-computer", owner: "ibps-po", source: "https://www.ibps.in/",
    subject: { code: "computer-awareness", name: "Computer Awareness" },
    exams: ["ibps-clerk", "sbi-po", "rrb-ntpc", "placements", "self-study"],
    topics: L(["Computer basics and hardware"], ["Operating systems", "MS Office", "Internet and networking"], ["Computer security"], []),
  },
  {
    file: "v2-pedagogy", owner: "ctet", source: "https://ctet.nic.in/",
    subject: { code: "pedagogy", name: "Child Development and Pedagogy" },
    exams: [...TET, "tn-trb-pg", "tn-trb-bt"],
    topics: L(
      ["Concept of development and learning", "Principles of child development"],
      ["Influence of heredity and environment", "Piaget, Kohlberg and Vygotsky", "Learning and pedagogy"],
      ["Inclusive education and children with special needs", "Assessment and evaluation"],
      [],
    ),
  },
  {
    file: "v2-ctet-subjects", owner: "ctet", source: "https://ctet.nic.in/",
    subject: { code: "ctet-content", name: "Teaching Subjects" },
    exams: TET,
    topics: L(
      [],
      ["Language I: comprehension and pedagogy", "Language II: comprehension and pedagogy", "Mathematics content and pedagogy",
        "Environmental studies content and pedagogy", "Science content and pedagogy", "Social studies content and pedagogy"],
      [],
      ["CTET paper practice"],
    ),
  },
  // ------------------------------------------------------------------ TNPSC (state-specific units)
  {
    retrieved: "2026-12-02", file: "full-tamil-nadu", owner: "tnpsc-group-4", source: TNPSC_SRC,
    subject: { code: "tamil-nadu", name: "Tamil Nadu: History, Culture and Administration" },
    exams: TNPSC_GS,
    // Units V (Tamil Nadu part) and VI of the TNPSC General Studies syllabus (codes 495, 496, 497; dated 12.12.2024).
    topics: L(
      ["Tamil Nadu at a glance", "Geography of Tamil Nadu and its economic impact"],
      ["History, culture and heritage of Tamil Nadu", "Thirukkural", "Social reform movements in Tamil Nadu",
        "Development administration in Tamil Nadu", "Welfare schemes of Tamil Nadu",
        "History of Tamil society and archaeological discoveries", "Tamil literature from the Sangam age to today",
        "Role of Tamil Nadu in the freedom struggle", "Role of women in the freedom struggle", "Education and health systems in Tamil Nadu",
        "Political parties and the political system in Tamil Nadu"],
      ["Social justice and the Tamil Nadu development model", "Justice Party, Self-Respect and Dravidian movements",
        "Contributions of Thanthai Periyar and Perarignar Anna", "Human development indicators in Tamil Nadu",
        "Reservation policy and access to social resources", "e-Governance in Tamil Nadu", "Achievements of Tamil Nadu in various fields"],
      ["Tamil Nadu units practice"],
    ),
  },
  {
    file: "full-tamil-language", owner: "tnpsc-group-4", source: "https://www.tnpsc.gov.in/",
    subject: { code: "tamil-language", name: "Tamil Eligibility and Language Paper" },
    // TNPSC Tamil Eligibility-cum-Scoring Test and Tamil eligibility papers; TN TET Language I; TRB Tamil eligibility part.
    exams: [...TNPSC_ALL, "tn-tet", ...TRB],
    topics: L(["Tamil letters and words"], ["Tamil grammar", "Tamil literature", "Tamil scholars and their works"], [], ["Tamil paper practice"]),
  },
  // ------------------------------------------------------------------ UPSC mains, banking mains, railways technical
  {
    file: "full-upsc-mains", owner: "upsc-cse", source: "https://upsc.gov.in/",
    subject: { code: "upsc-mains", name: "Civil Services Mains" },
    exams: ["upsc-cse", "tnpsc-group-1", ...STATE_PSC],
    topics: L(
      ["Answer writing basics"],
      ["Indian society", "Governance and social justice", "International relations", "Internal security and disaster management",
        "Ethics, integrity and aptitude"],
      ["Essay writing", "Optional subject planning"],
      ["Mains answer writing practice"],
    ),
  },
  {
    file: "full-bank-mains", owner: "rbi-grade-b", source: "https://opportunities.rbi.org.in/",
    subject: { code: "bank-mains", name: "Banking Mains and Descriptive" },
    exams: ["ibps-po", "sbi-po", "rbi-grade-b"],
    topics: L([], ["Essay writing for banks", "Letter writing for banks", "Economic and social issues", "Finance and management"], [], ["Descriptive paper practice"]),
  },
  {
    file: "full-rrb-technical", owner: "rrb-alp", source: "https://indianrailways.gov.in/",
    subject: { code: "rrb-technical", name: "Basic Science and Engineering (ALP)" },
    exams: ["rrb-alp"],
    topics: L(["Engineering drawing basics"], ["Basic electricity", "Workshop calculation and science", "Mechanics basics", "Basic electronics"], [], ["ALP technical practice"]),
  },
  // ------------------------------------------------------------------ school
  {
    file: "full-primary-maths", owner: "school-primary", source: "https://ncert.nic.in/",
    subject: { code: "primary-maths", name: "Maths (Class 1-5)" },
    exams: ["school-primary"],
    topics: L(
      ["Numbers up to 100", "Addition and subtraction"],
      ["Multiplication and division", "Fractions", "Measurement: length, weight and capacity", "Money", "Time and calendar"],
      ["Shapes and patterns", "Data handling"],
      ["Mixed word problems"],
    ),
  },
  {
    file: "full-primary-evs", owner: "school-primary", source: "https://ncert.nic.in/",
    subject: { code: "primary-evs", name: "Environmental Studies (Class 1-5)" },
    exams: ["school-primary"],
    topics: L(["My family and me", "Plants around us"], ["Animals", "Food", "Water", "Shelter", "Travel and transport"], ["Our environment"], ["EVS review"]),
  },
  {
    file: "full-primary-english", owner: "school-primary", source: "https://ncert.nic.in/",
    subject: { code: "primary-english", name: "English (Class 1-5)" },
    exams: ["school-primary"],
    topics: L(["Alphabet and phonics"], ["Naming words and action words", "Making sentences", "Reading short stories"], ["Writing a paragraph"], ["Reading practice"]),
  },
  {
    file: "full-middle-maths", owner: "school-middle", source: "https://ncert.nic.in/",
    subject: { code: "middle-maths", name: "Maths (Class 6-8)" },
    exams: ["school-middle"],
    topics: L(
      ["Integers", "Fractions and decimals"],
      ["Rational numbers", "Algebraic expressions", "Linear equations in one variable", "Ratio and percentage", "Lines and angles",
        "Triangles", "Perimeter and area"],
      ["Exponents and powers", "Squares and square roots", "Data handling and graphs", "Mensuration"],
      ["Class 6-8 maths practice"],
    ),
  },
  {
    file: "full-middle-science", owner: "school-middle", source: "https://ncert.nic.in/",
    subject: { code: "middle-science", name: "Science (Class 6-8)" },
    exams: ["school-middle"],
    topics: L(
      ["Food and nutrition", "Materials around us"],
      ["Motion and measurement", "Light, shadows and reflection", "Electricity and circuits", "Heat", "Acids, bases and salts",
        "Living organisms and habitats", "Reproduction in plants"],
      ["Cell structure", "Force and pressure", "Sound", "Chemical effects of electric current"],
      ["Class 6-8 science practice"],
    ),
  },
  {
    file: "full-middle-social", owner: "school-middle", source: "https://ncert.nic.in/",
    subject: { code: "middle-social", name: "Social Science (Class 6-8)" },
    exams: ["school-middle"],
    topics: L(["Maps and the globe"], ["Early civilisations", "Medieval kingdoms", "Resources", "Our government", "Local government"],
      ["Colonial rule and the freedom struggle", "The Constitution and our rights"], ["Class 6-8 social science practice"]),
  },
  {
    file: "full-board-maths", owner: "school-board-10", source: "https://ncert.nic.in/",
    subject: { code: "board-maths", name: "Maths (Class 9-10)" },
    exams: ["school-board-10"],
    topics: L(
      ["Real numbers", "Polynomials"],
      ["Pair of linear equations", "Quadratic equations", "Arithmetic progressions", "Triangles", "Coordinate geometry",
        "Introduction to trigonometry", "Circles"],
      ["Applications of trigonometry", "Areas related to circles", "Surface areas and volumes", "Statistics", "Probability"],
      ["Board exam maths practice"],
    ),
  },
  {
    file: "full-board-science", owner: "school-board-10", source: "https://ncert.nic.in/",
    subject: { code: "board-science", name: "Science (Class 9-10)" },
    exams: ["school-board-10"],
    topics: L(
      ["Matter and its nature"],
      ["Chemical reactions and equations", "Acids, bases and salts", "Metals and non-metals", "Carbon and its compounds",
        "Life processes", "Control and coordination", "How organisms reproduce", "Heredity", "Light: reflection and refraction",
        "The human eye", "Electricity", "Magnetic effects of electric current"],
      ["Our environment and natural resources"],
      ["Board exam science practice"],
    ),
  },
  {
    file: "full-board-social", owner: "school-board-10", source: "https://ncert.nic.in/",
    subject: { code: "board-social", name: "Social Science (Class 9-10)" },
    exams: ["school-board-10"],
    topics: L(
      ["Map skills"],
      ["Rise of nationalism in Europe", "Nationalism in India", "Resources and development", "Agriculture", "Manufacturing industries",
        "Power sharing and federalism", "Political parties", "Development", "Money and credit"],
      ["Globalisation and the Indian economy"],
      ["Board exam social science practice"],
    ),
  },
  {
    file: "full-board-english", owner: "school-board-10", source: "https://ncert.nic.in/",
    subject: { code: "board-english", name: "English (Class 9-10)" },
    exams: ["school-board-10"],
    topics: L(["Reading comprehension"], ["Prose and poetry", "Grammar: tenses, voice and reported speech", "Letter writing"], [], ["Board exam English practice"]),
  },
  {
    file: "full-physics", owner: "jee", source: "https://jeemain.nta.nic.in/",
    subject: { code: "physics", name: "Physics (Class 11-12)" },
    exams: [S12, ...JEE, ...NEET, "cuet-ug"],
    topics: L(
      ["Units and measurement", "Motion in a straight line", "Motion in a plane"],
      ["Laws of motion", "Work, energy and power", "Rotational motion", "Gravitation", "Properties of solids and liquids",
        "Thermodynamics", "Kinetic theory of gases", "Oscillations and waves", "Electrostatics", "Current electricity",
        "Magnetic effects of current and magnetism", "Electromagnetic induction and alternating current", "Optics"],
      ["Electromagnetic waves", "Dual nature of matter and radiation", "Atoms and nuclei", "Semiconductor electronics"],
      ["Physics previous-pattern practice"],
    ),
  },
  {
    file: "full-chemistry", owner: "jee", source: "https://jeemain.nta.nic.in/",
    subject: { code: "chemistry", name: "Chemistry (Class 11-12)" },
    exams: [S12, ...JEE, ...NEET, "cuet-ug"],
    topics: L(
      ["Some basic concepts of chemistry", "Atomic structure", "Classification of elements and periodicity"],
      ["Chemical bonding and molecular structure", "Chemical thermodynamics", "Equilibrium", "Redox reactions", "Solutions",
        "Electrochemistry", "Chemical kinetics", "Basic principles of organic chemistry", "Hydrocarbons"],
      ["p-block elements", "d- and f-block elements", "Coordination compounds", "Haloalkanes and haloarenes",
        "Alcohols, phenols and ethers", "Aldehydes, ketones and carboxylic acids", "Amines", "Biomolecules"],
      ["Chemistry previous-pattern practice"],
    ),
  },
  {
    file: "full-maths-hs", owner: "jee", source: "https://jeemain.nta.nic.in/",
    subject: { code: "maths-hs", name: "Mathematics (Class 11-12)" },
    exams: [S12, ...JEE, "cuet-ug", "nda"],
    topics: L(
      ["Sets, relations and functions", "Trigonometric functions"],
      ["Complex numbers and quadratic equations", "Sequences and series", "Permutations and combinations", "Binomial theorem",
        "Straight lines", "Conic sections", "Limits and continuity", "Differentiation", "Matrices and determinants"],
      ["Applications of derivatives", "Integrals", "Differential equations", "Vectors", "Three dimensional geometry",
        "Probability", "Linear programming"],
      ["Mathematics previous-pattern practice"],
    ),
  },
  {
    file: "full-biology", owner: "neet-ug", source: "https://neet.nta.nic.in/",
    subject: { code: "biology", name: "Biology (Class 11-12)" },
    exams: [S12, ...NEET, "cuet-ug"],
    topics: L(
      ["The living world", "Cell: the unit of life"],
      ["Plant kingdom", "Animal kingdom", "Biomolecules", "Plant physiology", "Digestion and breathing", "Circulation and excretion",
        "Neural control and coordination", "Reproduction", "Principles of inheritance and variation", "Molecular basis of inheritance"],
      ["Evolution", "Human health and disease", "Microbes in human welfare", "Biotechnology", "Ecology"],
      ["Biology previous-pattern practice"],
    ),
  },
  {
    file: "full-commerce", owner: "school-12-commerce", source: "https://ncert.nic.in/",
    subject: { code: "commerce", name: "Accountancy and Business Studies" },
    exams: ["school-12-commerce", "cuet-ug"],
    topics: L(
      ["Introduction to accounting", "Nature and purpose of business"],
      ["Journal and ledger", "Trial balance and final accounts", "Partnership accounts", "Company accounts", "Principles of management",
        "Marketing", "Financial management"],
      ["Analysis of financial statements", "Cash flow statement"],
      ["Commerce board practice"],
    ),
  },
  {
    file: "full-economics", owner: "school-12-commerce", source: "https://ncert.nic.in/",
    subject: { code: "economics", name: "Economics (Class 11-12)" },
    exams: ["school-12-commerce", "school-12-arts", "cuet-ug"],
    topics: L(
      ["Introduction to economics"],
      ["Demand and supply", "Consumer equilibrium", "Production and costs", "Forms of market", "National income accounting",
        "Money and banking", "Government budget", "Balance of payments"],
      ["Indian economic development"],
      ["Economics board practice"],
    ),
  },
  {
    file: "full-humanities", owner: "school-12-arts", source: "https://ncert.nic.in/",
    subject: { code: "humanities", name: "History, Political Science and Geography (Class 11-12)" },
    exams: ["school-12-arts", "cuet-ug"],
    topics: L(
      ["Themes in Indian history: early"],
      ["Themes in Indian history: medieval", "Themes in Indian history: modern", "Political theory", "Contemporary world politics",
        "Politics in India since independence", "Fundamentals of physical geography", "Fundamentals of human geography",
        "India: people and economy"],
      ["Practical geography and maps"],
      ["Humanities board practice"],
    ),
  },
  // ------------------------------------------------------------------ law
  {
    file: "full-legal-reasoning", owner: "clat", source: "https://consortiumofnlus.ac.in/",
    subject: { code: "legal-reasoning", name: "Legal Reasoning" },
    exams: ["clat", "judicial-services"],
    topics: L(["Legal terms and principles"], ["Law of contract basics", "Law of torts basics", "Criminal law basics", "Constitutional law principles"],
      ["Legal reasoning passages"], ["CLAT legal reasoning practice"]),
  },
  {
    file: "full-law", owner: "judicial-services", source: "https://ecourts.gov.in/",
    subject: { code: "law", name: "Law (Judicial Services)" },
    exams: ["judicial-services"],
    topics: L(
      ["Introduction to the Indian legal system"],
      ["Constitution of India", "Code of Civil Procedure", "Bharatiya Nagarik Suraksha Sanhita", "Bharatiya Nyaya Sanhita",
        "Bharatiya Sakshya Adhiniyam", "Indian Contract Act", "Transfer of Property Act", "Specific Relief Act", "Limitation Act",
        "Hindu law and Muslim law"],
      ["Judgment writing", "Translation"],
      ["Judicial services previous-pattern practice"],
    ),
  },
  // ------------------------------------------------------------------ university and professional
  {
    file: "full-study-skills", owner: "ug-college", source: "https://www.ugc.gov.in/",
    subject: { code: "study-skills", name: "College Study Skills" },
    exams: ["ug-college"],
    topics: L(["Note making", "Time management for semesters"], ["Writing assignments", "Research basics and citations", "Presentation skills"],
      ["Project and internship reports"], ["Semester exam practice"]),
  },
  {
    file: "full-research-methods", owner: "pg-masters", source: "https://www.ugc.gov.in/",
    subject: { code: "research-methods", name: "Research Methodology" },
    exams: ["pg-masters", "ugc-net"],
    topics: L(["What research is"], ["Literature review", "Research design", "Sampling and data collection", "Statistics for research",
      "Academic writing and plagiarism"], ["Thesis writing", "PhD entrance interview"], ["Research methodology practice"]),
  },
  {
    file: "full-ugc-net", owner: "ugc-net", source: "https://ugcnet.nta.ac.in/",
    subject: { code: "net-paper-1", name: "UGC NET Paper 1" },
    exams: ["ugc-net"],
    topics: L(["Teaching aptitude", "Research aptitude"], ["Comprehension", "Communication", "Mathematical reasoning and aptitude",
      "Logical reasoning", "Data interpretation", "Information and communication technology", "People, development and environment",
      "Higher education system"], [], ["Paper 1 practice"]),
  },
  {
    file: "full-engineering-maths", owner: "gate", source: "https://gate2026.iitg.ac.in/",
    subject: { code: "engineering-maths", name: "Engineering Mathematics (GATE)" },
    exams: ["gate"],
    topics: L(["Linear algebra", "Calculus"], ["Differential equations", "Complex variables", "Probability and statistics", "Numerical methods"],
      ["Transform theory"], ["GATE previous-pattern practice"]),
  },
  {
    file: "full-gate-cs", owner: "gate", source: "https://gate2026.iitg.ac.in/",
    subject: { code: "gate-cs", name: "GATE Computer Science (CS)" },
    exams: ["gate"],
    topics: L(["Discrete mathematics", "Digital logic"], ["Computer organisation and architecture", "Programming and data structures",
      "Algorithms", "Operating systems", "Databases", "Computer networks"], ["Theory of computation", "Compiler design"], ["GATE CS practice"]),
  },
  {
    file: "full-dilr", owner: "cat", source: "https://iimcat.ac.in/",
    subject: { code: "dilr", name: "Data Interpretation and Logical Reasoning (CAT)" },
    exams: ["cat"],
    topics: L(["Tables and charts"], ["Bar and line graphs", "Caselets", "Arrangements", "Games and tournaments", "Set-based puzzles"],
      ["Networks and routes"], ["CAT DILR sets practice"]),
  },
  {
    file: "full-coding-interviews", owner: "placements", source: "https://www.ugc.gov.in/",
    subject: { code: "coding-interviews", name: "Coding and Interviews" },
    exams: ["placements"],
    topics: L(["Programming basics", "Arrays and strings"], ["Recursion", "Linked lists", "Stacks and queues", "Hashing", "Trees",
      "Sorting and searching", "SQL and databases", "Resume writing", "Group discussion"], ["Graphs", "Dynamic programming",
      "System design basics", "HR interview"], ["Mock coding interviews"]),
  },
  {
    file: "full-ca", owner: "ca", source: "https://www.icai.org/",
    subject: { code: "ca", name: "Chartered Accountancy" },
    exams: ["ca"],
    topics: L(
      ["Foundation: accounting", "Foundation: business laws", "Foundation: quantitative aptitude", "Foundation: business economics"],
      ["Intermediate: advanced accounting", "Intermediate: corporate and other laws", "Intermediate: taxation",
        "Intermediate: cost and management accounting", "Intermediate: auditing and ethics",
        "Intermediate: financial management and strategic management"],
      ["Final: financial reporting", "Final: advanced financial management", "Final: advanced auditing",
        "Final: direct tax laws and international taxation", "Final: indirect tax laws", "Final: integrated business solutions"],
      ["ICAI mock test practice"],
    ),
  },
  {
    file: "full-cs", owner: "cs", source: "https://www.icsi.edu/",
    subject: { code: "cs", name: "Company Secretary" },
    exams: ["cs"],
    topics: L(
      ["CSEET: business communication", "CSEET: legal aptitude and logical reasoning", "CSEET: economic and business environment",
        "CSEET: current affairs"],
      ["Executive: jurisprudence, interpretation and general laws", "Executive: company law and practice",
        "Executive: setting up of business entities", "Executive: corporate accounting and financial management",
        "Executive: capital market and securities laws", "Executive: economic, commercial and intellectual property laws",
        "Executive: tax laws and practice"],
      ["Professional: environmental, social and governance", "Professional: drafting, pleadings and appearances",
        "Professional: compliance management, audit and due diligence",
        "Professional: corporate restructuring, valuation and insolvency"],
      ["ICSI test paper practice"],
    ),
  },
  // ------------------------------------------------------------------ CA and CS stage tracks (R22)
  // Papers and chapter areas follow the ICAI scheme (Foundation, Intermediate, Final) and the ICSI scheme (CSEET, Executive,
  // Professional). Names only, to be checked against the current ICAI / ICSI notification before any topic is published.
  {
    file: "full-ca-foundation", owner: "ca-foundation", source: "https://www.icai.org/",
    subject: { code: "ca-foundation", name: "CA Foundation" },
    exams: ["ca-foundation"],
    topics: L(
      ["Paper 1: Accounting basics and the accounting equation", "Paper 1: Journal, ledger and trial balance", "Paper 2: Law of contract",
        "Paper 3: Ratio, proportion, indices and logarithms", "Paper 4: Nature and scope of business economics"],
      ["Paper 1: Final accounts of sole proprietors", "Paper 1: Bank reconciliation statement", "Paper 1: Depreciation and inventories",
        "Paper 1: Partnership accounts", "Paper 1: Company accounts", "Paper 2: Sale of goods act", "Paper 2: Indian partnership act",
        "Paper 2: Limited liability partnership act", "Paper 2: Companies act", "Paper 3: Equations, inequalities, sequences and series",
        "Paper 3: Permutations, combinations and sets", "Paper 3: Statistical description of data", "Paper 3: Measures of central tendency and dispersion",
        "Paper 3: Probability and theoretical distributions", "Paper 3: Correlation and regression", "Paper 3: Index numbers",
        "Paper 4: Demand and supply", "Paper 4: Theory of production and cost", "Paper 4: Price determination in markets",
        "Paper 4: Business cycles", "Paper 4: Business and commercial knowledge"],
      ["Paper 3: Logical reasoning, verbal and non-verbal", "Paper 3: Mathematics of finance", "Paper 1: Accounting for special transactions"],
      ["CA Foundation mock test practice"],
    ),
  },
  {
    file: "full-ca-inter", owner: "ca-inter", source: "https://www.icai.org/",
    subject: { code: "ca-inter", name: "CA Intermediate" },
    exams: ["ca-inter"],
    topics: L(
      ["Group 1, Advanced accounting: accounting standards basics", "Group 1, Corporate and other laws: the Companies Act, 2013 basics",
        "Group 1, Taxation: basis of charge and residential status", "Group 2, Cost and management accounting: cost concepts and classification",
        "Group 2, Auditing and ethics: nature, objective and scope of audit", "Group 2, Financial and strategic management: time value of money"],
      ["Group 1, Advanced accounting: share capital and debentures", "Group 1, Advanced accounting: accounts from incomplete records and partnership",
        "Group 1, Advanced accounting: amalgamation and reconstruction", "Group 1, Corporate and other laws: the Indian Contract Act, 1872",
        "Group 1, Corporate and other laws: the Negotiable Instruments Act, 1881", "Group 1, Taxation: heads of income",
        "Group 1, Taxation: GST in India, supply and levy", "Group 1, Taxation: GST input tax credit and returns",
        "Group 2, Cost and management accounting: material, labour and overheads", "Group 2, Cost and management accounting: costing methods and techniques",
        "Group 2, Auditing and ethics: audit planning, evidence and documentation", "Group 2, Auditing and ethics: internal control, company audit and professional ethics",
        "Group 2, Financial and strategic management: financial ratios and leverage", "Group 2, Financial and strategic management: capital budgeting and cost of capital"],
      ["Group 1, Advanced accounting: consolidated financial statements", "Group 1, Taxation: clubbing, set-off and deductions",
        "Group 2, Cost and management accounting: standard costing and budgetary control", "Group 2, Financial and strategic management: strategic management"],
      ["CA Intermediate mock test practice"],
    ),
  },
  {
    file: "full-ca-final", owner: "ca-final", source: "https://www.icai.org/",
    subject: { code: "ca-final", name: "CA Final" },
    exams: ["ca-final"],
    topics: L(
      ["Group 1, Financial reporting: Indian Accounting Standards overview", "Group 1, Advanced auditing and professional ethics: the auditor duties and independence",
        "Group 2, Indirect tax laws: GST law basics", "Group 2, Direct tax laws: income-tax basics for advanced study"],
      ["Group 1, Financial reporting: group accounting and consolidation", "Group 1, Financial reporting: Ind AS on assets, revenue and leases",
        "Group 1, Advanced financial management: derivatives and risk management", "Group 1, Advanced financial management: portfolio management and mergers",
        "Group 1, Advanced auditing and professional ethics: audit of banks and public sector", "Group 1, Advanced auditing and professional ethics: standards on auditing",
        "Group 2, Direct tax laws and international taxation: assessment of companies and firms", "Group 2, Direct tax laws and international taxation: transfer pricing and international taxation",
        "Group 2, Indirect tax laws: GST valuation, place of supply and refunds", "Group 2, Indirect tax laws: customs and foreign trade policy"],
      ["Group 2, Integrated business solutions: case study approach", "Group 2, Integrated business solutions: strategic and financial integration",
        "Group 1, Financial reporting: Ind AS for banks and insurance"],
      ["CA Final mock test practice"],
    ),
  },
  {
    file: "full-cs-foundation", owner: "cs-foundation", source: "https://www.icsi.edu/",
    subject: { code: "cs-foundation", name: "CS Foundation (CSEET)" },
    exams: ["cs-foundation"],
    topics: L(
      ["Business communication: communication basics", "Legal aptitude: sources of law and the Indian legal system", "Economic and business environment: basic economic concepts",
        "Current affairs: staying updated with business news"],
      ["Business communication: grammar, vocabulary and comprehension", "Business communication: business letters and writing", "Legal aptitude: the Indian Contract Act basics",
        "Legal aptitude: law of torts, crimes and company basics", "Logical reasoning: series, analogies and puzzles", "Logical reasoning: arguments and inferences",
        "Economic and business environment: demand, supply and market structure", "Economic and business environment: the Indian economy and policy", "Economic and business environment: business forms and regulation"],
      ["Presentation and communication skills", "Legal and logical reasoning in business cases"],
      ["CSEET mock test practice"],
    ),
  },
  {
    file: "full-cs-executive", owner: "cs-executive", source: "https://www.icsi.edu/",
    subject: { code: "cs-executive", name: "CS Executive" },
    exams: ["cs-executive"],
    topics: L(
      ["Module 1, Jurisprudence, interpretation and general laws: introduction to law", "Module 1, Company law: the Companies Act, 2013 introduction",
        "Module 1, Tax laws: introduction to income-tax and GST", "Module 2, Corporate and management accounting: accounting basics"],
      ["Module 1, Jurisprudence, interpretation and general laws: interpretation of statutes", "Module 1, Jurisprudence, interpretation and general laws: general laws including contract and sale of goods",
        "Module 1, Company law: share capital, directors and meetings", "Module 1, Company law: accounts, audit, and winding up",
        "Module 1, Setting up of business entities and closure: entity types and registrations", "Module 1, Tax laws: income-tax computation", "Module 1, Tax laws: GST registration, returns and compliance",
        "Module 2, Corporate and management accounting: company accounts and cost accounting", "Module 2, Securities laws and capital markets: SEBI Act and securities contracts",
        "Module 2, Economic, business and commercial laws: FEMA, competition and consumer laws", "Module 2, Financial and strategic management: financial management and ratio analysis"],
      ["Module 2, Financial and strategic management: capital structure and strategy", "Module 1, Tax laws: tax planning and assessment procedures"],
      ["CS Executive test paper practice"],
    ),
  },
  {
    file: "full-cs-professional", owner: "cs-professional", source: "https://www.icsi.edu/",
    subject: { code: "cs-professional", name: "CS Professional" },
    exams: ["cs-professional"],
    topics: L(
      ["Module 1, Governance, risk management, compliances and ethics: corporate governance basics", "Module 1, Advanced tax laws: introduction to direct and indirect tax planning",
        "Module 1, Drafting, pleadings and appearances: legal drafting basics"],
      ["Module 1, Governance, risk management, compliances and ethics: risk management and compliance", "Module 1, Advanced tax laws: corporate tax and GST advanced",
        "Module 1, Drafting, pleadings and appearances: drafting of agreements and deeds", "Module 1, Drafting, pleadings and appearances: pleadings and appearances before authorities",
        "Module 2, Secretarial audit, compliance management and due diligence: secretarial audit", "Module 2, Secretarial audit, compliance management and due diligence: due diligence and compliance management",
        "Module 2, Corporate restructuring, valuation and insolvency: mergers, demergers and takeovers", "Module 2, Corporate restructuring, valuation and insolvency: valuation",
        "Module 2, Corporate restructuring, valuation and insolvency: insolvency and bankruptcy code", "Module 3, Elective: one subject chosen from the ICSI list"],
      ["Module 3, Elective: advanced subject practice", "Module 2, Corporate restructuring, valuation and insolvency: cross-border restructuring"],
      ["CS Professional test paper practice"],
    ),
  },
  {
    file: "full-cma", owner: "cma", source: "https://icmai.in/",
    subject: { code: "cma", name: "Cost and Management Accountancy" },
    exams: ["cma"],
    topics: L(
      ["Foundation: business laws and communication", "Foundation: financial and cost accounting",
        "Foundation: business mathematics and statistics", "Foundation: business economics and management"],
      ["Intermediate: business laws and ethics", "Intermediate: financial accounting", "Intermediate: direct and indirect taxation",
        "Intermediate: cost accounting", "Intermediate: operations and strategic management",
        "Intermediate: corporate accounting and auditing", "Intermediate: financial management and business data analytics",
        "Intermediate: management accounting"],
      ["Final: corporate and economic laws", "Final: strategic financial management", "Final: direct tax laws and international taxation",
        "Final: strategic cost management", "Final: cost and management audit", "Final: indirect tax laws and practice"],
      ["ICMAI mock test practice"],
    ),
  },
  {
    file: "full-acca", owner: "acca", source: "https://www.accaglobal.com/",
    subject: { code: "acca", name: "ACCA" },
    exams: ["acca"],
    topics: L(["Business and technology", "Management accounting", "Financial accounting"], ["Corporate and business law",
      "Performance management", "Taxation", "Financial reporting", "Audit and assurance", "Financial management"],
      ["Strategic business leader", "Strategic business reporting", "Options papers"], ["ACCA past exam practice"]),
  },
  {
    file: "full-neet-pg", owner: "neet-pg", source: "https://natboard.edu.in/",
    subject: { code: "neet-pg", name: "Medical Subjects (NEET-PG)" },
    exams: ["neet-pg"],
    topics: L(
      ["Anatomy", "Physiology", "Biochemistry"],
      ["Pathology", "Pharmacology", "Microbiology", "Forensic medicine", "Community medicine", "Ophthalmology", "Otorhinolaryngology (ENT)"],
      ["General medicine", "General surgery", "Obstetrics and gynaecology", "Paediatrics", "Orthopaedics", "Dermatology",
        "Psychiatry", "Radiology", "Anaesthesiology"],
      ["NEET-PG previous-pattern practice"],
    ),
  },
  // ------------------------------------------------------------------ study abroad and self-paced
  {
    file: "full-study-abroad", owner: "ielts", source: "https://ielts.org/",
    subject: { code: "study-abroad", name: "IELTS, GRE and GMAT" },
    exams: ["ielts"],
    topics: L(["Test formats and scoring"], ["IELTS listening", "IELTS reading", "IELTS writing task 1", "IELTS writing task 2",
      "IELTS speaking", "GRE verbal reasoning", "GRE quantitative reasoning", "GMAT quantitative reasoning", "GMAT verbal reasoning"],
      ["GRE analytical writing", "GMAT data insights"], ["Full-length practice tests"]),
  },
  {
    file: "full-spoken-english", owner: "language-learning", source: "https://www.education.gov.in/",
    subject: { code: "spoken-english", name: "Spoken English" },
    exams: ["language-learning"],
    topics: L(["Greetings and introductions", "Basic sentence patterns"], ["Tenses in daily speech", "Asking questions",
      "Phone and email conversations", "Pronunciation"], ["Group discussions", "Public speaking"], ["Conversation practice"]),
  },
  {
    file: "full-self-study", owner: "self-study", source: "https://www.skillindiadigital.gov.in/",
    subject: { code: "life-skills", name: "Skills and Certifications" },
    exams: ["self-study"],
    topics: L(["Setting a learning goal", "Study planning"], ["Digital literacy", "Spreadsheet basics", "Communication skills",
      "Financial literacy"], ["Data analysis basics", "Project management basics"], ["Certification practice tests"]),
  },
  // ------------------------------------------------------------------ R24: founder catalogue (2026-12-02)
  // TNPSC General Studies Units I to V, from the official syllabi: code 496 (Group 4, SSLC standard), code 495 (Group 2
  // and 2A prelims, degree standard) and code 497 (Group 1 prelims), all dated 12.12.2024, retrieved 2026-12-02 from
  // tnpsc.gov.in/static_pdf/syllabus/. Basics follow the SSLC-standard wording, core and advanced the degree-standard
  // additions. Unit VI and the Tamil Nadu parts of Unit V live in "tamil-nadu" above; aptitude in "quant" and "reasoning".
  {
    retrieved: "2026-12-02", file: "full-tnpsc-gs", owner: "tnpsc-group-4", source: TNPSC_SRC,
    subject: { code: "tnpsc-gs", name: "TNPSC General Studies" },
    exams: TNPSC_GS,
    topics: L(
      ["Nature of the universe and measurement of physical quantities", "Laws of motion, force, pressure and energy",
        "Mechanics, electricity, magnetism, light, sound and heat in daily life", "Elements, compounds, acids, bases and salts",
        "Petroleum products, fertilisers, pesticides and metallurgy", "Classification of living organisms",
        "Nutrition, health, hygiene and human diseases", "Location and physical features of India",
        "Monsoon, rainfall, weather and climate", "Rivers and water resources", "Soil, minerals and natural resources",
        "Forest and wildlife", "Indus Valley Civilisation", "Preamble and salient features of the Constitution",
        "Union, states and union territories", "Nature of the Indian economy"],
      ["Evolution, genetics and physiology", "Environmental science and ecology", "Agricultural pattern",
        "Transport and communication", "Population density and distribution", "Calamities, disaster management and climate change",
        "Geographical landmarks", "Guptas, Delhi Sultans, Mughals and Marathas", "South Indian history",
        "National renaissance and early uprisings against British rule", "Indian National Congress and the emergence of leaders",
        "Different modes of agitation in the freedom struggle", "Characteristics of Indian culture and unity in diversity",
        "India as a secular state", "Citizenship, fundamental rights, fundamental duties and directive principles",
        "Union executive and Union legislature", "State executive and state legislature", "Local governments and Panchayat Raj",
        "Centre-state relations and the spirit of federalism", "Elections, the judiciary and the rule of law",
        "Corruption in public life, Lokpal and Lokayukta", "Right to Information, consumer protection and human rights",
        "Empowerment of women", "Five-year plans, the Planning Commission and NITI Aayog",
        "Sources of revenue, the Reserve Bank of India and the Finance Commission",
        "Goods and Services Tax and Union-state resource sharing", "Employment generation, land reforms and agriculture",
        "Science and technology in agriculture", "Industrial growth and rural welfare programmes",
        "Social problems: population, education, health, employment and poverty"],
      ["Scientific temper, reasoning and conceptual learning", "Laser, electronics and communications",
        "Latest inventions in science and technology", "Racial and linguistic groups and major tribes",
        "Environmental pollution, climate change and green energy", "Age of Vijayanagara and Bahmani kingdoms",
        "Growth of Satyagraha and militant movements", "Communalism and partition",
        "Change and continuity in the socio-cultural history of India",
        "Prominent personalities in arts, science, literature and philosophy", "Fiscal policy and monetary policy",
        "Structure of the Indian economy", "Public delivery systems and general administration"],
      ["TNPSC General Studies unit tests"],
    ),
  },
  {
    // TNPSC Part C General English (Group 2 and 2A prelims, code 495; Group 4, code 496): Units I to VII.
    retrieved: "2026-12-02", file: "full-tnpsc-general-english", owner: "tnpsc-group-2", source: TNPSC_SRC,
    subject: { code: "tnpsc-english", name: "TNPSC General English" },
    exams: ["tnpsc-group-4", "tnpsc-group-2", "tnpsc-group-2a", "tnpsc-group-5a"],
    topics: L(
      ["Parts of speech and concord", "Tenses", "Synonyms, antonyms, homonyms and homophones",
        "Singular and plural, abbreviations and compound words"],
      ["Active and passive voice", "Types of sentences and their transformation", "Main and auxiliary verbs, infinitives, gerunds and participles",
        "Question tags and sentence patterns", "Simple, compound and complex sentences", "Degrees of comparison",
        "Direct and indirect speech", "Synthesis of sentences and punctuation", "Collocations, idioms, phrases and phrasal verbs",
        "One-word substitution and correct usage of words", "Letter writing and jumbled sentences",
        "Administrative and official technical terms", "Reading comprehension: news, headlines and editorials",
        "Translation: words, sentences, tense and voice"],
      ["Figures of speech", "Poetry appreciation (SSLC textbook poems)", "Prose and drama (SSLC textbook lessons)"],
      ["TNPSC General English practice"],
    ),
  },
  {
    // Combined Technical Services: the subject paper follows each post's syllabus PDF on tnpsc.gov.in.
    file: "full-tnpsc-ctse", owner: "tnpsc-ctse", source: TNPSC_SRC,
    subject: { code: "tnpsc-ctse", name: "TNPSC Technical Subject Paper" },
    exams: ["tnpsc-ctse"],
    topics: L(["Reading your post's subject syllabus"], ["Degree and PG standard subject paper", "Diploma and ITI standard subject paper"], [],
      ["Technical subject paper practice"]),
  },
  {
    // Groups 7 and 8 recruit Executive Officers for the Hindu Religious and Charitable Endowments Department.
    file: "full-tnpsc-religion", owner: "tnpsc-group-7", source: TNPSC_SRC,
    subject: { code: "tnpsc-religion", name: "Hindu Religion (Executive Officer posts)" },
    exams: ["tnpsc-group-7", "tnpsc-group-8"],
    topics: L(["Hindu religion: basic concepts"], ["Saivism and its literature", "Vaishnavism and its literature", "Temples and festivals of Tamil Nadu"],
      [], ["Hindu religion paper practice"]),
  },
  // State PSC civil services: each state sets its own history, geography, economy and language papers on top of the
  // shared general studies. One subject per state; topic names only, checked against each commission's notification.
  ...[
    ["kpsc-kas", "karnataka", "Karnataka", "https://kpsc.kar.nic.in/", "Kannada"],
    ["kerala-psc-kas", "kerala", "Kerala", "https://www.keralapsc.gov.in/", "Malayalam"],
    ["appsc-group-1", "andhra-pradesh", "Andhra Pradesh", "https://psc.ap.gov.in/", "Telugu"],
    ["tgpsc-group-1", "telangana", "Telangana", "https://www.tspsc.gov.in/", "Telugu"],
    ["mpsc-rajyaseva", "maharashtra", "Maharashtra", "https://mpsc.gov.in/", "Marathi"],
    ["uppsc-pcs", "uttar-pradesh", "Uttar Pradesh", "https://uppsc.up.nic.in/", "Hindi"],
    ["bpsc-cce", "bihar", "Bihar", "https://www.bpsc.bih.nic.in/", "Hindi"],
    ["rpsc-ras", "rajasthan", "Rajasthan", "https://rpsc.rajasthan.gov.in/", "Hindi"],
    ["wbpsc-wbcs", "west-bengal", "West Bengal", "https://psc.wb.gov.in/", "Bengali"],
    ["mppsc-sse", "madhya-pradesh", "Madhya Pradesh", "https://mppsc.mp.gov.in/", "Hindi"],
  ].map(([exam, code, state, source, lang]) => ({
    file: `full-psc-${code}`, owner: exam, source,
    subject: { code: `psc-${code}`, name: `${state}: State General Studies` },
    exams: [exam],
    topics: L(
      [`${state} at a glance`],
      [`History and culture of ${state}`, `Geography of ${state}`, `Economy of ${state}`, `Polity and administration of ${state}`,
        `Welfare schemes of ${state}`, `${lang} language paper`],
      [`Current issues in ${state}`],
      [`${state} state paper practice`],
    ),
  })),
  {
    // Defence officer exams: CDS, AFCAT and NDA share the officer selection path through the SSB interview.
    file: "full-defence", owner: "cds", source: "https://upsc.gov.in/",
    subject: { code: "defence", name: "Defence Awareness and Officer Selection" },
    exams: DEFENCE,
    topics: L(["Indian armed forces: structure and ranks"], ["Defence current affairs", "Military aptitude and spatial reasoning"],
      ["SSB interview: stages and preparation"], ["Defence paper practice"]),
  },
  {
    // TN TRB: PG and BT Assistant exams test the main subject and educational methodology; polytechnic lecturers the
    // engineering or science subject.
    file: "full-tn-trb", owner: "tn-trb-pg", source: "https://www.trb.tn.gov.in/",
    subject: { code: "tn-trb", name: "TN TRB Subject Papers" },
    exams: TRB,
    topics: L(["Reading your subject syllabus"], ["Main subject: PG standard", "Main subject: UG standard", "Educational methodology",
      "Engineering and science subject paper (polytechnic)"], [], ["TRB subject paper practice"]),
  },
  {
    file: "full-net-paper-2", owner: "ugc-net", source: "https://ugcnet.nta.ac.in/",
    subject: { code: "net-paper-2", name: "UGC NET Subject Paper" },
    exams: ["ugc-net"],
    topics: L(["Choosing your NET subject"], ["Subject paper: core units", "Subject paper: electives and recent developments"], [],
      ["Subject paper practice"]),
  },
  {
    // CSIR NET: Part A general aptitude for all; Parts B and C in one of the five CSIR subjects.
    file: "full-csir-net", owner: "csir-net", source: "https://csirnet.nta.ac.in/",
    subject: { code: "csir-net", name: "CSIR NET" },
    exams: ["csir-net"],
    topics: L(["Part A: graphical analysis and numerical ability", "Part A: logical reasoning, series and puzzles"],
      ["Chemical sciences", "Earth, atmospheric, ocean and planetary sciences", "Life sciences", "Mathematical sciences", "Physical sciences"],
      ["Part C: higher-order problem solving"], ["CSIR NET paper practice"]),
  },
  // CMA stage tracks: papers of the ICMAI Syllabus 2022 (Foundation papers 1 to 4, Intermediate 5 to 12, Final 13 to 20).
  {
    file: "full-cma-foundation", owner: "cma-foundation", source: "https://icmai.in/",
    subject: { code: "cma-foundation", name: "CMA Foundation" },
    exams: ["cma-foundation"],
    topics: L(
      ["Paper 1: Introduction to business laws", "Paper 2: Accounting fundamentals", "Paper 3: Arithmetic and ratios", "Paper 4: Basic concepts of economics"],
      ["Paper 1: The Indian Contract Act, 1872", "Paper 1: The Sale of Goods Act, 1930", "Paper 1: The Negotiable Instruments Act, 1881",
        "Paper 1: Business communication", "Paper 2: Accounting for special transactions and final accounts", "Paper 2: Fundamentals of cost accounting",
        "Paper 3: Algebra and calculus basics", "Paper 3: Statistics: central tendency, dispersion and probability",
        "Paper 4: Demand, supply, production and cost", "Paper 4: Markets and money", "Paper 4: Fundamentals of management"],
      ["Paper 3: Correlation, regression and index numbers"],
      ["CMA Foundation practice"],
    ),
  },
  {
    file: "full-cma-inter", owner: "cma-inter", source: "https://icmai.in/",
    subject: { code: "cma-inter", name: "CMA Intermediate" },
    exams: ["cma-inter"],
    topics: L(
      ["Paper 5: Business laws and ethics", "Paper 6: Financial accounting", "Paper 7: Direct and indirect taxation", "Paper 8: Cost accounting"],
      ["Paper 9: Operations management and strategic management", "Paper 10: Corporate accounting and auditing",
        "Paper 11: Financial management and business data analytics", "Paper 12: Management accounting"],
      [], ["CMA Intermediate practice"],
    ),
  },
  {
    file: "full-cma-final", owner: "cma-final", source: "https://icmai.in/",
    subject: { code: "cma-final", name: "CMA Final" },
    exams: ["cma-final"],
    topics: L(
      [],
      ["Paper 13: Corporate and economic laws", "Paper 14: Strategic financial management", "Paper 15: Direct tax laws and international taxation",
        "Paper 16: Strategic cost management", "Paper 17: Cost and management audit", "Paper 18: Corporate financial reporting",
        "Paper 19: Indirect tax laws and practice"],
      ["Paper 20: Elective paper"],
      ["CMA Final practice"],
    ),
  },
];

/** A stable UUIDv7-shaped id from the topic code (version nibble 7, variant 8). Never changes for a code. */
export function topicId(code) {
  const h = createHash("sha256").update(`heymey-topic:${code}`).digest("hex");
  return `${h.slice(0, 8)}-${h.slice(8, 12)}-7${h.slice(13, 16)}-8${h.slice(17, 20)}-${h.slice(20, 32)}`;
}

const slug = (s) => s.toLowerCase().replace(/[^a-z0-9]+/g, "-").replace(/^-|-$/g, "");
const generated = (f) => f.startsWith("v2-") || f.startsWith("full-");

/** Every area with its topics flattened: id, code, name, level, order (1.. within the subject) and exam tags. Pure. */
export function plan() {
  return AREAS.map((a) => {
    let order = 0;
    const topics = [];
    for (const level of LEVELS) {
      for (const name of a.topics[level]) {
        const code = `${a.subject.code}.${slug(name)}`;
        const exams = [...new Set([...a.exams, ...((a.extra ?? {})[name] ?? [])])];
        topics.push({ id: topicId(code), code, name, level, order: ++order, exams });
      }
    }
    return { ...a, topics };
  });
}

function main() {
  // Hand-written syllabus files must not reuse a generated code.
  const existing = new Set();
  for (const f of readdirSync(new URL("../content/syllabus/", import.meta.url))) {
    if (generated(f)) continue;
    for (const m of readFileSync(new URL(`../content/syllabus/${f}`, import.meta.url), "utf8").matchAll(/code: ([a-z0-9.-]+)/g)) existing.add(m[1]);
  }

  const q = (s) => `'${String(s).replace(/'/g, "''")}'`;
  const sql = [
    "-- 016_seed_syllabus: syllabus outlines, basics to exam practice, for every catalogue track (topic names only).",
    "-- Generated by tools/gen-syllabi-v2.mjs; edit that file, not this one. Run after 015_seed_tracks.sql (topics are tagged",
    "-- only to exams that exist). Safe to run again: new rows are inserted, existing topics keep any Desk rename, reorder or",
    "-- retirement; exam tags are added, never removed. Topics stay drafts until the content team checks them.",
    "",
    "BEGIN;",
    "",
  ];
  const codes = new Set();
  let total = 0;
  const areas = plan();
  for (const a of areas) {
    const lines = [
      `# ${a.subject.name}: syllabus outline, basics to exam practice (generated by tools/gen-syllabi-v2.mjs).`,
      "# Draft until the content team checks it against the current official notification. Topic names only.",
      "exam:",
      `  code: ${a.owner}`,
      `  official_syllabus_url: ${a.source}`,
      ...(a.retrieved ? [`  source_retrieved_at: ${a.retrieved}`] : []),
      "review_status: draft",
      "",
      "subjects:",
      `  - code: ${a.subject.code}`,
      `    name: "${a.subject.name.replace(/"/g, '\\"')}"`,
      "    topics:",
    ];
    sql.push(
      `INSERT INTO "Subject" ("id","code","name","order") VALUES (gen_random_uuid(), ${q(a.subject.code)}, ${q(a.subject.name)}, 50)`,
      `ON CONFLICT ("code") DO NOTHING;`,
    );
    for (const t of a.topics) {
      if (existing.has(t.code)) throw new Error(`topic code ${t.code} already exists in a hand-written file`);
      if (codes.has(t.code)) throw new Error(`topic code ${t.code} is generated twice`);
      codes.add(t.code);
      total++;
      const shared = t.exams.filter((e) => e !== a.owner);
      lines.push(`      - id: ${t.id}`, `        code: ${t.code}`, `        name: "${t.name.replace(/"/g, '\\"')}"`, `        level: ${t.level}`);
      if (shared.length) lines.push(`        shared_with: [${shared.join(", ")}]`);
      lines.push(`        source: "${a.source}"`);
      sql.push(
        `INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES (${q(t.id)}, (SELECT "id" FROM "Subject" WHERE "code" = ${q(a.subject.code)}), ${q(t.code)}, ${q(t.name)}, ${t.order}, ${q(t.level)})`,
        `ON CONFLICT ("id") DO NOTHING;`,
        `INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT ${q(t.id)}, e, 0 FROM unnest(ARRAY[${t.exams.map(q).join(",")}]) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;`,
      );
    }
    writeFileSync(new URL(`../content/syllabus/${a.file}.yaml`, import.meta.url), `${lines.join("\n")}\n`);
    sql.push("");
  }
  sql.push(
    "COMMIT;",
    "",
    `-- Verify: missing must be 0 (${total} topics).`,
    `SELECT ${total} AS expected, ${total} - count(*) AS missing FROM "Topic" WHERE "code" IN (${[...codes].map(q).join(", ")});`,
  );
  writeFileSync(new URL("../infra/supabase/sql/016_seed_syllabus.sql", import.meta.url), `${sql.join("\n")}\n`);
  console.log(`${areas.length} subject areas, ${total} topics`);
}

if (process.argv[1] && /gen-syllabi-v2\.mjs$/.test(process.argv[1])) main();
