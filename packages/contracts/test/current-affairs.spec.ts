// Current affairs cards: written by staff, published by a reviewer, read by learners.
import { describe, expect, it } from "vitest";
import { CurrentAffairsQuery, routes, SaveCurrentAffairsBody } from "../src/index.js";

const body = {
  title: "Cabinet approves a new rail line",
  summary: "The Union Cabinet approved a new rail line. The official release gives its length and cost.",
  category: "national",
  eventDate: "2026-12-28",
  sourceName: "PIB",
  sourceUrl: "https://pib.gov.in/PressReleasePage.aspx",
};

describe("current affairs contract", () => {
  it("a card with no exam codes is for every exam", () => {
    expect(SaveCurrentAffairsBody.parse(body).examCodes).toEqual([]);
  });

  it("refuses a card with no source, an unknown category or a date that is not a day", () => {
    expect(SaveCurrentAffairsBody.safeParse({ ...body, sourceUrl: "pib" }).success).toBe(false);
    expect(SaveCurrentAffairsBody.safeParse({ ...body, sourceName: " " }).success).toBe(false);
    expect(SaveCurrentAffairsBody.safeParse({ ...body, category: "gossip" }).success).toBe(false);
    expect(SaveCurrentAffairsBody.safeParse({ ...body, eventDate: "28/12/2026" }).success).toBe(false);
  });

  it("refuses a cursor it did not issue", () => {
    expect(CurrentAffairsQuery.safeParse({ cursor: "bad" }).success).toBe(false);
    expect(CurrentAffairsQuery.safeParse({ cursor: "2026-12-28_0199f5a0-0000-7000-8000-000000000001" }).success).toBe(true);
  });

  it("learners only read; every write is a Desk route with an Idempotency-Key and a rate limit", () => {
    const mine = routes.filter((r) => r.path.includes("current-affairs"));
    expect(mine.filter((r) => r.auth === "user").map((r) => `${r.method} ${r.path}`)).toEqual(["get /v1/me/current-affairs"]);
    const writes = mine.filter((r) => r.method !== "get");
    expect(writes).toHaveLength(4);
    expect(writes.every((r) => r.auth === "desk" && r.idempotent && r.rateLimit?.length)).toBe(true);
  });
});
