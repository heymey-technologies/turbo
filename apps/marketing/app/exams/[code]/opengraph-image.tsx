import { ImageResponse } from "next/og";
import { EXAMS, examByCode } from "../../../lib/exams";

export const alt = "Exam preparation on HeyMey";
export const size = { width: 1200, height: 630 };
export const contentType = "image/png";

export function generateStaticParams() {
  return EXAMS.map((e) => ({ code: e.code }));
}

export default async function OgImage({ params }: { params: Promise<{ code: string }> }) {
  const exam = examByCode((await params).code);
  const name = exam?.name ?? "Exam preparation";
  const body = exam?.conductingBody ?? "";
  return new ImageResponse(
    (
      <div style={{ width: "100%", height: "100%", display: "flex", flexDirection: "column", justifyContent: "space-between", background: "#faf6ee", color: "#111", padding: 72 }}>
        <div style={{ display: "flex", alignItems: "center", gap: 20, fontSize: 44, fontWeight: 800 }}>
          <div style={{ display: "flex", width: 48, height: 48, borderRadius: 24, background: "#f5c518", border: "6px solid #111" }} />
          HeyMey
        </div>
        <div style={{ display: "flex", flexDirection: "column", gap: 16 }}>
          <div style={{ display: "flex", fontSize: name.length > 40 ? 64 : 80, fontWeight: 800, lineHeight: 1.05 }}>{name}</div>
          <div style={{ display: "flex", fontSize: 34, color: "#444" }}>{body ? `Conducted by ${body}. ` : ""}Syllabus map, practice and mock tests.</div>
        </div>
        <div style={{ display: "flex", fontSize: 30, color: "#1f4fa3", fontWeight: 700 }}>heymey.app/exams</div>
      </div>
    ),
    size,
  );
}
