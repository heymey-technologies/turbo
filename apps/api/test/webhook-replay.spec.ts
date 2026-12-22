// Kaaval sweep: Razorpay webhook replay protection and body size cap, at the controller and store layer.
// The event id is claimed (state "processing") after the signature check and before the handler runs, so two identical
// deliveries at the same instant cannot both run. A failed run releases the claim so Razorpay's retry still works.
import { ConflictException, PayloadTooLargeException } from "@nestjs/common";
import { describe, expect, it, vi } from "vitest";
import { BillingController, WEBHOOK_MAX_BODY_BYTES } from "../src/http/billing/billing.controller.js";
import { PgWebhookEventStore, normaliseEventId } from "../src/platform/webhook-events.js";

type Row = { status: "processing" | "done" };

/** An in-memory stand-in with the same contract as PgWebhookEventStore: claim is atomic per (source, id). */
function fakeStore() {
  const rows = new Map<string, Row>();
  return {
    rows,
    claim: vi.fn(async (source: string, id: string) => {
      const k = `${source}:${id}`;
      const row = rows.get(k);
      if (!row) {
        rows.set(k, { status: "processing" });
        return "claimed" as const;
      }
      return row.status === "done" ? ("done" as const) : ("busy" as const);
    }),
    complete: vi.fn(async (source: string, id: string) => {
      rows.set(`${source}:${id}`, { status: "done" });
    }),
    release: vi.fn(async (source: string, id: string) => {
      rows.delete(`${source}:${id}`);
    }),
  };
}

function setup(opts: { verifyFails?: boolean; handlerDelayMs?: number } = {}) {
  const events = fakeStore();
  const billing = {
    verifyWebhookSignature: vi.fn(() => !opts.verifyFails),
    webhook: vi.fn(async () => {
      if (opts.handlerDelayMs) await new Promise((r) => setTimeout(r, opts.handlerDelayMs));
      return { ok: true as const };
    }),
  };
  const controller = new BillingController(billing as never, {} as never, events as never);
  const req = (body: string) => ({ rawBody: Buffer.from(body) }) as never;
  return { controller, billing, events, req };
}

