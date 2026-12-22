import { describe, expect, it } from "vitest";
import { normalizeWebAuthnOrigin, SimpleWebAuthnService } from "../../src/modules/auth/infrastructure/sign-in-adapters.js";

const HASH = "android:apk-key-hash:fe_jZo-4Cwmk9CuNPF5CLsXbdWn44fM6SAs14JN4JkE";
const HEX = "7D:EF:E3:66:8F:B8:0B:09:A4:F4:2B:8D:3C:5E:42:2E:C5:DB:75:69:F8:E1:F3:3A:48:0B:35:E0:93:78:26:41";

describe("WebAuthn origins", () => {
  it("keeps the exact Android form", () => {
    expect(normalizeWebAuthnOrigin(HASH)).toBe(HASH);
  });
  it("converts a colon-hex SHA-256 to the Android form", () => {
    expect(normalizeWebAuthnOrigin(`android:apk-key-hash:${HEX}`)).toBe(HASH);
  });
  it("drops base64 padding and converts standard base64", () => {
    expect(normalizeWebAuthnOrigin("android:apk-key-hash:fe/jZo+4Cwmk9CuNPF5CLsXbdWn44fM6SAs14JN4JkE=")).toBe(HASH);
  });
  it("trims web origins and their trailing slash", () => {
    expect(normalizeWebAuthnOrigin(" https://app.heymey.app/ ")).toBe("https://app.heymey.app");
  });
  it("the service uses the normalised, de-duplicated list", () => {
    const s = new SimpleWebAuthnService({ rpId: "heymey.app", rpName: "HeyMey", origins: [HASH, `android:apk-key-hash:${HEX}`, "https://app.heymey.app/"] });
    expect(s.origins).toEqual([HASH, "https://app.heymey.app"]);
  });
});
