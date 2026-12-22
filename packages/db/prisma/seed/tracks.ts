// Exam catalogue (founder decision 2026-12-02, narrowing D-2026-11-30-01): the exams HeyMey covers, by category.
// Only facts that are easy to check are stored here: the exam's name, who conducts it, its official website, and
// whether most learners are under 18. Exam patterns are filled ONLY where they are stable and well known; everything
// else is null until Ops copies it from the current official notification in Desk (Tracks). No eligibility rules
// here: those are entered per notification and human-checked. Idempotent upserts by code. Safe for production:
// existing TNPSC rows keep their pattern and status; this seeder never touches eligibility rules or content.
import type { PrismaClient } from "@heymey/db";

type Category = "school" | "entrance" | "university" | "government" | "professional" | "others";

interface Track {
  code: string;
  name: string;
  category: Category;
  conductingBody: string;
  level: "state" | "central";
  minQualification: "sslc" | "hsc" | "iti" | "diploma" | "degree" | "pg";
  audience: "adult" | "minor";
  officialUrl: string;
  description: string;
  pattern?: { mode: "omr" | "cbt"; questions: number; minutes: number; negative: boolean };
}

const VERIFY = "Exam details on HeyMey are being checked against the official notification; always confirm on the official website.";

export const TRACKS: Track[] = [
  // ---------------------------------------------------------------- government: UPSC, SSC, banking, railways
  { code: "upsc-cse", name: "UPSC Civil Services (CSE, including CSAT)", category: "government", conductingBody: "UPSC", level: "central", minQualification: "degree", audience: "adult", officialUrl: "https://upsc.gov.in/", description: "Civil Services Examination: Prelims (General Studies and CSAT), Mains and Personality Test.", pattern: { mode: "omr", questions: 100, minutes: 120, negative: true } },
  { code: "ssc-cgl", name: "SSC CGL", category: "government", conductingBody: "SSC", level: "central", minQualification: "degree", audience: "adult", officialUrl: "https://ssc.gov.in/", description: "Combined Graduate Level exam for central government Group B and C posts.", pattern: { mode: "cbt", questions: 100, minutes: 60, negative: true } },
  { code: "ssc-gd", name: "SSC GD Constable", category: "government", conductingBody: "SSC", level: "central", minQualification: "sslc", audience: "adult", officialUrl: "https://ssc.gov.in/", description: "Constable (General Duty) in the central armed police forces." },
  { code: "ibps-po", name: "Banking: IBPS PO", category: "government", conductingBody: "IBPS", level: "central", minQualification: "degree", audience: "adult", officialUrl: "https://www.ibps.in/", description: "Probationary Officers in public sector banks.", pattern: { mode: "cbt", questions: 100, minutes: 60, negative: true } },
  { code: "ibps-clerk", name: "Banking: IBPS Clerk", category: "government", conductingBody: "IBPS", level: "central", minQualification: "degree", audience: "adult", officialUrl: "https://www.ibps.in/", description: "Clerical cadre in public sector banks." },
  { code: "sbi-po", name: "Banking: SBI PO", category: "government", conductingBody: "SBI", level: "central", minQualification: "degree", audience: "adult", officialUrl: "https://sbi.co.in/web/careers", description: "Probationary Officers at State Bank of India." },
  { code: "sbi-clerk", name: "Banking: SBI Clerk (Junior Associate)", category: "government", conductingBody: "SBI", level: "central", minQualification: "degree", audience: "adult", officialUrl: "https://sbi.co.in/web/careers", description: "Junior Associates (Customer Support and Sales) at State Bank of India." },
  { code: "rbi-grade-b", name: "Banking: RBI Grade B", category: "government", conductingBody: "RBI", level: "central", minQualification: "degree", audience: "adult", officialUrl: "https://opportunities.rbi.org.in/", description: "Grade B officers at the Reserve Bank of India." },
  { code: "rbi-assistant", name: "Banking: RBI Assistant", category: "government", conductingBody: "RBI", level: "central", minQualification: "degree", audience: "adult", officialUrl: "https://opportunities.rbi.org.in/", description: "Assistants at the Reserve Bank of India." },
  { code: "rrb-ntpc", name: "Railway: RRB NTPC", category: "government", conductingBody: "RRB", level: "central", minQualification: "hsc", audience: "adult", officialUrl: "https://indianrailways.gov.in/", description: "Non-Technical Popular Categories in Indian Railways." },
  { code: "rrb-group-d", name: "Railway: RRB Group D", category: "government", conductingBody: "RRB", level: "central", minQualification: "sslc", audience: "adult", officialUrl: "https://indianrailways.gov.in/", description: "Level 1 posts in Indian Railways." },
  { code: "rrb-alp", name: "Railway: RRB ALP", category: "government", conductingBody: "RRB", level: "central", minQualification: "iti", audience: "adult", officialUrl: "https://indianrailways.gov.in/", description: "Assistant Loco Pilot posts in Indian Railways." },

  // ---------------------------------------------------------------- government: Tamil Nadu (Group 4, 2 and 2A come from FIRST in tools/gen-tracks-sql.mts)
  { code: "tnpsc-group-1", name: "TNPSC Group 1", category: "government", conductingBody: "TNPSC", level: "state", minQualification: "degree", audience: "adult", officialUrl: "https://www.tnpsc.gov.in/", description: "Combined Civil Services Examination - I for Tamil Nadu's senior posts." },
  { code: "tnpsc-group-3", name: "TNPSC Group 3", category: "government", conductingBody: "TNPSC", level: "state", minQualification: "sslc", audience: "adult", officialUrl: "https://www.tnpsc.gov.in/", description: "Combined Civil Services Examination - III (Group 3 services)." },
  { code: "tnpsc-group-1a", name: "TNPSC Group 1A", category: "government", conductingBody: "TNPSC", level: "state", minQualification: "degree", audience: "adult", officialUrl: "https://www.tnpsc.gov.in/", description: "Combined Civil Services Examination - IA: Assistant Conservator of Forests." },
  { code: "tnpsc-group-1b", name: "TNPSC Group 1B", category: "government", conductingBody: "TNPSC", level: "state", minQualification: "degree", audience: "adult", officialUrl: "https://www.tnpsc.gov.in/", description: "Combined Civil Services Examination - IB: Assistant Commissioner, Hindu Religious and Charitable Endowments." },
  { code: "tnpsc-group-1c", name: "TNPSC Group 1C", category: "government", conductingBody: "TNPSC", level: "state", minQualification: "degree", audience: "adult", officialUrl: "https://www.tnpsc.gov.in/", description: "Combined Civil Services Examination - IC: District Educational Officer." },
  { code: "tnpsc-group-5a", name: "TNPSC Group 5A", category: "government", conductingBody: "TNPSC", level: "state", minQualification: "degree", audience: "adult", officialUrl: "https://www.tnpsc.gov.in/", description: "Combined Civil Services Examination - V-A for posts in the Tamil Nadu Secretariat." },
  { code: "tnpsc-group-7", name: "TNPSC Group 7", category: "government", conductingBody: "TNPSC", level: "state", minQualification: "degree", audience: "adult", officialUrl: "https://www.tnpsc.gov.in/", description: "Combined Civil Services Examination - VII for Executive Officer posts in the Hindu Religious and Charitable Endowments Department." },
  { code: "tnpsc-group-8", name: "TNPSC Group 8", category: "government", conductingBody: "TNPSC", level: "state", minQualification: "degree", audience: "adult", officialUrl: "https://www.tnpsc.gov.in/", description: "Combined Civil Services Examination - VIII for Executive Officer posts in the Hindu Religious and Charitable Endowments Department." },
  { code: "tnpsc-ctse", name: "TNPSC Combined Technical Services", category: "government", conductingBody: "TNPSC", level: "state", minQualification: "diploma", audience: "adult", officialUrl: "https://www.tnpsc.gov.in/", description: "Combined Technical Services Examination for degree, diploma and ITI level technical posts." },

  // ---------------------------------------------------------------- government: other state PSC civil services
  { code: "kpsc-kas", name: "Karnataka PSC (KAS)", category: "government", conductingBody: "KPSC", level: "state", minQualification: "degree", audience: "adult", officialUrl: "https://kpsc.kar.nic.in/", description: "Karnataka Administrative Service and other Gazetted Probationers." },
  { code: "kerala-psc-kas", name: "Kerala PSC (KAS)", category: "government", conductingBody: "Kerala PSC", level: "state", minQualification: "degree", audience: "adult", officialUrl: "https://www.keralapsc.gov.in/", description: "Kerala Administrative Service." },
  { code: "appsc-group-1", name: "APPSC Group 1", category: "government", conductingBody: "APPSC", level: "state", minQualification: "degree", audience: "adult", officialUrl: "https://psc.ap.gov.in/", description: "Andhra Pradesh Group 1 services." },
  { code: "tgpsc-group-1", name: "TGPSC Group 1", category: "government", conductingBody: "TGPSC", level: "state", minQualification: "degree", audience: "adult", officialUrl: "https://www.tspsc.gov.in/", description: "Telangana Group 1 services." },
  { code: "mpsc-rajyaseva", name: "MPSC Rajyaseva", category: "government", conductingBody: "MPSC", level: "state", minQualification: "degree", audience: "adult", officialUrl: "https://mpsc.gov.in/", description: "Maharashtra State Services (Rajyaseva)." },
  { code: "uppsc-pcs", name: "UPPSC PCS", category: "government", conductingBody: "UPPSC", level: "state", minQualification: "degree", audience: "adult", officialUrl: "https://uppsc.up.nic.in/", description: "Uttar Pradesh Combined State / Upper Subordinate Services." },
  { code: "bpsc-cce", name: "BPSC Combined Competitive Exam", category: "government", conductingBody: "BPSC", level: "state", minQualification: "degree", audience: "adult", officialUrl: "https://www.bpsc.bih.nic.in/", description: "Bihar Combined Competitive Examination." },
  { code: "rpsc-ras", name: "RPSC RAS", category: "government", conductingBody: "RPSC", level: "state", minQualification: "degree", audience: "adult", officialUrl: "https://rpsc.rajasthan.gov.in/", description: "Rajasthan State and Subordinate Services." },
  { code: "wbpsc-wbcs", name: "WBPSC WBCS", category: "government", conductingBody: "WBPSC", level: "state", minQualification: "degree", audience: "adult", officialUrl: "https://psc.wb.gov.in/", description: "West Bengal Civil Service (Executive) and other services." },
  { code: "mppsc-sse", name: "MPPSC State Service Exam", category: "government", conductingBody: "MPPSC", level: "state", minQualification: "degree", audience: "adult", officialUrl: "https://mppsc.mp.gov.in/", description: "Madhya Pradesh State Service Examination." },

  // ---------------------------------------------------------------- government: defence officers, teaching, judiciary
  { code: "cds", name: "CDS (Combined Defence Services)", category: "government", conductingBody: "UPSC", level: "central", minQualification: "degree", audience: "adult", officialUrl: "https://upsc.gov.in/", description: "Combined Defence Services Examination for the IMA, INA, AFA and OTA." },
  { code: "afcat", name: "AFCAT", category: "government", conductingBody: "Indian Air Force", level: "central", minQualification: "degree", audience: "adult", officialUrl: "https://afcat.cdac.in/", description: "Air Force Common Admission Test for flying and ground duty branches." },
  { code: "nda", name: "NDA (National Defence Academy)", category: "government", conductingBody: "UPSC", level: "central", minQualification: "hsc", audience: "minor", officialUrl: "https://upsc.gov.in/", description: "National Defence Academy and Naval Academy entrance." },
  { code: "ctet", name: "CTET", category: "government", conductingBody: "CBSE", level: "central", minQualification: "hsc", audience: "adult", officialUrl: "https://ctet.nic.in/", description: "Central Teacher Eligibility Test, Paper I (classes 1 to 5) and Paper II (classes 6 to 8).", pattern: { mode: "omr", questions: 150, minutes: 150, negative: false } },
  { code: "tn-tet", name: "TN TET", category: "government", conductingBody: "TN TRB", level: "state", minQualification: "hsc", audience: "adult", officialUrl: "https://www.trb.tn.gov.in/", description: "Tamil Nadu Teacher Eligibility Test, Paper I and Paper II." },
  { code: "tn-trb-pg", name: "TN TRB PG Assistant", category: "government", conductingBody: "TN TRB", level: "state", minQualification: "pg", audience: "adult", officialUrl: "https://www.trb.tn.gov.in/", description: "Post Graduate Assistants in Tamil Nadu government schools." },
  { code: "tn-trb-bt", name: "TN TRB BT Assistant", category: "government", conductingBody: "TN TRB", level: "state", minQualification: "degree", audience: "adult", officialUrl: "https://www.trb.tn.gov.in/", description: "Graduate (BT) Assistants in Tamil Nadu government schools." },
  { code: "tn-trb-poly", name: "TN TRB Polytechnic Lecturer", category: "government", conductingBody: "TN TRB", level: "state", minQualification: "degree", audience: "adult", officialUrl: "https://www.trb.tn.gov.in/", description: "Lecturers in Tamil Nadu government polytechnic colleges." },
  { code: "judicial-services", name: "Judicial Services (PCS-J)", category: "government", conductingBody: "State High Courts / PSCs", level: "state", minQualification: "degree", audience: "adult", officialUrl: "https://ecourts.gov.in/", description: "Civil Judge (Junior Division) exams conducted by states." },

  // ---------------------------------------------------------------- professional (each ICAI / ICSI / ICMAI level is its own track)
  { code: "ca-foundation", name: "CA Foundation", category: "professional", conductingBody: "ICAI", level: "central", minQualification: "hsc", audience: "adult", officialUrl: "https://www.icai.org/", description: "The entry level of Chartered Accountancy: accounting, business laws, quantitative aptitude and business economics." },
  { code: "ca-inter", name: "CA Intermediate", category: "professional", conductingBody: "ICAI", level: "central", minQualification: "hsc", audience: "adult", officialUrl: "https://www.icai.org/", description: "The second level of Chartered Accountancy, in two groups of three papers." },
  { code: "ca-final", name: "CA Final", category: "professional", conductingBody: "ICAI", level: "central", minQualification: "degree", audience: "adult", officialUrl: "https://www.icai.org/", description: "The last level of Chartered Accountancy, in two groups of papers." },
  { code: "cs-foundation", name: "CS Foundation (CSEET)", category: "professional", conductingBody: "ICSI", level: "central", minQualification: "hsc", audience: "adult", officialUrl: "https://www.icsi.edu/", description: "The Company Secretary Executive Entrance Test, the entry level of the CS course." },
  { code: "cs-executive", name: "CS Executive", category: "professional", conductingBody: "ICSI", level: "central", minQualification: "hsc", audience: "adult", officialUrl: "https://www.icsi.edu/", description: "The Executive programme of the Company Secretary course, in two modules." },
  { code: "cs-professional", name: "CS Professional", category: "professional", conductingBody: "ICSI", level: "central", minQualification: "degree", audience: "adult", officialUrl: "https://www.icsi.edu/", description: "The Professional programme of the Company Secretary course, in three modules." },
  { code: "cma-foundation", name: "CMA Foundation", category: "professional", conductingBody: "ICMAI", level: "central", minQualification: "hsc", audience: "adult", officialUrl: "https://icmai.in/", description: "The entry level of Cost and Management Accountancy, in four papers." },
  { code: "cma-inter", name: "CMA Intermediate", category: "professional", conductingBody: "ICMAI", level: "central", minQualification: "hsc", audience: "adult", officialUrl: "https://icmai.in/", description: "The second level of Cost and Management Accountancy, in two groups of four papers." },
  { code: "cma-final", name: "CMA Final", category: "professional", conductingBody: "ICMAI", level: "central", minQualification: "degree", audience: "adult", officialUrl: "https://icmai.in/", description: "The last level of Cost and Management Accountancy, in two groups of four papers." },
  { code: "ugc-net", name: "UGC NET", category: "professional", conductingBody: "NTA", level: "central", minQualification: "pg", audience: "adult", officialUrl: "https://ugcnet.nta.ac.in/", description: "Eligibility for Assistant Professor and Junior Research Fellowship: Paper 1 and your subject paper." },
  { code: "csir-net", name: "CSIR NET (JRF)", category: "professional", conductingBody: "NTA", level: "central", minQualification: "pg", audience: "adult", officialUrl: "https://csirnet.nta.ac.in/", description: "Joint CSIR-UGC test for Junior Research Fellowship and Assistant Professor in the sciences." },
];