describe("Razorpay webhook replay", () => {
  it("handles an event once and acknowledges a replay without handling it again", async () => {
    const s = setup();
    expect(await s.controller.webhook(s.req('{"event":"payment.captured"}'), "sig", "evt_1")).toEqual({ ok: true });
    expect(await s.controller.webhook(s.req('{"event":"payment.captured"}'), "sig", "evt_1")).toEqual({ ok: true });
    expect(s.billing.webhook).toHaveBeenCalledTimes(1);
    expect(s.events.claim).toHaveBeenCalledWith("razorpay", "evt_1");
    expect(s.events.complete).toHaveBeenCalledTimes(1);
  });

  it("two identical deliveries at the same instant run the handler once; the other is told to retry (409)", async () => {
    const s = setup({ handlerDelayMs: 20 });
    const results = await Promise.allSettled([
      s.controller.webhook(s.req('{"event":"payment.captured"}'), "sig", "evt_race"),
      s.controller.webhook(s.req('{"event":"payment.captured"}'), "sig", "evt_race"),
    ]);
    expect(s.billing.webhook).toHaveBeenCalledTimes(1);
    expect(results.filter((r) => r.status === "fulfilled")).toHaveLength(1);
    const rejected = results.find((r) => r.status === "rejected") as PromiseRejectedResult;
    expect(rejected.reason).toBeInstanceOf(ConflictException);
    // Razorpay's retry after the first finished is acknowledged as already handled.
    await expect(s.controller.webhook(s.req('{"event":"payment.captured"}'), "sig", "evt_race")).resolves.toEqual({ ok: true });
    expect(s.billing.webhook).toHaveBeenCalledTimes(1);
  });

  it("a forged delivery is refused before the id is claimed, so it cannot block the real one", async () => {
    const forged = setup({ verifyFails: true });
    await expect(forged.controller.webhook(forged.req("{}"), "bad", "evt_2")).rejects.toMatchObject({ code: "WEBHOOK_UNAUTHORIZED" });
    expect(forged.events.claim).not.toHaveBeenCalled();
    expect(forged.billing.webhook).not.toHaveBeenCalled();
    expect(forged.events.rows.size).toBe(0);
  });

  it("an event that failed to process releases its claim, so Razorpay's retry runs again", async () => {
    const s = setup();
    s.billing.webhook.mockRejectedValueOnce(new Error("database down"));
    await expect(s.controller.webhook(s.req("{}"), "sig", "evt_3")).rejects.toThrow("database down");
    expect(s.events.release).toHaveBeenCalledWith("razorpay", "evt_3");
    expect(s.events.complete).not.toHaveBeenCalled();
    expect(s.events.rows.size).toBe(0);
    await expect(s.controller.webhook(s.req("{}"), "sig", "evt_3")).resolves.toEqual({ ok: true });
    expect(s.billing.webhook).toHaveBeenCalledTimes(2);
  });

  it("the original error is thrown even when releasing the claim also fails (the lease then expires)", async () => {
    const s = setup();
    s.billing.webhook.mockRejectedValueOnce(new Error("database down"));
    s.events.release.mockRejectedValueOnce(new Error("release failed"));
    await expect(s.controller.webhook(s.req("{}"), "sig", "evt_7")).rejects.toThrow("database down");
  });

  it("without a usable event id the event is still handled (the handlers repeat safely), and nothing is stored", async () => {
    const s = setup();
    for (const id of [undefined, "", "has spaces", "x".repeat(65), "evt/../1"]) {
      await s.controller.webhook(s.req("{}"), "sig", id);
    }
    expect(s.billing.webhook).toHaveBeenCalledTimes(5);
    expect(s.events.claim).not.toHaveBeenCalled();
  });

  it("still refuses a missing signature or body", async () => {
    const s = setup();
    await expect(s.controller.webhook(s.req("{}"), undefined, "evt_4")).rejects.toMatchObject({ code: "WEBHOOK_UNAUTHORIZED" });
    await expect(s.controller.webhook({} as never, "sig", "evt_4")).rejects.toMatchObject({ code: "WEBHOOK_UNAUTHORIZED" });
    expect(s.billing.webhook).not.toHaveBeenCalled();
  });
});

describe("Razorpay webhook body size cap", () => {
  it("refuses a body over the cap before any signature or database work", async () => {
    const s = setup();
    const big = "x".repeat(WEBHOOK_MAX_BODY_BYTES + 1);
    await expect(s.controller.webhook(s.req(big), "sig", "evt_5")).rejects.toBeInstanceOf(PayloadTooLargeException);
    expect(s.billing.webhook).not.toHaveBeenCalled();
    expect(s.billing.verifyWebhookSignature).not.toHaveBeenCalled();
    expect(s.events.claim).not.toHaveBeenCalled();
  });

  it("accepts a body exactly at the cap", async () => {
    const s = setup();
    await expect(s.controller.webhook(s.req("x".repeat(WEBHOOK_MAX_BODY_BYTES)), "sig", "evt_6")).resolves.toEqual({ ok: true });
  });

  it("the cap is well under the API-wide limit and far above a real Razorpay event", () => {
    expect(WEBHOOK_MAX_BODY_BYTES).toBeLessThan(256 * 1024);
    expect(WEBHOOK_MAX_BODY_BYTES).toBeGreaterThanOrEqual(32 * 1024);
  });
});

describe("normaliseEventId", () => {
  it("keeps a plain id and drops anything else", () => {
    expect(normaliseEventId("evt_abc-123_X")).toBe("evt_abc-123_X");
    expect(normaliseEventId(undefined)).toBeNull();
    expect(normaliseEventId("a b")).toBeNull();
    expect(normaliseEventId("x".repeat(65))).toBeNull();
    expect(normaliseEventId("")).toBeNull();
  });
});

