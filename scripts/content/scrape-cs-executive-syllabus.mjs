#!/usr/bin/env node
// Builds content/syllabus/cs-executive-official.yaml: the CS Executive (ICSI) topic map, one topic per live chapter of the ICSI
// Syllabus 2022 (Executive Programme, Papers 1 to 7, as modified from the December 2025 examination).
//   node scripts/content/scrape-cs-executive-syllabus.mjs            (downloads the PDF if missing, writes the yaml)
//   node scripts/content/scrape-cs-executive-syllabus.mjs --check    (fails if the yaml on disk differs from a fresh build)
// Needs `pdftotext` (poppler) on the PATH. The PDF is saved in content/raw/cs-executive/ (git-ignored). One request, crawler name
// HeyMeyResearchBot/1.0. Topic ids, codes, names and subjects are NOT invented here: they are read from r29-cs-executive.yaml, so
// every topic is an existing id (nothing is added, moved or retired). This script adds the official text of each chapter
// (official_lines), the PDF page and the partial-deletion notes printed in the footnotes of the PDF.
import { createRequire } from "node:module";
import { execFileSync } from "node:child_process";
import { existsSync, mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { fileURLToPath } from "node:url";

const root = new URL("../../", import.meta.url);
const require = createRequire(new URL("content/package.json", root));
const { parse, stringify } = require("yaml");

const PDF_URL = "https://icsis3-console.icsi.edu:9002/icsi-prod/media/cms_uploads/icsi-new-syllabus-2022-9a82f048.pdf";
const RETRIEVED = "2026-12-16T16:51:38Z";
const rawDir = new URL("content/raw/cs-executive/", root);
const pdfPath = new URL("syllabus2022.pdf", rawDir);
const out = new URL("content/syllabus/cs-executive-official.yaml", root);

// Executive chapters per paper: [official chapter number, title as printed, live?]. Deleted chapters are listed only so that they
// bound the text of their neighbours. PDF pages of each paper (the viewer's page numbers, 1-based).
const PAPERS = [
  { sub: "r29-cs-exe-g1-p1", pages: [14, 16], end: /GROUP 1 COMPANY LAW/, numbered: true, ch: [
    [1, "Sources of Law"], [2, "Constitution of India"], [3, "Interpretation of Statutes"], [4, "Administrative Laws"], [5, "Law of Torts"],
    [6, "Law relating to Civil Procedure"], [7, "Laws relating to Crime and its Procedure"], [8, "Law relating to Evidence"],
    [9, "Law relating to Specific Relief", false], [10, "Law relating to Limitation"], [11, "Law relating to Arbitration, Mediation and Conciliation"],
    [12, "Indian Stamp Law", false], [13, "Law relating to Registration of Documents", false], [14, "Right to Information Law"],
    [15, "Law relating to Information Technology"], [16, "Contract Law"], [17, "Law relating to Sale of Goods", false], [18, "Law relating to Negotiable Instruments"] ] },
  { sub: "r29-cs-exe-g1-p2", pages: [17, 19], end: /GROUP 1 SETTING UP OF BUSINESS/, numbered: true, ch: [
    [1, "Introduction to Company Law"], [2, "Legal Status and Types of Registered Companies"], [3, "Memorandum and Articles of Association and its Alteration"],
    [4, "Shares and Share Capital-Concepts"], [5, "Members and Shareholders"], [6, "Debt Instruments-Concepts"], [7, "Charges"], [8, "Distribution of Profits"],
    [9, "Accounts and Auditors"], [10, "Compromise, Arrangement and Amalgamations-Concepts"], [11, "Dormant Company"],
    [12, "Inspection, Inquiry and Investigation", false], [13, "General Meetings"], [14, "Directors"], [15, "Board Composition and Powers of the Board"],
    [16, "Meetings of Board and its Committees"], [17, "Corporate Social Responsibility-Concepts", false], [18, "Annual Report-Concepts"],
    [19, "Key Managerial Personnel (KMP's) and their Remuneration"] ] },
  { sub: "r29-cs-exe-g1-p3", pages: [20, 22], end: /GROUP 1 CORPORATE ACCOUNTING/, numbered: true, ch: [
    [1, "Selection of Business Organization"], [2, "Corporate Entities - Companies"], [3, "Limited Liability Partnership"], [4, "Startups and its Registration"],
    [5, "Micro, Small and Medium Enterprises"], [6, "Conversion of Business Entities"], [7, "Non-Corporate Entities"], [8, "Financial Services Organization"],
    [9, "Business Collaborations"], [10, "Setting up of Branch Office/ Liaison Office/ Wholly owned Subsidiary by Foreign Company"],
    [11, "Setting up of Business outside India and Issue Relating Thereto"], [12, "Identifying laws applicable to various Industries and their initial compliances"],
    [13, "Various Initial Registrations and Licenses"], [14, "Constitution and Labour Laws"], [15, "Evaluation of Labour Legislation and need of Labour Code"],
    [16, "Law of Welfare & Working Condition"], [17, "Law of Industrial Relations"], [18, "Law of Wages"], [19, "Social Security Legislations"],
    [20, "Sexual Harassment of Women at Workplace (Prevention, Prohibition and Redressal) Act, 2013"] ] },
  { sub: "r29-cs-exe-g1-p4", pages: [22, 24], end: /GROUP 2 CAPITAL MARKET/, numbered: true, ch: [
    [1, "Introduction to Accounting"], [2, "Introduction to Corporate Accounting"], [3, "Accounting Standards (AS)"], [4, "Accounting for Share Capital"],
    [5, "Accounting for Debentures"], [6, "Related Aspects of Company Accounts"], [7, "Consolidation of Accounts"], [8, "Financial Statement Analysis"],
    [9, "Cash Flows"], [10, "Forecasting Financial Statements"], [11, "Introduction"], [12, "Time Value of Money"], [13, "Capital Budgeting"],
    [14, "Cost of Capital"], [15, "Capital Structure"], [16, "Dividend Decisions"], [17, "Working Capital Management"], [18, "Security Analysis"],
    [19, "Operational Approach to Financial Decision"] ] },
  { sub: "r29-cs-exe-g2-p5", pages: [25, 26], end: /GROUP 2 ECONOMIC, COMMERCIAL/, numbered: false, ch: [
    [1, "Basics of Capital Market"], [2, "Secondary Market in India"], [3, "Securities Contracts (Regulations) Act 1956"], [4, "Securities and Exchange Board of India"],
    [5, "Laws Governing to Depositories and Depository Participants"], [6, "Securities Market Intermediaries"],
    [7, "International Financial Services Centres Authority (IFSCA)"], [8, "Issue of Securities - Concepts"], [9, "Issue and Listing of Non-Convertible Securities"],
    [10, "Listing Obligations and Disclosure Requirements"], [11, "Acquisition of Shares and Takeovers - Concepts"], [12, "Prohibition of Insider Trading"],
    [13, "Prohibition of Fraudulent and Unfair Trade Practices Relating to Securities Market"], [14, "Delisting and Buyback of Securities - Concepts"],
    [15, "Mutual Funds"], [16, "Collective Investment Schemes"] ] },
  { sub: "r29-cs-exe-g2-p6", pages: [27, 29], end: /GROUP 2 TAX LAWS/, numbered: false, ch: [
    [1, "Law relating Foreign Exchange Management"], [2, "Foreign Direct Investments - Regulations & Policy"], [3, "Overseas Direct Investment"],
    [4, "External Commercial Borrowings (ECB)", false], [5, "Foreign Trade Policy & Procedure"], [6, "Law relating to Special Economic Zones"],
    [7, "Law relating to Foreign Contribution Regulation"], [8, "Prevention of Money Laundering"], [9, "Law relating to Fugitive Economic Offenders", false],
    [10, "Law relating to Benami Transactions & Prohibition", false], [11, "Competition Law"], [12, "Law relating to Consumer Protection"], [13, "Legal Metrology"],
    [14, "Real Estate Regulation and Development Law"], [15, "Law relating to Patents"], [16, "Law relating to Trade Marks"], [17, "Law relating to Copyright"],
    [18, "Law relating to Geographical Indications of Goods"], [19, "Law relating to Industrial Designs"] ] },
  { sub: "r29-cs-exe-g2-p7", pages: [29, 31], end: /PROFESSIONAL PROGRAMME/, numbered: true, ch: [
    [1, "Direct Tax at a Glance"], [2, "Basic Concept of Income Tax"], [3, "Incomes which do not form part of Total Income"], [4, "Income under the Head Salary"],
    [5, "Income under the Head House Property"], [6, "Profits and Gains from Business and Profession"], [7, "Capital Gains"], [8, "Income from Other Sources"],
    [9, "Clubbing provisions and Set Off and / or Carry Forward of Losses"], [10, "Deductions"],
    [11, "Computation of Total Income and Tax Liability of various entities"], [12, "Classification and Tax Incidence on Companies"], [13, "Procedural Compliance"],
    [14, "Concept of Indirect Taxes at a Glance"], [15, "Basics of Goods and Services Tax"], [16, "Levy and Collection of GST"], [17, "Time, Value & Place of Supply"],
    [18, "Input Tax Credit & Computation of GST Liability"], [19, "Procedural Compliance under GST"], [20, "Overview of Customs Act"] ] },
];

// Sub-headings printed inside a chapter without a bullet. They become their own line.
const SUBHEADS = ["Legal Status of Registered Companies:", "Types of Registered Companies:", "Types of Corporate Business Entities", "Drafting of Incorporation Documents", "Formation and Registration"];

// Partial deletions printed in the footnotes of the PDF (the chapter stays in the syllabus, these items are deleted from the Executive
// Programme). Copied from the footnotes; a reviewer should check each against the PDF.
const NOTES = {
  "r29-cs-exe-g1-p1:2": ['Footnote: only "Finance Bill and Other Bills; Parliamentary Standing Committees and their Role" are deleted from the Executive Programme (to be covered in the student\'s journal).'],
  "r29-cs-exe-g1-p1:11": ['Footnote: only "Power of High Court to make rules; Mediation rules made by Higher Courts" are deleted from the Executive Programme (covered in Professional elective 7.1).'],
  "r29-cs-exe-g1-p2:10": ['Footnote: only "Oppression and Mismanagement; Class Actions Suits" are deleted from the Executive Programme (covered in the Professional paper Drafting, Pleadings and Appearances).'],
  "r29-cs-exe-g1-p2:18": ['Footnote on deleted lesson 17: the topics "Policy; Activities and CSR Committee" are relocated into this lesson (Annual Report-Concepts); "CSR Expenditure; Ongoing Project; Impact Assessment" are deleted from the Executive Programme.'],
};

const esc = (s) => s.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
// nosemgrep: javascript.lang.security.audit.detect-non-literal-regexp.detect-non-literal-regexp -- offline script; titles come from constants in this repo and esc() escapes them
const titleRe = (t) => new RegExp(esc(t).replace(/'/g, ".").replace(/\s+/g, "\\s*").replace(/\\ /g, "\\s*"), "i");

function pageLines(p, numbered) {
  const txt = execFileSync("pdftotext", ["-layout", "-f", String(p), "-l", String(p), fileURLToPath(pdfPath), "-"], { encoding: "utf8" });
  const keep = [];
  for (const line of txt.replace(/\r/g, "").replace(/\f/g, "").split("\n")) {
    if (/^\s*[*#]\s*(This|Only)\b/i.test(line)) break; // footnotes sit at the bottom of the page
    if (/^\s*[*#]?\d{1,3}\s*$/.test(line) || /^[\s*#]*(\d{1,2}[\s*#]+)*\d{1,2}[\s*#]*$/.test(line)) continue; // page numbers and the number column
    if (/^\s*(S\.\s*(No\.)?|No\.|Detailed Contents|S\. No\.\s+Detailed Contents)\s*$/.test(line) || /^\s*S\.\s+Detailed Contents/.test(line) || /^\s*S\. No\.\s+Detailed Contents/.test(line)) continue;
    keep.push((numbered ? line : line.replace(/^\s{0,4}[*#]?\d{1,2}\s{3,}/, "")).replace(/�/g, "à"));
  }
  // A word split at the end of a line ("Importer-" / "Exporter") is one word.
  return keep.map((l) => l.trimEnd()).join("\n").replace(/(\S-)\n\s*(?=[A-Za-z])/g, "$1").replace(/\s+/g, " ");
}

function buildPaper(P) {
  const pages = [];
  for (let p = P.pages[0]; p <= P.pages[1]; p++) pages.push([p, pageLines(p, P.numbered)]);
  let text = pages.map(([, t]) => t).join(" ");
  const endAt = text.search(P.end);
  // The next paper's title can sit on the last page of this one; cut it.
  if (endAt >= 0) text = text.slice(0, endAt);
  const clean = (t) => t
    .replace(/(?:\d+\s+)?Part (?:I{1,3}) ?: .*?\(\d+ Marks\)/g, " ")
    .replace(/lSole/g, "l Sole").replace(/Dutiesl /g, "Duties l ").replace(/Billl /g, "Bill l ").replace(/Supplyl /g, "Supply l ");
  text = clean(text);
  if (process.env.CS_DEBUG === P.sub) console.error(text.slice(0, 1500));
  // nosemgrep: javascript.lang.security.audit.detect-non-literal-regexp.detect-non-literal-regexp -- offline script; titles come from constants in this repo and esc() escapes them
  const headRe = (n, title) => (P.numbered ? new RegExp(`[*#]?\\s*\\b${n}\\s+${titleRe(title).source}`, "ig") : new RegExp(titleRe(title).source, "ig"));
  let from = 0;
  let pgFrom = 0;
  const pos = P.ch.map(([n, title]) => {
    const re = headRe(n, title);
    re.lastIndex = from;
    const m = re.exec(text);
    if (!m) throw new Error(`${P.sub}: heading not found: ${n} ${title}`);
    from = m.index + m[0].length;
    let pg = null;
    for (let k = pgFrom; k < pages.length; k++) { if (headRe(n, title).test(clean(pages[k][1]))) { pg = pages[k][0]; pgFrom = k; break; } }
    if (pg === null) throw new Error(`${P.sub}: page not found for ${n} ${title}`);
    return { n, title, start: m.index, bodyFrom: m.index + m[0].length, page: pg };
  });
  const res = new Map();
  pos.forEach((h, i) => {
    const live = P.ch[i][2] !== false;
    if (!live) return;
    let body = text.slice(h.bodyFrom, i + 1 < pos.length ? pos[i + 1].start : text.length).trim();
    if (!P.numbered) body = body.replace(/(\s+[*#]?\d{1,2})+\s*$/, "");
    if (P.numbered) body = body.replace(/\s+[*#]?\d{1,2}\s*$/, (m) => (/\d/.test(m) && i + 1 < pos.length ? "" : m));
    body = body.replace(/^\s*:\s*/, "");
    const lines = [h.title];
    const parts = (" " + body).split(/\s+l\s+(?=\S)/).map((s) => s.trim()).filter(Boolean);
    for (const part of parts) {
      let rest = part;
      for (const sh of SUBHEADS) rest = rest.replace(new RegExp(`\\s*${esc(sh)}\\s*`, "g"), (m, off) => `\u0001${sh}\u0001`);
      for (const seg of rest.split("\u0001").map((s) => s.trim()).filter(Boolean)) lines.push(seg.replace(/\s+;/g, ";").replace(/^[:;]\s*/, ""));
    }
    res.set(h.n, { lines, page: h.page });
  });
  return res;
}

function build() {
  const r29 = parse(readFileSync(new URL("content/syllabus/r29-cs-executive.yaml", root), "utf8"));
  const subjects = r29.subjects.map((s) => {
    const P = PAPERS.find((p) => p.sub === s.code);
    if (!P) throw new Error(`no paper for ${s.code}`);
    const chapters = buildPaper(P);
    const liveNums = P.ch.filter((c) => c[2] !== false).map((c) => c[0]);
    if (liveNums.length !== s.topics.length) throw new Error(`${s.code}: ${liveNums.length} live chapters in the PDF vs ${s.topics.length} topics in r29`);
    const topics = s.topics.map((t, i) => {
      const n = liveNums[i];
      if (P.numbered) { const m = /\.c(\d+)-/.exec(t.code); if (!m || Number(m[1]) !== n) throw new Error(`${t.code} does not match PDF chapter ${n}`); }
      const c = chapters.get(n);
      const o = { id: t.id, code: t.code, name: t.name, level: t.level, official_chapter: n, source: `${PDF_URL}#page=${c.page}`, official_lines: c.lines };
      const note = NOTES[`${s.code}:${n}`];
      if (note) o.official_notes = note;
      return o;
    });
    return { code: s.code, name: s.name, exam: "cs-executive", level: s.level, source_url: PDF_URL,
      source_title: `ICSI Syllabus 2022, Executive Programme: ${s.name.replace(/^CS Executive · /, "")} (as modified from the December 2025 examination)`, retrieved_at: RETRIEVED, topics };
  });
  const doc = {
    exam: { code: "cs-executive", name: "CS Executive (ICSI)", official_syllabus_url: "https://www.icsi.edu/new-syllabus-2022", syllabus_pdf_url: PDF_URL,
      source_retrieved_at: "2026-12-16",
      pattern: { papers: 7, marks_per_paper: 100, groups: "Group 1: Papers 1 to 4. Group 2: Papers 5 to 7", level_of_knowledge: "Working Knowledge",
        part_marks: "P1 100; P2 60+40; P3 60+40; P4 60+40; P5 40+60; P6 60+40; P7 60+40", pre_exam_requirement: "A Pre-Examination Test must be completed before enrolling for and appearing in the Executive examination",
        currency_of_law: "Candidates are expected to know developments up to 31 May for the December session and up to 30 November of the previous year for the June session",
        not_in_the_syllabus: "Duration, question types, negative marking and the passing rule for the Executive Programme are not in the syllabus document; take them from the ICSI examination notice for the attempt" } },
    review_status: "in_review", subjects };
  const head = [
    "# cs-executive-official: CS Executive (ICSI) topic map, one topic per live chapter of the ICSI Syllabus 2022 Executive Programme (Papers 1 to 7), as modified from the December 2025 examination.",
    `# Source: ${PDF_URL} (linked from https://www.icsi.edu/new-syllabus-2022). Built by scripts/content/scrape-cs-executive-syllabus.mjs; details, retire list and open questions in README-cs-executive.md.`,
    "# Every topic is an existing topic id (the R29 ids, 040_r29_official_syllabus.sql) with its original code and name, so lamps, lessons and questions stay attached. No new topic was needed.",
    "# 'official_lines' is the printed chapter title followed by each bullet of the official text. 'official_notes' carries the printed footnotes that delete only part of a chapter. The older 'Module 1 / Module 2' scheme (Syllabus 2017) is not used.",
    "",
  ].join("\n");
  return head + stringify(doc, { lineWidth: 0 });
}

if (!existsSync(pdfPath) && !process.argv.includes("--check")) {
  mkdirSync(rawDir, { recursive: true });
  const r = await fetch(PDF_URL, { headers: { "User-Agent": "HeyMeyResearchBot/1.0" } });
  if (!r.ok) throw new Error(`download failed: HTTP ${r.status}`);
  writeFileSync(pdfPath, Buffer.from(await r.arrayBuffer()));
}
if (!existsSync(pdfPath)) {
  // The PDF is git-ignored. On a machine without it, --check cannot rebuild; it only confirms the yaml parses and has 122 topics.
  const d = parse(readFileSync(out, "utf8"));
  const n = d.subjects.reduce((a, s) => a + s.topics.length, 0);
  if (n !== 122) { console.error(`cs-executive-official.yaml has ${n} topics, expected 122`); process.exit(1); }
  console.log("checked yaml only (PDF not on disk): 122 topics");
} else {
  const body = build();
  if (process.argv.includes("--check")) {
    if (!existsSync(out) || readFileSync(out, "utf8") !== body) { console.error("stale: content/syllabus/cs-executive-official.yaml"); process.exit(1); }
    console.log("checked cs-executive-official.yaml against the PDF");
  } else { writeFileSync(out, body); console.log("wrote content/syllabus/cs-executive-official.yaml"); }
}