/**
 * Tracks taken out of the learner catalogue (founder decision 2026-12-02: the catalogue is the list above plus FIRST).
 * Rows, syllabus tags and learner data stay; the seeders set status "archived", which hides them from the exam picker
 * and every published-only query. Never delete these codes: learners and content may still reference them.
 */
export const RETIRED: string[] = [
  "school-primary", "school-middle", "school-board-10", "school-12-science", "school-12-commerce", "school-12-arts",
  "jee", "neet-ug", "jee-repeater", "neet-repeater", "cuet-ug", "clat",
  "ug-college", "pg-masters", "gate", "cat", "placements",
  "ca", "cs", "cma", "acca", "neet-pg", "ielts", "language-learning", "self-study",
];

/** Category and order for exams that already exist (TNPSC and SSC from the first catalogue). Pattern untouched. */
const EXISTING: Record<string, { category: Category; audience: "adult" | "minor" }> = {
  "tnpsc-group-4": { category: "government", audience: "adult" },
  "tnpsc-group-2": { category: "government", audience: "adult" },
  "tnpsc-group-2a": { category: "government", audience: "adult" },
  "ssc-chsl": { category: "government", audience: "adult" },
  "ssc-mts": { category: "government", audience: "adult" },
};

export const seeder = {
  name: "tracks",
  async run(prisma: PrismaClient): Promise<string> {
    let created = 0;
    let updated = 0;
    for (const [i, t] of TRACKS.entries()) {
      const meta = {
        name: t.name,
        category: t.category,
        audience: t.audience,
        sortOrder: i + 1,
        conductingBody: t.conductingBody,
        level: t.level,
        minQualification: t.minQualification,
        officialUrl: t.officialUrl,
      };
      const existing = await prisma.exam.findUnique({ where: { code: t.code }, select: { id: true } });
      if (existing) {
        // Only the catalogue fields: a pattern or status Ops already checked is never overwritten.
        await prisma.exam.update({ where: { code: t.code }, data: meta });
        updated++;
        continue;
      }
      await prisma.exam.create({
        data: {
          code: t.code,
          ...meta,
          fullPrep: false,
          description: `${t.description} ${VERIFY}`,
          stages: [],
          patternMode: t.pattern?.mode ?? "cbt",
          patternQuestions: t.pattern?.questions ?? null,
          patternMinutes: t.pattern?.minutes ?? null,
          negativeMarking: t.pattern?.negative ?? false,
          notificationUrl: null,
          status: "published",
          sourceUrl: t.officialUrl,
        },
      });
      created++;
    }
    for (const [code, m] of Object.entries(EXISTING)) {
      await prisma.exam.updateMany({ where: { code }, data: m });
    }
    // Retired tracks leave the catalogue but keep their rows and learner data.
    const retired = await prisma.exam.updateMany({ where: { code: { in: RETIRED } }, data: { status: "archived" } });
    return `${created} exams added, ${updated} updated (catalogue fields only), ${retired.count} archived`;
  },
};
