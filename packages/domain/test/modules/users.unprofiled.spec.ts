 
// An email account with no saved date of birth has not passed the 18+ check. verifyAccessToken marks it
// profileRequired, so PlatformGuard refuses the restricted operations until the profile route saves an adult date.
import { randomUUID } from "node:crypto";
import { describe, expect, it } from "vitest";
import { identityHarness } from "./auth.fakes.js";

const ADULT = { dateOfBirth: "1995-05-05", qualification: "hsc" as const, community: "SC" as const, pstm: true, specialCategories: [] };

async function signIn(h: ReturnType<typeof identityHarness>, email: string) {
  await h.auth.requestOtp({ email, purpose: "login" });
  const res = await h.auth.verifyOtp({ email, code: h.lastCode(email), deviceId: randomUUID(), platform: "web", client: "app", callerUserId: null });
  if (res.kind !== "session") throw new Error("expected session");
  return (await h.auth.verifyAccessToken(res.tokens.accessToken))!;
}

describe("users: accounts with no saved date of birth", () => {
  it("a plain email sign-in is profileRequired and Me has no profile", async () => {
    const h = identityHarness();
    const ctx = await signIn(h, "new@example.com");
    expect(ctx).toMatchObject({ isMinor: false, profileRequired: true });
    expect((await h.users.getMe(ctx.userId)).profile).toBeNull();
  });

  it("saving an adult date of birth lifts the restriction on the next request", async () => {
    const h = identityHarness();
    const first = await signIn(h, "adult@example.com");
    await h.users.putProfile(first.userId, { ...ADULT });
    const user = await h.users.getById(first.userId);
    expect(user!.hasProfile).toBe(true);
    const again = await signIn(h, "adult@example.com");
    expect(again.profileRequired).toBe(false);
  });

  it("an under-18 date of birth is refused with UNDER_18, nothing is stored and the account stays restricted", async () => {
    const h = identityHarness();
    const ctx = await signIn(h, "kid@example.com");
    await expect(h.users.putProfile(ctx.userId, { ...ADULT, dateOfBirth: "2012-01-01" })).rejects.toMatchObject({ code: "UNDER_18" });
    expect((await h.users.getById(ctx.userId))!.hasProfile).toBe(false);
    expect((await signIn(h, "kid@example.com")).profileRequired).toBe(true);
  });

  it("a guest is not profileRequired (guest limits are separate)", async () => {
    const h = identityHarness();
    const tokens = await h.auth.startGuestSession({ deviceId: randomUUID(), platform: "web", ageConfirmed18: true });
    expect((await h.auth.verifyAccessToken(tokens.accessToken))!.profileRequired).toBe(false);
  });
});
