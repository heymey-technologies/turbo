import type { PrismaClient } from "@heymey/db";
import type { Person } from "../application/feed-service.js";

/**
 * Real accounts to suggest (r29): not deleted, not a guest, with a display name, not an approved under-18 account and
 * not waiting to be deleted. People on the viewer's own exam come first, then the newest accounts. Anyone in
 * `excluding` is left out. Nothing is invented: the list is as short as the real directory is.
 */
export async function suggestPeople(prisma: PrismaClient, trackCode: string | null, excluding: string[], limit: number): Promise<Person[]> {
  const eligible = {
    deletedAt: null,
    deletionRequestedAt: null,
    pausedByGuardianAt: null,
    isGuest: false,
    minorUntil: null,
    nickname: { not: null },
  } as const;
  const person = (u: { id: string; nickname: string | null; avatarId: number | null; avatarKey: string | null }): Person => ({
    id: u.id,
    displayName: u.nickname?.trim() || "Learner",
    avatarId: u.avatarId,
    avatarKey: u.avatarKey,
  });
  const out: Person[] = [];
  if (trackCode) {
    const same = await prisma.userExamChoice.findMany({
      where: { examCode: trackCode, isMain: true, userId: { notIn: excluding } },
      select: { userId: true },
      orderBy: { createdAt: "desc" },
      take: limit * 2,
    });
    if (same.length) {
      const rows = await prisma.user.findMany({
        where: { id: { in: same.map((s) => s.userId) }, ...eligible },
        select: { id: true, nickname: true, avatarId: true, avatarKey: true },
      });
      const byId = new Map(rows.map((u) => [u.id, u]));
      for (const s of same) {
        const u = byId.get(s.userId);
        if (u && out.length < limit) out.push(person(u));
      }
    }
  }
  if (out.length < limit) {
    const rows = await prisma.user.findMany({
      where: { id: { notIn: [...excluding, ...out.map((p) => p.id)] }, ...eligible },
      select: { id: true, nickname: true, avatarId: true, avatarKey: true },
      orderBy: { createdAt: "desc" },
      take: limit - out.length,
    });
    out.push(...rows.map(person));
  }
  return out;
}
