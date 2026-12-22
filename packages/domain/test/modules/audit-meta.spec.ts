import { describe, expect, it } from "vitest";
import { coarseIpHash, csvCell, csvLine, entityOf, severityOf, summarizeUserAgent } from "../../src/modules/audit/domain/audit-meta.js";

describe("audit meta", () => {
  it("hashes the same network to the same value and hides the address", () => {
    const a = coarseIpHash("203.0.113.7", "s");
    expect(a).toBe(coarseIpHash("203.0.113.200", "s"));
    expect(a).not.toBe(coarseIpHash("203.0.114.7", "s"));
    expect(a).not.toBe(coarseIpHash("203.0.113.7", "other"));
    expect(a).toMatch(/^[0-9a-f]{16}$/);
    expect(coarseIpHash(undefined, "s")).toBeNull();
    expect(coarseIpHash("::ffff:203.0.113.9", "s")).toBe(a);
  });

  it("summarises a browser and system without the raw header", () => {
    expect(summarizeUserAgent("Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/131.0.0.0 Safari/537.36")).toBe("Chrome 131 on Windows");
    expect(summarizeUserAgent("Mozilla/5.0 (Windows NT 10.0) AppleWebKit/537.36 Chrome/131.0 Safari/537.36 Edg/130.0")).toBe("Edge 130 on Windows");
    expect(summarizeUserAgent("Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit Version/17.0 Mobile Safari/604.1")).toBe("Safari 17 on iOS");
    expect(summarizeUserAgent(undefined)).toBeNull();
  });

  it("ranks actions by how much they matter", () => {
    expect(severityOf("role.grant")).toBe("critical");
    expect(severityOf("refund.request")).toBe("critical");
    expect(severityOf("expo_question.delete")).toBe("warning");
    expect(severityOf("challenge.create")).toBe("notice");
    expect(severityOf("auth.session_started")).toBe("info");
  });

  it("splits a target into entity type and id", () => {
    expect(entityOf("user:abc")).toEqual({ entityType: "user", entityId: "abc" });
    expect(entityOf("order:order_X:1")).toEqual({ entityType: "order", entityId: "order_X:1" });
    expect(entityOf(undefined)).toEqual({ entityType: null, entityId: null });
  });

  it("makes CSV cells safe for spreadsheets", () => {
    expect(csvCell("=HYPERLINK(1)")).toBe("'=HYPERLINK(1)");
    expect(csvCell('say "hi", ok')).toBe('"say ""hi"", ok"');
    expect(csvCell({ a: 1 })).toBe('"{""a"":1}"');
    expect(csvLine(["a", null, 3])).toBe("a,,3");
  });
});