describe("PgWebhookEventStore", () => {
  /** A small model of the table that interprets the statements by their SQL text. */
  function fakePrisma(now: () => number) {
    const rows = new Map<string, { status: string; leaseUntil: number }>();
    const queryRaw = vi.fn(async (strings: TemplateStringsArray, ...values: unknown[]) => {
      const sql = strings.join("?");
      const key = `${values[0]}:${values[1]}`;
      if (sql.includes("INSERT")) {
        const row = rows.get(key);
        const stale = row && row.status === "processing" && row.leaseUntil < now();
        if (row && !stale) return [];
        rows.set(key, { status: "processing", leaseUntil: now() + 120_000 });
        return [{ eventId: values[1] }];
      }
      const row = rows.get(key);
      return row ? [{ status: row.status }] : [];
    });
    const executeRaw = vi.fn(async (strings: TemplateStringsArray, ...values: unknown[]) => {
      const sql = strings.join("?");
      const key = `${values[0]}:${values[1]}`;
      if (sql.includes("UPDATE")) {
        const row = rows.get(key);
        if (row) row.status = "done";
        return row ? 1 : 0;
      }
      if (rows.get(key)?.status === "processing") return rows.delete(key) ? 1 : 0;
      return 0;
    });
    return { prisma: { $queryRaw: queryRaw, $executeRaw: executeRaw }, queryRaw };
  }

  it("claims an id once: a second claim while processing is busy, after completion it is done", async () => {
    const f = fakePrisma(() => 1_000);
    const store = new PgWebhookEventStore(f.prisma as never);
    expect(await store.claim("razorpay", "evt_1")).toBe("claimed");
    expect(await store.claim("razorpay", "evt_1")).toBe("busy");
    await store.complete("razorpay", "evt_1");
    expect(await store.claim("razorpay", "evt_1")).toBe("done");
  });

  it("release frees a processing claim so a retry can claim it, and never frees a finished one", async () => {
    const f = fakePrisma(() => 0);
    const store = new PgWebhookEventStore(f.prisma as never);
    await store.claim("razorpay", "evt_a");
    await store.release("razorpay", "evt_a");
    expect(await store.claim("razorpay", "evt_a")).toBe("claimed");
    await store.complete("razorpay", "evt_a");
    await store.release("razorpay", "evt_a");
    expect(await store.claim("razorpay", "evt_a")).toBe("done");
  });

  it("a claim left in processing by a crashed process can be taken over once its lease has expired", async () => {
    let t = 0;
    const f = fakePrisma(() => t);
    const store = new PgWebhookEventStore(f.prisma as never);
    expect(await store.claim("razorpay", "evt_c")).toBe("claimed");
    t = 119_000;
    expect(await store.claim("razorpay", "evt_c")).toBe("busy");
    t = 121_000;
    expect(await store.claim("razorpay", "evt_c")).toBe("claimed");
  });

  it("the SQL takes over only an expired processing row, and complete and release touch only processing rows", async () => {
    const calls: string[] = [];
    const prisma = {
      $queryRaw: vi.fn(async (s: TemplateStringsArray) => {
        calls.push(s.join("?"));
        return [{ eventId: "x" }];
      }),
      $executeRaw: vi.fn(async (s: TemplateStringsArray) => {
        calls.push(s.join("?"));
        return 1;
      }),
    };
    const store = new PgWebhookEventStore(prisma as never);
    await store.claim("razorpay", "evt_s");
    await store.complete("razorpay", "evt_s");
    await store.release("razorpay", "evt_s");
    expect(calls[0]).toContain('ON CONFLICT ("source", "eventId") DO UPDATE');
    expect(calls[0]).toContain(`"status" = 'processing' AND "WebhookEvent"."leaseUntil" < now()`);
    expect(calls[1]).toContain(`"status" = 'processing'`);
    expect(calls[2]).toContain(`DELETE FROM "WebhookEvent"`);
    expect(calls[2]).toContain(`"status" = 'processing'`);
  });
});
