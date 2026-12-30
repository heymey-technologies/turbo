import type { Metadata } from "next";
import Link from "next/link";
import { StallShell } from "../../components/stall/Shell";
import { CATEGORIES, EXAMS } from "../../lib/exams";

export const metadata: Metadata = {
  title: "Exams you can prepare for on HeyMey",
  description: "TNPSC Groups 1, 2, 2A and 4, TN TET, TN TRB, SSC CGL, RRB NTPC, UPSC CSE and UGC NET. Pick one to see its official website and what HeyMey gives you for it.",
  alternates: { canonical: "/exams" },
  openGraph: { title: "Exams you can prepare for on HeyMey", url: "https://heymey.app/exams", siteName: "HeyMey", locale: "en_IN", type: "website" },
};

const jsonLd = [
  {
    "@context": "https://schema.org",
    "@type": "ItemList",
    name: "Exams on HeyMey",
    itemListElement: EXAMS.map((e, i) => ({ "@type": "ListItem", position: i + 1, name: e.name, url: `https://heymey.app/exams/${e.code}` })),
  },
  {
    "@context": "https://schema.org",
    "@type": "BreadcrumbList",
    itemListElement: [
      { "@type": "ListItem", position: 1, name: "HeyMey", item: "https://heymey.app/" },
      { "@type": "ListItem", position: 2, name: "Exams", item: "https://heymey.app/exams" },
    ],
  },
];

export default function ExamsPage() {
  return (
    <StallShell>
      <script type="application/ld+json" dangerouslySetInnerHTML={{ __html: JSON.stringify(jsonLd) }} />
      <h1>Pick your exam</h1>
      <p>
        HeyMey turns each exam&apos;s official syllabus into a study map that lights up as you learn. Choose your exam
        to see what HeyMey gives you for it. We are finishing these exams first and will add more later.
      </p>
      {CATEGORIES.map((c) => {
        const list = EXAMS.filter((e) => e.category === c.key);
        if (!list.length) return null;
        return (
          <section key={c.key} aria-labelledby={`cat-${c.key}`}>
            <h2 id={`cat-${c.key}`}>{c.label}</h2>
            <p>{c.blurb}</p>
            <ul>
              {list.map((e) => (
                <li key={e.code}>
                  <Link href={`/exams/${e.code}`}>{e.name}</Link> <span>· {e.conductingBody}</span>
                </li>
              ))}
            </ul>
          </section>
        );
      })}
    </StallShell>
  );
}
