import { describe, expect, it } from "vitest";
import { BADGE_CAP, createBadges } from "../../src/modules/notifications/index.js";

const NOW = new Date(Date.UTC(2026, 11, 1, 6));
const ago = (h: number) => ({ publishedAt: new Date(NOW.getTime() - h * 3_600_000) });

function setup(alerts: { publishedAt: Date }[], o: { chats?: number; nudges?: number; chatsFail?: boolean } = {}) {
  const seen = new Map<string, Date>();
  const badges = createBadges({
    seen: {
      seenAt: async (u, k) => seen.get(`${u}:${k}`) ?? null,
      markSeen: async (u, k, at) => void seen.set(`${u}:${k}`, at),
    },
    clock: { now: () => NOW } as never,
    recentAlerts: async (_u, limit) => alerts.slice(0, limit),
    chatsUnread: async () => {
      if (o.chatsFail) throw new Error("down");
      return o.chats ?? 0;
    },
    notificationsUnseen: async () => o.nudges ?? 0,
  });
  return { badges, seen };
}

describe("app shell badges (release 2.1)", () => {
  it("counts alerts newer than my last visit, unread chats and unseen nudges", async () => {
    const s = setup([ago(1), ago(30), ago(24 * 20)], { chats: 7, nudges: 2 });
    // Never opened Alerts: the last two weeks count as new.
    expect(await s.badges.get("u")).toEqual({ alerts: 2, chats: 7, notifications: 2 });
    s.seen.set("u:alerts", new Date(NOW.getTime() - 2 * 3_600_000));
    expect((await s.badges.get("u")).alerts).toBe(1);
  });

  it("opening Alerts clears its count and nothing else", async () => {
    const s = setup([ago(1)], { chats: 3 });
    expect(await s.badges.markSeen("u", "alerts")).toEqual({ alerts: 0, chats: 3, notifications: 0 });
  });

  it("caps at 100 so the app can show 99+, and a failing source shows 0 instead of failing the shell", async () => {
    const many = Array.from({ length: 250 }, (_, i) => ago(i / 100));
    const s = setup(many, { chats: 5000, chatsFail: true });
    const b = await s.badges.get("u");
    expect(b.alerts).toBe(BADGE_CAP);
    expect(b.chats).toBe(0);
  });
});
