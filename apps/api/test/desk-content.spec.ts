// r22 Desk content tools: Cloudinary signing, flag and switch gates in the platform guard, bulk feed moderation.
import { createHash } from "node:crypto";
import type { ExecutionContext } from "@nestjs/common";
import { describe, expect, it } from "vitest";
import { DomainError } from "@heymey/domain/shared";
import type { FeedApi } from "@heymey/domain/modules/feed";
import type { ModerationApi } from "@heymey/domain/modules/moderation";
import { MEDIA_TRANSFORMATION, parseCloudinaryUrl, signMediaUpload } from "../src/platform/cloudinary.js";
import { gatesFor } from "../src/platform/feature-gates.js";
import { PlatformGuard } from "../src/platform/platform.guard.js";
import { bulkFeed } from "../src/http/feed/desk-feed-bulk.js";

describe("Cloudinary signed uploads", () => {
  const account = parseCloudinaryUrl("cloudinary://123456789012345:SECRET_VALUE_1@demo-cloud");

  it("reads the account and rejects anything else", () => {
    expect(account).toEqual({ apiKey: "123456789012345", apiSecret: "SECRET_VALUE_1", cloudName: "demo-cloud" });
    expect(parseCloudinaryUrl(undefined)).toBeNull();
    expect(parseCloudinaryUrl("https://example.com")).toBeNull();
  });

  it("signs the sorted parameters with SHA-1 and never returns the secret", () => {
    const signed = signMediaUpload(account!, "question", new Date("2026-12-02T10:00:00Z"));
    const expected = createHash("sha1")
      .update(
        `allowed_formats=jpg,jpeg,png,webp&folder=heymey/questions&format=webp&timestamp=${signed.timestamp}&transformation=${MEDIA_TRANSFORMATION}SECRET_VALUE_1`,
      )
      .digest("hex");
    expect(signed.signature).toBe(expected);
    expect(signed.timestamp).toBe(Math.floor(Date.parse("2026-12-02T10:00:00Z") / 1000));
    expect(signed.uploadUrl).toBe("https://api.cloudinary.com/v1_1/demo-cloud/image/upload");
    expect(JSON.stringify(signed)).not.toContain("SECRET_VALUE_1");
    expect(signMediaUpload(account!, "option", new Date()).folder).toBe("heymey/options");
  });
});

describe("flag and switch gates", () => {
  it("lists which routes a flag or switch closes", () => {
    expect(gatesFor("POST", "/v1/games/daily-spin").map((g) => g.key)).toEqual(["pause_games"]);
    expect(gatesFor("GET", "/v1/games/rules")).toEqual([]);
    expect(gatesFor("POST", "/v1/expo/challenge/{challengeId}/submit").map((g) => g.key)).toEqual(["expo.challenge"]);
    expect(gatesFor("POST", "/v1/squads/{squadId}/messages").map((g) => g.key)).toEqual(["squads.chat"]);
    expect(gatesFor("POST", "/v1/squads/messages/{messageId}/report")).toEqual([]);
    expect(gatesFor("GET", "/v1/desk/expo/questions")).toEqual([]);
  });

  const context = (method: string, url: string): ExecutionContext =>
    ({
      switchToHttp: () => ({
        getRequest: () => ({ method, routeOptions: { url: url.replace(/\{(\w+)\}/g, ":$1") }, headers: { authorization: "Bearer t" }, ip: "203.0.113.5" }),
      }),
    }) as unknown as ExecutionContext;

  const guard = (on: Record<string, boolean>) =>
    new PlatformGuard(
      { verify: async () => ({ userId: "u1", roles: ["ASPIRANT"], isDesk: false, isMinor: false, profileRequired: false }) as never },
      { hit: async () => ({ allowed: true, retryAfterSeconds: 0 }) },
      { isOn: async (key: string) => on[key] ?? false },
    );

  it("a paused game answers FEATURE_PAUSED before anything else runs", async () => {
    await expect(guard({ pause_games: true }).canActivate(context("GET", "/v1/games/daily-spin"))).rejects.toMatchObject({ code: "FEATURE_PAUSED" });
  });

  it("a flag that is off closes its route; on, the request continues", async () => {
    // Once the gate lets a request through, the normal checks continue and pass.
    await expect(guard({ pause_games: false }).canActivate(context("GET", "/v1/games/daily-spin"))).resolves.toBe(true);
    await expect(guard({ "expo.challenge": false }).canActivate(context("GET", "/v1/expo/challenge"))).rejects.toMatchObject({ code: "FEATURE_PAUSED" });
    await expect(guard({ "expo.challenge": true }).canActivate(context("GET", "/v1/expo/challenge"))).resolves.toBe(true);
  });
});

describe("bulk feed hide and restore", () => {
  const actor = { userId: "00000000-0000-7000-8000-000000000001", role: "MODERATOR" };
  const missing = "p-missing";

  function fakes(initiallyHidden: string[] = []) {
    const hidden = new Set(initiallyHidden);
    const feed = {
      moderationTarget: async (_k: string, id: string) => {
        if (id === missing) throw new DomainError("POST_NOT_FOUND");
        return { targetKind: "post" as const, targetId: id, targetUserId: "u1", snapshot: "text" };
      },
    } as unknown as FeedApi;
    const mod = {
      staffHide: async (_a: unknown, i: { targetId: string }) => {
        if (hidden.has(i.targetId)) throw new DomainError("CASE_ALREADY_DECIDED");
        hidden.add(i.targetId);
        return { id: "c", status: "actioned", sanction: null };
      },
      restoreTarget: async (_a: unknown, _k: string, id: string) => {
        if (!hidden.delete(id)) throw new DomainError("CASE_NOT_FOUND");
        return { restored: true };
      },
    } as unknown as ModerationApi;
    return { feed, mod, hidden };
  }

  it("hides several posts, counting the ones it could not", async () => {
    const f = fakes(["p2"]);
    const r = await bulkFeed(f, actor, { action: "hide", ids: ["p1", "p2", missing, "p1"], reasonShown: "No spam, ads or links to other apps or groups." });
    expect(r.changed).toBe(1);
    expect(r.skipped).toEqual(expect.arrayContaining([{ reason: "Already hidden", count: 1 }, { reason: "Post not found or deleted by its author", count: 1 }]));
    expect(f.hidden.has("p1")).toBe(true);
  });

  it("hiding needs a guideline reason", async () => {
    await expect(bulkFeed(fakes(), actor, { action: "hide", ids: ["p1"] })).rejects.toMatchObject({ code: "MODERATION_REASON_REQUIRED" });
  });

  it("restores posts a moderator hid and says which were never hidden", async () => {
    const f = fakes(["p1"]);
    const r = await bulkFeed(f, actor, { action: "restore", ids: ["p1", "p3"] });
    expect(r.changed).toBe(1);
    expect(r.skipped).toEqual([{ reason: "Was not hidden by a moderator", count: 1 }]);
    expect(f.hidden.size).toBe(0);
  });
});
