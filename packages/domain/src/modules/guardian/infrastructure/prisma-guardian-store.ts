import { Prisma, type PrismaClient } from "@heymey/db";
import type { GuardianStore, LinkRow, RequestRow } from "../application/guardian-service.js";

const toDate = (day: string) => new Date(`${day}T00:00:00.000Z`);

type ReqDb = Awaited<ReturnType<PrismaClient["guardianRequest"]["findUniqueOrThrow"]>>;
type LinkDb = Awaited<ReturnType<PrismaClient["guardianLink"]["findUniqueOrThrow"]>>;

const toReq = (r: ReqDb): RequestRow => ({
  id: r.id,
  ref: r.ref,
  secretHash: r.secretHash,
  pairingHash: r.pairingHash,
  guardianEmailHash: r.guardianEmailHash,
  dateOfBirth: r.dateOfBirth.toISOString().slice(0, 10),
  attempts: r.attempts,
  lockedAt: r.lockedAt,
  status: r.status === "approved" ? "approved" : "pending",
  approvedGuardianId: r.approvedGuardianId,
  approvedAt: r.approvedAt,
  consentVersion: r.consentVersion,
  expiresAt: r.expiresAt,
  createdAt: r.createdAt,
});

const toLink = (l: LinkDb): LinkRow => ({
  id: l.id,
  guardianId: l.guardianId,
  childId: l.childId,
  status: l.status === "revoked" ? "revoked" : "approved",
  consentVersion: l.consentVersion,
  consentedAt: l.consentedAt,
  pausedAt: l.pausedAt,
  revokedAt: l.revokedAt,
  revokedBy: l.revokedBy,
});

export class PrismaGuardianStore implements GuardianStore {
  constructor(private readonly prisma: PrismaClient) {}

  async createRequest(r: Parameters<GuardianStore["createRequest"]>[0]): Promise<RequestRow | null> {
    try {
      const row = await this.prisma.guardianRequest.create({
        data: {
          ref: r.ref,
          secretHash: r.secretHash,
          pairingHash: r.pairingHash,
          guardianEmailHash: r.guardianEmailHash,
          dateOfBirth: toDate(r.dateOfBirth),
          expiresAt: r.expiresAt,
          createdAt: r.createdAt,
        },
      });
      return toReq(row);
    } catch (e) {
      if (e instanceof Prisma.PrismaClientKnownRequestError && e.code === "P2002") return null;
      throw e;
    }
  }

  async findById(id: string) {
    const r = await this.prisma.guardianRequest.findUnique({ where: { id } });
    return r ? toReq(r) : null;
  }

  async findByRef(ref: string) {
    const r = await this.prisma.guardianRequest.findUnique({ where: { ref } });
    return r ? toReq(r) : null;
  }

  async reserveAttempt(id: string, max: number): Promise<number | null> {
    const res = await this.prisma.guardianRequest.updateMany({
      where: { id, lockedAt: null, status: "pending", attempts: { lt: max } },
      data: { attempts: { increment: 1 } },
    });
    if (res.count !== 1) return null;
    const r = await this.prisma.guardianRequest.findUnique({ where: { id }, select: { attempts: true } });
    return r?.attempts ?? null;
  }

  async lock(id: string, at: Date) {
    await this.prisma.guardianRequest.updateMany({ where: { id }, data: { lockedAt: at } });
  }

  async markApproved(id: string, guardianId: string, consentVersion: string, at: Date, now: Date) {
    const res = await this.prisma.guardianRequest.updateMany({
      where: { id, status: "pending", lockedAt: null, expiresAt: { gt: now } },
      data: { status: "approved", approvedGuardianId: guardianId, approvedAt: at, consentVersion },
    });
    return res.count === 1;
  }

  async takeApproved(id: string): Promise<RequestRow | null> {
    return this.prisma.$transaction(async (tx) => {
      const r = await tx.guardianRequest.findUnique({ where: { id } });
      if (!r || r.status !== "approved") return null;
      const del = await tx.guardianRequest.deleteMany({ where: { id, status: "approved" } });
      return del.count === 1 ? toReq(r) : null;
    });
  }

  async deleteRequest(id: string) {
    await this.prisma.guardianRequest.deleteMany({ where: { id } });
  }

  async deleteExpired(before: Date) {
    return (await this.prisma.guardianRequest.deleteMany({ where: { expiresAt: { lte: before } } })).count;
  }

  async createLink(l: Pick<LinkRow, "guardianId" | "childId" | "consentVersion" | "consentedAt">) {
    return toLink(await this.prisma.guardianLink.create({ data: { ...l, status: "approved" } }));
  }

  async linkByChild(childId: string) {
    const l = await this.prisma.guardianLink.findUnique({ where: { childId } });
    return l ? toLink(l) : null;
  }

  async linksByGuardian(guardianId: string) {
    return (await this.prisma.guardianLink.findMany({ where: { guardianId }, orderBy: { createdAt: "asc" } })).map(toLink);
  }

  async updateLink(childId: string, patch: Partial<Pick<LinkRow, "status" | "pausedAt" | "revokedAt" | "revokedBy">>) {
    await this.prisma.guardianLink.update({ where: { childId }, data: patch });
  }
}
