/**
 * Deterministic clean-up of question text: stray markup (#, *, **, ##, backslashes, underscores), page headers and
 * footers, numbering residue and broken line breaks. Pure and idempotent, so it is safe on every read: rows saved
 * before the clean-up existed look clean too. Maths ($...$ and backslash commands) and every Indian script pass through.
 * Twin of services/papers/app/textclean.py; both are tested with the same cases.
 */

const W = "\\p{L}\\p{N}\\p{M}_";
const MATH = /\$[^$\n]+\$/g;
const HEADING = new RegExp(`^[ \\t]*#{1,6}(?![${W}#])[ \\t]*`, "gmu");
const HASH_STAR = /#+\*+|\*+#+/g;
const LONE_HASH = new RegExp(`(?<![${W}#])#+(?=\\s|$|\\*)`, "gu");
const BOLD = /\*\*([\s\S]+?)\*\*/g;
const ITALIC = new RegExp(`(?<![${W}*])\\*(?!\\s)([^*\\n]+?)(?<!\\s)\\*(?![${W}*])`, "gu");
const STRAY_STAR = new RegExp(
  `(?:(?<=\\s)|^)\\*+(?=\\s|$)|(?<=\\s)\\*+(?=[${W}])|(?<=[${W}])\\*+(?=\\s|$)|^\\*+(?=[${W}])`,
  "gmu",
);
const UNDER_PAIR = new RegExp(`(?<![${W}])_{1,2}(?=\\S)([^_\\n]+?)(?<=\\S)_{1,2}(?![${W}])`, "gu");
const BLANK = /_{3,}/g;
const ESCAPED = /\\([*_#[\]()`>~|{}.!+-])/g;
const STRAY_BACKSLASH = /\\(?![A-Za-z])/g;
const PAGE_LINE =
  /^[ \t]*(?:[-–—]+[ \t]*\d{1,4}[ \t]*[-–—]+|page[ \t]*\d{1,4}(?:[ \t]*(?:of|\/)[ \t]*\d{1,4})?|\d{1,4}[ \t]*\/[ \t]*\d{1,4})[ \t]*(?:\n|(?![\s\S]))/gim;
const QNUM = /^\s*(?:q(?:uestion)?\.?\s*)?\(?\d{1,3}[.)]\s+(?=\S)/i;
const LIST_START = /^\s*(?:[-•*]\s|\(?[A-Ea-e1-5][.)]\s|\d+[.)]\s)/;
const SPACES = /[ \t\u00a0]+/g;

function outsideMath(text: string, fn: (s: string) => string): string {
  let out = "";
  let pos = 0;
  for (const m of text.matchAll(MATH)) {
    const at = m.index ?? 0;
    out += fn(text.slice(pos, at)) + m[0];
    pos = at + m[0].length;
  }
  return out + fn(text.slice(pos));
}

function stripMarkup(input: string): string {
  return input
    .replace(ESCAPED, "$1")
    .replace(STRAY_BACKSLASH, "")
    .replace(HASH_STAR, "")
    .replace(HEADING, "")
    .replace(BOLD, "$1")
    .replace(ITALIC, "$1")
    .replace(STRAY_STAR, "")
    .replace(LONE_HASH, "")
    .replace(UNDER_PAIR, "$1")
    .replace(BLANK, "_____");
}

/** Single line breaks inside a sentence become spaces; blank lines and list items stay. */
function joinLines(text: string): string {
  const out: string[] = [];
  for (const para of text.split(/\n\s*\n/)) {
    let buf = "";
    for (const raw of para.split("\n")) {
      const ln = raw.trim();
      if (!ln) continue;
      if (!buf) buf = ln;
      else if (LIST_START.test(ln) || buf.endsWith(":")) {
        out.push(buf);
        buf = ln;
      } else buf = `${buf} ${ln}`;
    }
    if (buf) out.push(buf);
  }
  return out.join("\n");
}

export function cleanText(text: string | null | undefined): string {
  if (!text) return "";
  let t = text.replace(/\r\n?/g, "\n");
  t = t.replace(PAGE_LINE, "");
  t = outsideMath(t, stripMarkup);
  t = joinLines(t);
  t = t.replace(SPACES, " ").replace(/ ?\n ?/g, "\n");
  return t.trim();
}

/** cleanText plus the question number the page printed in front of the stem. */
export function cleanStem(text: string | null | undefined): string {
  return cleanText(text).replace(QNUM, "").trim();
}

/** cleanText plus the option's own label ("(B)", "B." or "B)"), only when it matches this option's id. */
export function cleanOption(text: string | null | undefined, optionId?: string | null): string {
  let t = cleanText(text);
  if (optionId) {
    const label = /^\(?([A-Za-z0-9]{1,3})[.)]\s*/.exec(t);
    if (label && label[1]?.toLowerCase() === optionId.toLowerCase()) t = t.slice(label[0].length).trim();
  }
  return t;
}
