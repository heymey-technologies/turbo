import type { Metadata } from "next";
import Link from "next/link";
import { notFound, redirect } from "next/navigation";
import { StallShell } from "../../../components/stall/Shell";
import { CATEGORIES, EXAMS, examByCode, isLaterExam } from "../../../lib/exams";

export function generateStaticParams() {
  return EXAMS.map((e) => ({ code: e.code }));
}

export async function generateMetadata({ params }: { params: Promise<{ code: string }> }): Promise<Metadata> {
  const exam = examByCode((await params).code);
  if (!exam) return {};
  const title = `${exam.name} preparation | HeyMey`;
  const description = `Prepare for ${exam.name} (${exam.conductingBody}): the official syllabus as a study map, daily practice, mock tests and a study planner on HeyMey. Free to start.`;
  return {
    title,
    description,
    alternates: { canonical: `/exams/${exam.code}` },
    twitter: { card: "summary_large_image", title, description },
    openGraph: { title, description, url: `https://heymey.app/exams/${exam.code}`, siteName: "HeyMey", locale: "en_IN", type: "website" },
  };
}

export default async function ExamPage({ params }: { params: Promise<{ code: string }> }) {
  const { code } = await params;
  const exam = examByCode(code);
  if (!exam) {
    if (isLaterExam(code)) redirect("/exams");
    notFound();
  }
  const category = CATEGORIES.find((c) => c.key === exam.category);
  const p = exam.pattern;
  // Structured data: what the page is about. No ratings, reviews or counts (nothing invented).
  const jsonLd = {
    "@context": "https://schema.org",
    "@type": "Course",
    name: `${exam.name} preparation`,
    description: exam.description,
    provider: { "@type": "Organization", name: "HeyMey Technologies", sameAs: "https://heymey.app" },
    isAccessibleForFree: true,
    inLanguage: "en-IN",
  };
  const breadcrumb = {
    "@context": "https://schema.org",
    "@type": "BreadcrumbList",
    itemListElement: [
      { "@type": "ListItem", position: 1, name: "HeyMey", item: "https://heymey.app/" },
      { "@type": "ListItem", position: 2, name: "Exams", item: "https://heymey.app/exams" },
      { "@type": "ListItem", position: 3, name: exam.name, item: `https://heymey.app/exams/${exam.code}` },
    ],
  };
  // Related exams: same conducting body first, then the same category. Links only, nothing invented.
  const sameBody = EXAMS.filter((e) => e.code !== exam.code && e.conductingBody === exam.conductingBody);
  const sameCategory = EXAMS.filter((e) => e.code !== exam.code && e.category === exam.category && e.conductingBody !== exam.conductingBody);
  const related = [...sameBody, ...sameCategory].slice(0, 6);
  const secondsPerQuestion = p && p.questions > 0 ? Math.round((p.minutes * 60) / p.questions) : null;
  const site = exam.officialUrl.replace(/^https?:\/\//, "").replace(/\/$/, "");
  return (
    <StallShell>
      <script type="application/ld+json" dangerouslySetInnerHTML={{ __html: JSON.stringify([jsonLd, breadcrumb]) }} />
      <p>
        <Link href="/exams">All exams</Link>
        {category ? <> · {category.label}</> : null}
      </p>
      <h1>{exam.name} preparation</h1>
      <p>{exam.description}</p>
      <p>
        Conducted by <b>{exam.conductingBody}</b>. Official website:{" "}
        <a href={exam.officialUrl} rel="noopener nofollow" target="_blank">
          {exam.officialUrl.replace(/^https?:\/\//, "").replace(/\/$/, "")}
        </a>
        . Always confirm dates and eligibility in the official notification.
      </p>
      {p ? (
        <p>
          Exam pattern (as last checked): {p.questions} questions in {p.minutes} minutes,{" "}
          {p.mode === "cbt" ? "computer-based" : "OMR sheet"}, {p.negative ? "with" : "no"} negative marking.
        </p>
      ) : null}

      <h2>How to prepare for {exam.name}</h2>
      <ol>
        <li>
          Read the official notification on {site} first. It sets the dates, age limits, qualification and the syllabus
          you will be tested on.
        </li>
        <li>
          Turn the syllabus into a list of topics you can tick off. On HeyMey every topic is a lamp, so you can see what
          you have covered and what is still dark.
        </li>
        {p ? (
          <li>
            Practise against the clock. The pattern on record is {p.questions} questions in {p.minutes} minutes, about{" "}
            {secondsPerQuestion} seconds a question{p.negative ? ", and wrong answers lose marks, so skip a question you cannot narrow down" : ""}.
          </li>
        ) : (
          <li>
            Practise in short daily sets, then move to full timed mocks once you have covered most of the syllabus. Check
            the official notification for the real marking scheme.
          </li>
        )}
        <li>Revise on a schedule. A lamp that has not been revisited dims, which tells you what to look at today.</li>
      </ol>

      <h2>What HeyMey gives you for {exam.name}</h2>
      <ul>
        <li>
          <b>Study map:</b> every topic of the official syllabus is a lamp. Learn it and it lights; revise it and it
          stays bright.
        </li>
        <li>
          <b>Practice and mock tests:</b> daily questions and timed mocks, with a readiness meter that shows how its
          number is worked out.
        </li>
        <li>
          <b>Study planner and focus timer:</b> a plan around your exam date, and a timer that can block distracting
          apps on Android.
        </li>
        <li>
          <b>Study mates:</b> learners preparing for the same exam, doubts and answers, groups and weekly study-hour
          boards.
        </li>
        <li>
          <b>Exam alerts:</b> official notifications, admit cards and results, checked by a person before they reach
          you.
        </li>
      </ul>
      {exam.fullCourse ? (
        <p>
          <b>Full course available:</b> lessons, official past papers and mock tests are ready for this exam.
        </p>
      ) : (
        <p>
          <b>Being built:</b> you can start today with the syllabus map and practice. Lessons are added as our team
          writes and checks them against official sources.
        </p>
      )}
      {exam.audience === "minor" ? (
        <p>
          HeyMey accounts are for learners aged 18 and over for now. Students under 18 can join the waitlist; we will
          open accounts with a parent&apos;s consent.
        </p>
      ) : null}
      <p>
        <Link href={`/?src=exam-${exam.code}`}>
          <b>Start free</b>
        </Link>{" "}
        on Android or in your browser.
      </p>
      {related.length ? (
        <>
          <h2>Other exams</h2>
          <ul>
            {related.map((e) => (
              <li key={e.code}>
                <Link href={`/exams/${e.code}`}>{e.name}</Link>
              </li>
            ))}
          </ul>
          <p>
            <Link href="/exams">See all exams</Link>
          </p>
        </>
      ) : null}
    </StallShell>
  );
}
