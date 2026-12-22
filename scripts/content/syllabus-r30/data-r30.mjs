// R30 official syllabus additions: TNPSC Groups 1A, 1B, 1C and 5A (English), CUET UG 2026 and UGC NET (Paper 1 and four subjects).
// Same shapes and naming pattern as scripts/content/syllabus-r29 (see content/syllabus/README-r29.md). Only headings that are
// printed in the exam body's own syllabus file are used; nothing comes from coaching sites. Unreachable exams are listed in
// content/syllabus/MISSING.md.
import { chs, names, units } from "../syllabus-r29/lib.mjs";

const at = (t) => `2026-12-04T${t}Z`;
const TN = (file, what, t) => ({ url: `https://tnpsc.gov.in/static_pdf/syllabus/${file}`, title: `TNPSC syllabus: ${what}`, at: at(t) });
const G1A_MAINS = TN("499_Group-1A%20mains.pdf", "Combined Civil Services IA (Main) Examination, Assistant Conservator of Forests (Group IA), Papers II to IV", "10:40");
const G1B_MAINS = TN("507_Group_1B%20mains.pdf", "Combined Civil Services IB (Main) Examination, Assistant Commissioner HR and CE (Group IB), Papers II to IV", "10:41");
const G1C_P2 = TN("6_General%20Studies%20-%20Paper%20II_Comb.pdf", "Group IC (District Educational Officer) Main Examination, Paper II General Studies", "10:42");
const G1C_P3 = TN("6_General%20Studies%20-%20Paper%20%20III_Comb.pdf", "Group IC (District Educational Officer) Main Examination, Paper III General Studies, code 466", "10:43");
const VA_ENG = TN("English%20Syllabus%20Group%20VA.pdf", "Combined Civil Services Examination (Group-VA), General English, descriptive, code 390", "10:44");

const CUET_BASE = "https://cdnbbsr.s3waas.gov.in/s3d1a21da7bca4abff8b0b61b87597de73/uploads/2025/12";
const CUET = (file, what, t) => ({ url: `${CUET_BASE}/${file}.pdf`, title: `NTA CUET (UG) 2026 syllabus: ${what}`, at: at(t) });
const UGC = (path, what, t) => ({ url: `https://www.ugcnetonline.in/showPdf.php?p1=NTA_All_R_Syllabus/${path}.pdf`, title: `UGC NET syllabus (NTA): ${what}`, at: at(t) });

