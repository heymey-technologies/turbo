import { SELLER_NAME, dateText, methodLabel, receiptLines, type CreditNoteRecord, type InvoiceRecord, type SellerFacts } from "./invoice.js";

/**
 * A one-page PDF of a receipt, written by hand: PDF 1.4, the built-in Helvetica fonts, no outside library, so nothing
 * is added to the serverless bundle. Only Latin-1 text is printed (the rupee sign is written as "Rs"); anything else
 * becomes "?". The receipt carries no tax lines (see invoice.ts). In Razorpay test mode the page says so in red.
 */
export const TEST_BANNER = "TEST - not a tax invoice";

const PAGE_W = 595;
const PAGE_H = 842;
const LEFT = 56;
const RIGHT = PAGE_W - 56;

const BS = String.fromCharCode(92);

/** Latin-1 safe, with PDF string escapes. */
export function pdfText(s: string): string {
  let out = "";
  for (const ch of s.replace(/₹/g, "Rs ")) {
    const c = ch.codePointAt(0) ?? 63;
    if (ch === "\\" || ch === "(" || ch === ")") out += BS + ch;
    else if (c >= 32 && c <= 126) out += ch;
    else if (c >= 160 && c <= 255) out += BS + c.toString(8).padStart(3, "0");
    else out += "?";
  }
  return out;
}

const rs = (paise: number) => `Rs ${(paise / 100).toLocaleString("en-IN", { minimumFractionDigits: 2, maximumFractionDigits: 2 })}`;

/** Splits on words so long values wrap inside the page. Helvetica averages about 0.5 em per character. */
function wrap(text: string, size: number, width: number): string[] {
  const max = Math.max(8, Math.floor(width / (size * 0.52)));
  const lines: string[] = [];
  let line = "";
  for (const word of text.split(/\s+/)) {
    let w = word;
    while (w.length > max) {
      if (line) {
        lines.push(line);
        line = "";
      }
      lines.push(w.slice(0, max));
      w = w.slice(max);
    }
    if (!line) line = w;
    else if (line.length + 1 + w.length <= max) line += ` ${w}`;
    else {
      lines.push(line);
      line = w;
    }
  }
  if (line) lines.push(line);
  return lines.length ? lines : [""];
}

export function renderInvoicePdf(inv: InvoiceRecord, cn: CreditNoteRecord | null, seller: SellerFacts, opts: { testMode: boolean }): Buffer {
  const ops: string[] = [];
  let y = PAGE_H - 64;
  const text = (s: string, x: number, size: number, bold = false, rgb = "0.11 0.11 0.12", align: "l" | "r" = "l") => {
    const t = pdfText(s);
    const approx = s.length * size * 0.52;
    const at = align === "r" ? Math.max(LEFT, x - approx) : x;
    ops.push(`BT /${bold ? "F2" : "F1"} ${size} Tf ${rgb} rg ${at.toFixed(1)} ${y.toFixed(1)} Td (${t}) Tj ET`);
  };
  const rule = () => ops.push(`0.91 0.88 0.82 RG 0.8 w ${LEFT} ${y.toFixed(1)} m ${RIGHT} ${y.toFixed(1)} l S`);

  text("HeyMey", LEFT, 22, true, "0.06 0.07 0.19");
  y -= 30;
  if (opts.testMode) {
    text(TEST_BANNER, LEFT, 13, true, "0.75 0.1 0.1");
    y -= 22;
  }
  text(cn ? "Payment receipt (refunded)" : "Payment receipt", LEFT, 16, true);
  y -= 30;
  text("Amount paid", LEFT, 10, false, "0.37 0.36 0.33");
  y -= 28;
  text(rs(inv.totalPaise), LEFT, 24, true, "0.06 0.07 0.19");
  y -= 22;
  rule();
  y -= 22;

  for (const [k, v] of receiptLines(inv)) {
    const value = wrap(v.replace(/₹/g, "Rs "), 11, RIGHT - LEFT - 170);
    text(k, LEFT, 10.5, false, "0.37 0.36 0.33");
    value.forEach((ln, i) => {
      text(ln, LEFT + 170, 11, true);
      if (i < value.length - 1) y -= 15;
    });
    y -= 22;
  }
  if (cn) {
    y -= 4;
    for (const ln of wrap(`Refunded in full. Refund receipt ${cn.number}, ${dateText(cn.issuedAt)}: ${rs(cn.totalPaise)} back to the way you paid.`, 11, RIGHT - LEFT)) {
      text(ln, LEFT, 11, true, "0.6 0.35 0");
      y -= 15;
    }
    y -= 8;
  }
  rule();
  y -= 22;
  for (const ln of [inv.sellerName || SELLER_NAME, seller.registration, `Questions: ${seller.supportEmail}`, "This receipt is made by computer and needs no signature."]) {
    text(ln, LEFT, 10, ln === (inv.sellerName || SELLER_NAME));
    y -= 15;
  }
  if (opts.testMode) {
    y -= 6;
    text(`${TEST_BANNER}. Paid by ${methodLabel(inv.paymentMethod)} in Razorpay test mode; no money moved.`, LEFT, 9, false, "0.75 0.1 0.1");
  }

  const stream = ops.join("\n");
  const objs = [
    "<< /Type /Catalog /Pages 2 0 R >>",
    "<< /Type /Pages /Kids [3 0 R] /Count 1 >>",
    `<< /Type /Page /Parent 2 0 R /MediaBox [0 0 ${PAGE_W} ${PAGE_H}] /Contents 6 0 R /Resources << /Font << /F1 4 0 R /F2 5 0 R >> >> >>`,
    "<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica /Encoding /WinAnsiEncoding >>",
    "<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica-Bold /Encoding /WinAnsiEncoding >>",
    `<< /Length ${Buffer.byteLength(stream, "latin1")} >>\nstream\n${stream}\nendstream`,
  ];
  let out = "%PDF-1.4\n";
  const offsets: number[] = [];
  objs.forEach((o, i) => {
    offsets.push(Buffer.byteLength(out, "latin1"));
    out += `${i + 1} 0 obj\n${o}\nendobj\n`;
  });
  const xref = Buffer.byteLength(out, "latin1");
  out += `xref\n0 ${objs.length + 1}\n0000000000 65535 f \n${offsets.map((o) => `${String(o).padStart(10, "0")} 00000 n \n`).join("")}`;
  out += `trailer\n<< /Size ${objs.length + 1} /Root 1 0 R >>\nstartxref\n${xref}\n%%EOF\n`;
  return Buffer.from(out, "latin1");
}
