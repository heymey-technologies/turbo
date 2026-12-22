// Shared helpers for the R29 official-syllabus build (scripts/content/build-syllabus-r29.mjs).
// Pure functions only. Topic ids are the same stable UUIDv7-shaped hash the earlier generator uses
// (tools/gen-syllabi-v2.mjs topicId), derived from the topic code, so re-running never changes an id.
import { createHash } from "node:crypto";

export function topicId(code) {
  const h = createHash("sha256").update(`heymey-topic:${code}`).digest("hex");
  return `${h.slice(0, 8)}-${h.slice(8, 12)}-7${h.slice(13, 16)}-8${h.slice(17, 20)}-${h.slice(20, 32)}`;
}

export const slug = (s) =>
  s
    .toLowerCase()
    .replace(/&/g, " and ")
    .replace(/[^a-z0-9]+/g, "-")
    .replace(/^-|-$/g, "")
    .slice(0, 52)
    .replace(/-$/, "");

/** Numbered entries: chs(["A","B"], {label:"Chapter", start:1, part:"Part I"}). */
export function chs(titles, { label = "Chapter", start = 1, part } = {}) {
  return titles.map((t, i) => ({ label: `${label} ${start + i}`, key: `${label[0].toLowerCase()}${String(start + i).padStart(2, "0")}`, t, part }));
}

/** Entries with explicit official numbers (when an official lesson number is skipped). */
export function chn(pairs, { label = "Chapter", part } = {}) {
  return pairs.map(([n, t]) => ({ label: `${label} ${n}`, key: `${label[0].toLowerCase()}${String(n).padStart(2, "0")}`, t, part }));
}

/** Unnumbered entries. */
export function names(titles, { part } = {}) {
  return titles.map((t) => ({ label: null, key: null, t, part }));
}

/** Roman-numbered units: units(["General Science", ...]) -> "Unit I · General Science". */
const ROMAN = ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X"];
export function units(titles, { part } = {}) {
  return titles.map((t, i) => ({ label: `Unit ${ROMAN[i]}`, key: `u${String(i + 1).padStart(2, "0")}`, t, part }));
}

export function topicName(e) {
  return [e.part, e.label, e.t].filter(Boolean).join(" · ");
}

export function topicCode(subjectCode, e) {
  return `${subjectCode}.${e.key ? `${e.key}-` : ""}${slug(e.t)}`;
}