export const R30_UNITS = [
  // ================================================================ TNPSC Group 1A (Assistant Conservator of Forests)
  ...[
    ["p2", "Paper II General Studies I", ["Modern History of India with specific reference to Tamil Nadu", "Tamil Nadu Economy and Social Issues in Tamil Nadu", "Constitution, Polity and Governance in India with specific reference to Tamil Nadu"]],
    ["p3", "Paper III General Studies II", ["General Science", "Science and Technology in Development", "Geography of India, Climate Change and Disaster Management"]],
    ["p4", "Paper IV General Studies III", ["Forestry", "Environment", "Biodiversity Conservation and Wildlife Management"]],
  ].map(([p, title, us]) => ({
    file: "r30-tnpsc-1a",
    exam: "tnpsc-group-1a",
    code: `r30-tn-g1a-mains-${p}`,
    name: `TNPSC Group 1A · Mains · ${title} (Degree standard)`,
    level: "core",
    sources: [G1A_MAINS],
    notes: "Descriptive paper, 250 marks. Group 1A Paper I is the Tamil Eligibility Test (Tamil-script PDF, not machine readable; see MISSING.md).",
    topics: units(us),
  })),
  // ================================================================ TNPSC Group 1B (Assistant Commissioner, HR and CE)
  {
    file: "r30-tnpsc-1b",
    exam: "tnpsc-group-1b",
    code: "r30-tn-g1b-mains-p2",
    name: "TNPSC Group 1B · Mains · Paper II General Studies (Degree standard)",
    level: "core",
    sources: [G1B_MAINS],
    notes: "Descriptive paper, 250 marks, nine units of 25 marks (Unit I 50). Unit VI may be answered in Tamil or English.",
    topics: units([
      "Modern History of India and Indian Culture",
      "Social Issues in India and Tamil Nadu",
      "Ethics and Integrity",
      "Indian Polity and Emerging Political Trends across the World affecting India",
      "Role and Impact of Science and Technology in the Development of India",
      "Tamil Society, Culture and Heritage",
      "General Geography and Geography of India with Special Reference to Tamil Nadu",
      "Environment, Biodiversity and Disaster Management",
      "Indian Economy: Current Economic Trends and Impact of Global Economy on India",
    ]),
  },
  {
    file: "r30-tnpsc-1b",
    exam: "tnpsc-group-1b",
    code: "r30-tn-g1b-mains-p3",
    name: "TNPSC Group 1B · Mains · Paper III Hindu Religion (Degree standard)",
    level: "core",
    sources: [G1B_MAINS],
    notes: "Descriptive paper, 250 marks, ten units of 25 marks.",
    topics: units([
      "Introduction to Philosophy and Religious Culture",
      "Indian Philosophical Systems",
      "Sacred Literature of Hinduism",
      "Saivism",
      "Historical Development of Vaishnavism",
      "Saints and Sages",
      "Salient Features of Hindu Culture",
      "Beliefs and Practices",
      "Social Consciousness of Hindu Festivals",
      "Ecology and Temple Maintenance",
    ]),
  },
  {
    file: "r30-tnpsc-1b",
    exam: "tnpsc-group-1b",
    code: "r30-tn-g1b-mains-p4",
    name: "TNPSC Group 1B · Mains · Paper IV Law (Degree standard)",
    level: "core",
    sources: [G1B_MAINS],
    notes: "Descriptive paper, 250 marks, ten units of 25 marks.",
    topics: units([
      "Jurisprudence",
      "Constitution and Human Rights Law",
      "Administrative Law",
      "Contract Law",
      "Law of Torts and Bharatiya Nyaya Sanhita",
      "Transfer of Property",
      "Land and Tenancy Laws",
      "Environmental Law",
      "Procedural Law",
      "Personal, Heritage and Archaeology Laws",
    ]),
  },
  // ================================================================ TNPSC Group 1C (District Educational Officer)
  {
    file: "r30-tnpsc-1c",
    exam: "tnpsc-group-1c",
    code: "r30-tn-g1c-mains-p2",
    name: "TNPSC Group 1C · Mains · Paper II General Studies (Degree standard)",
    level: "core",
    sources: [G1C_P2],
    notes: "Descriptive paper, 250 marks. The unit headings are the first four units of the Group 1B General Studies paper.",
    topics: units(["Modern History of India and Indian Culture", "Social Issues in India and Tamil Nadu", "Ethics and Integrity", "Indian Polity and Emerging Political Trends across the World affecting India"]),
  },
  {
    file: "r30-tnpsc-1c",
    exam: "tnpsc-group-1c",
    code: "r30-tn-g1c-mains-p3",
    name: "TNPSC Group 1C · Mains · Paper III General Studies (Degree standard)",
    level: "core",
    sources: [G1C_P3],
    notes: "Descriptive paper, 250 marks, code 466.",
    topics: units([
      "Role and Impact of Science and Technology in the Development of India",
      "Tamil Society, Culture and Heritage",
      "General Geography and Geography of India with Special Reference to Tamil Nadu",
      "Environment, Biodiversity and Disaster Management",
      "Indian Economy: Current Economic Trends and Impact of Global Economy on India",
    ]),
  },
  // ================================================================ TNPSC Group 5A (Assistant Section Officer, Secretariat)
  {
    file: "r30-tnpsc-5a",
    exam: "tnpsc-group-5a",
    code: "r30-tn-g5a-english",
    name: "TNPSC Group 5A · General English (Degree standard, descriptive)",
    level: "core",
    sources: [VA_ENG],
    notes: "Marks per unit as printed: essay 10, letter 10, precis 15, reading comprehension 10, translation 15, hints development 5, notification 20, grammar 15. General Tamil for Group 5A is a Tamil-script PDF and is not extracted.",
    topics: units([
      "Essay Writing (300 words)",
      "Letter Writing",
      "Precis Writing",
      "Reading Comprehension",
      "Translation (Tamil to English, English to Tamil)",
      "Hints Development",
      "Notification, Announcements and Circulars",
      "Grammar and Sentence Transformation",
    ]),
  },
  // ================================================================ CUET UG 2026
  {
    file: "r30-cuet",
    exam: "cuet-ug",
    code: "r30-cuet-general-test",
    name: "CUET UG · General Test (501)",
    level: "core",
    sources: [CUET("20251227140287889", "General Test, code 501", "10:50")],
    notes: "The official file lists topics only, without units.",
    topics: names(["General Knowledge and Current Affairs", "General Mental Ability and Numerical Ability", "Quantitative Reasoning (arithmetic, algebra, geometry, mensuration, statistics)", "Logical and Analytical Reasoning", "General Science and Environment Literacy"]),
  },
  {
    file: "r30-cuet",
    exam: "cuet-ug",
    code: "r30-cuet-english",
    name: "CUET UG · English Language (101)",
    level: "core",
    sources: [CUET("20251227980877010", "English, code 101", "10:51")],
    notes: "Passages are factual, narrative and literary, up to 300 words.",
    topics: names(["Reading Comprehension", "Verbal Ability"]),
  },
  {
    file: "r30-cuet",
    exam: "cuet-ug",
    code: "r30-cuet-physics",
    name: "CUET UG · Physics (322)",
    level: "core",
    sources: [CUET("202512271334142557", "Physics, code 322", "10:52")],
    topics: units(["Electrostatics", "Current Electricity", "Magnetic Effects of Current and Magnetism", "Electromagnetic Induction and Alternating Currents", "Electromagnetic Waves", "Optics", "Dual Nature of Matter and Radiation", "Atoms and Nuclei", "Electronic Devices"]),
  },
  {
    file: "r30-cuet",
    exam: "cuet-ug",
    code: "r30-cuet-chemistry",
    name: "CUET UG · Chemistry (306)",
    level: "core",
    sources: [CUET("20251227437950608", "Chemistry, code 306", "10:53")],
    topics: units(["Solutions", "Electrochemistry", "Chemical Kinetics", "d and f Block Elements", "Coordination Compounds", "Haloalkanes and Haloarenes", "Alcohols, Phenols and Ethers", "Aldehydes, Ketones and Carboxylic Acids", "Amines", "Biomolecules"]),
  },
  {
    file: "r30-cuet",
    exam: "cuet-ug",
    code: "r30-cuet-biology",
    name: "CUET UG · Biology (304)",
    level: "core",
    sources: [CUET("20251227553390532", "Biology, Biological Science, Biotechnology and Biochemistry, code 304", "10:54")],
    notes: "The official file numbers its units VI to X; there is no Unit I to V in the file.",
    topics: [
      ...chs(["Sexual Reproduction in Flowering Plants", "Human Reproduction", "Reproductive Health"], { part: "Unit VI Reproduction" }),
      ...chs(["Principles of Inheritance and Variation", "Molecular Basis of Inheritance", "Evolution"], { part: "Unit VII Genetics and Evolution" }),
      ...chs(["Human Health and Disease", "Microbes in Human Welfare"], { part: "Unit VIII Biology and Human Welfare" }),
      ...chs(["Biotechnology: Principles and Processes", "Biotechnology and its Applications"], { part: "Unit IX Biotechnology and its Applications" }),
      ...chs(["Organisms and Populations", "Ecosystem", "Biodiversity and Conservation"], { part: "Unit X Ecology and Environment" }),
    ],
  },
  {
    file: "r30-cuet",
    exam: "cuet-ug",
    code: "r30-cuet-mathematics",
    name: "CUET UG · Mathematics (319) Section A",
    level: "core",
    sources: [CUET("202512271521179041", "Mathematics and Applied Mathematics, code 319", "10:55")],
    topics: units(["Relations and Functions", "Algebra", "Calculus", "Vectors and Three-dimensional Geometry", "Linear Programming", "Probability"]),
  },
  {
    file: "r30-cuet",
    exam: "cuet-ug",
    code: "r30-cuet-applied-maths",
    name: "CUET UG · Mathematics (319) Section B2 Applied Mathematics",
    level: "core",
    sources: [CUET("202512271521179041", "Mathematics and Applied Mathematics, code 319", "10:55")],
    topics: units(["Numbers, Quantification and Numerical Applications", "Algebra", "Calculus", "Probability Distributions", "Time Based Data", "Inferential Statistics", "Financial Mathematics", "Linear Programming"]),
  },
  // ================================================================ UGC NET
  {
    file: "r30-ugc-net",
    exam: "ugc-net",
    code: "r30-ugc-net-paper1",
    name: "UGC NET · Paper 1 General Paper on Teaching and Research Aptitude",
    level: "core",
    sources: [UGC("00-Paper-I/Paper-I_English", "General Paper on Teaching and Research Aptitude, Paper I, code 00", "11:05")],
    topics: units(["Teaching Aptitude", "Research Aptitude", "Comprehension", "Communication", "Mathematical Reasoning and Aptitude", "Logical Reasoning", "Data Interpretation", "Information and Communication Technology (ICT)", "People, Development and Environment", "Higher Education System"]),
  },
  {
    file: "r30-ugc-net",
    exam: "ugc-net",
    code: "r30-ugc-net-commerce",
    name: "UGC NET · Paper 2 Commerce",
    level: "advanced",
    sources: [UGC("08/Commerce_English", "Commerce, subject code 08", "11:06")],
    topics: units(["Business Environment and International Business", "Accounting and Auditing", "Business Economics", "Business Finance", "Business Statistics and Research Methods", "Business Management and Human Resource Management", "Banking and Financial Institutions", "Marketing Management", "Legal Aspects of Business", "Income-tax and Corporate Tax Planning"]),
  },
  {
    file: "r30-ugc-net",
    exam: "ugc-net",
    code: "r30-ugc-net-computer-science",
    name: "UGC NET · Paper 2 Computer Science and Applications",
    level: "advanced",
    sources: [UGC("87/Computer%20Science%20and%20Applications_English%20Only", "Computer Science and Applications, subject code 87", "11:07")],
    topics: units(["Discrete Structures and Optimization", "Computer System Architecture", "Programming Languages and Computer Graphics", "Database Management Systems", "System Software and Operating System", "Software Engineering", "Data Structures and Algorithms", "Theory of Computation and Compilers", "Data Communication and Computer Networks", "Artificial Intelligence (AI)"]),
  },
  {
    file: "r30-ugc-net",
    exam: "ugc-net",
    code: "r30-ugc-net-education",
    name: "UGC NET · Paper 2 Education",
    level: "advanced",
    sources: [UGC("09/Education_English", "Education, subject code 09", "11:08")],
    topics: units(["Educational Studies", "History, Politics and Economics of Education", "Learner and Learning Process", "Teacher Education", "Curriculum Studies", "Research in Education", "Pedagogy, Andragogy and Assessment", "Technology in and for Education", "Educational Management, Administration and Leadership", "Inclusive Education"]),
  },
  {
    file: "r30-ugc-net",
    exam: "ugc-net",
    code: "r30-ugc-net-economics",
    name: "UGC NET · Paper 2 Economics",
    level: "advanced",
    sources: [UGC("01/Economics_English", "Economics, subject code 01", "11:09")],
    topics: units(["Micro Economics", "Macro Economics", "Statistics and Econometrics", "Mathematical Economics", "International Economics", "Public Economics", "Money and Banking", "Growth and Development Economics", "Environmental Economics and Demography", "Indian Economy"]),
  },
];

/** Extra exam tags for r29 subjects whose official text was compared with the Group 1 file (only title lines differ). */
export const EXTRA_TAGS = [
  { subject: "r29-tn-common-pre-gs", exams: ["tnpsc-group-1a", "tnpsc-group-1b", "tnpsc-group-1c"] },
  { subject: "r29-tn-common-pre-aptitude", exams: ["tnpsc-group-1a", "tnpsc-group-1b", "tnpsc-group-1c"] },
];
