import { ImageResponse } from "next/og";

export const alt = "HeyMey: a study app for Indian exams";
export const size = { width: 1200, height: 630 };
export const contentType = "image/png";

export default function OgImage() {
  return new ImageResponse(
    (
      <div style={{ width: "100%", height: "100%", display: "flex", flexDirection: "column", justifyContent: "space-between", background: "#faf6ee", color: "#111", padding: 72 }}>
        <div style={{ display: "flex", alignItems: "center", gap: 20, fontSize: 52, fontWeight: 800 }}>
          <div style={{ display: "flex", width: 56, height: 56, borderRadius: 28, background: "#f5c518", border: "6px solid #111" }} />
          HeyMey
        </div>
        <div style={{ display: "flex", flexDirection: "column", gap: 20 }}>
          <div style={{ display: "flex", fontSize: 76, fontWeight: 800, lineHeight: 1.05 }}>Your exam syllabus, as a map of lamps.</div>
          <div style={{ display: "flex", fontSize: 34, color: "#444" }}>TNPSC, TN TET, TRB, SSC CGL, RRB NTPC, UPSC and UGC NET. Free to start.</div>
        </div>
        <div style={{ display: "flex", fontSize: 30, color: "#1f4fa3", fontWeight: 700 }}>heymey.app</div>
      </div>
    ),
    size,
  );
}
