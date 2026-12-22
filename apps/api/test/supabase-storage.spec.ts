// Kaaval: object paths accepted by the storage adapter, including one-to-one chat photos, which sit under direct/.
import { describe, expect, it, vi } from "vitest";
import { SupabaseImageStorage } from "../src/platform/supabase-storage.js";

const U = "00000000-0000-7000-8000-000000000001";
const O = "00000000-0000-7000-8000-000000000002";

function storage() {
  const http = vi.fn(async () => new Response("{}", { status: 200 }));
  return { http, s: new SupabaseImageStorage("https://x.supabase.test", "service-key", "chat-images", http as never) };
}

describe("SupabaseImageStorage object paths", () => {
  it("deletes squad chat photos and direct chat photos, in chunks of 100, by bucket prefix", async () => {
    const { http, s } = storage();
    await s.remove([`${U}/${O}.jpg`, `direct/${U}/${O}.webp`]);
    expect(http).toHaveBeenCalledTimes(1);
    const [url, init] = http.mock.calls[0] as unknown as [string, { method: string; body: string }];
    expect(url).toBe("https://x.supabase.test/storage/v1/object/chat-images");
    expect(init.method).toBe("DELETE");
    expect(JSON.parse(init.body)).toEqual({ prefixes: [`${U}/${O}.jpg`, `direct/${U}/${O}.webp`] });
  });

  it("refuses a path that is not an expected object path, so a bad row cannot reach another prefix", async () => {
    const { http, s } = storage();
    await expect(s.remove(["../other-bucket/x.jpg"])).rejects.toThrow("unexpected object path");
    await expect(s.remove([`direct/direct/${U}/${O}.jpg`])).rejects.toThrow("unexpected object path");
    expect(http).not.toHaveBeenCalled();
  });

  it("a failed delete throws, so the deletion sweep keeps the account due", async () => {
    const http = vi.fn(async () => new Response("no", { status: 500 }));
    const s = new SupabaseImageStorage("https://x.supabase.test", "service-key", "chat-images", http as never);
    await expect(s.remove([`${U}/${O}.png`])).rejects.toThrow("HTTP 500");
  });

  it("an object that is already gone (404) is fine", async () => {
    const http = vi.fn(async () => new Response("", { status: 404 }));
    const s = new SupabaseImageStorage("https://x.supabase.test", "service-key", "chat-images", http as never);
    await expect(s.remove([`${U}/${O}.png`])).resolves.toBeUndefined();
  });
});
