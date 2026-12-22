import type { MetadataRoute } from "next";
import { EXAMS } from "../lib/exams";

const pages: { path: string; priority: number; changeFrequency: "weekly" | "monthly" }[] = [
  { path: "", priority: 1, changeFrequency: "weekly" },
  { path: "/try", priority: 0.9, changeFrequency: "weekly" },
  { path: "/exams", priority: 0.9, changeFrequency: "weekly" },
  ...EXAMS.map((e) => ({ path: `/exams/${e.code}`, priority: 0.8, changeFrequency: "weekly" as const })),
  { path: "/rules", priority: 0.4, changeFrequency: "monthly" },
  { path: "/privacy", priority: 0.3, changeFrequency: "monthly" },
  { path: "/terms", priority: 0.3, changeFrequency: "monthly" },
  { path: "/refunds", priority: 0.3, changeFrequency: "monthly" },
  { path: "/delete-account", priority: 0.3, changeFrequency: "monthly" },
  { path: "/community-guidelines", priority: 0.3, changeFrequency: "monthly" },
  { path: "/contact", priority: 0.3, changeFrequency: "monthly" },
  { path: "/bot", priority: 0.2, changeFrequency: "monthly" },
];

export default function sitemap(): MetadataRoute.Sitemap {
  return pages.map((p) => ({
    url: `https://heymey.app${p.path}`,
    lastModified: new Date(),
    changeFrequency: p.changeFrequency,
    priority: p.priority,
  }));
}
