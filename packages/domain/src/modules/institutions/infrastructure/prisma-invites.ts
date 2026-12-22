import type { PrismaClient } from "@heymey/db";
import type { InviteRow, InviteStatus, InviteStore } from "../application/invites.js";
import type { InviteRole } from "../domain/invite-email.js";

type Db = Awaited<ReturnType<PrismaClient["institutionInvite"]["findFirstOrThrow"]>>;
const toRow = (r: Db): InviteRow => ({
  id: r.id,
  institutionId: r.institutionId,
  email: r.email,
  contactName: r.contactName,
  role: (r.role === "MENTOR" ? "MENTOR" : "INSTITUTION_ADMIN") as InviteRole,
  status: (["invited", "accepted", "revoked", "expired"].includes(r.status) ? r.status : "invited") as InviteStatus,
  createdAt: r.createdAt,
  expiresAt: r.expiresAt,
  lastSentAt: r.lastSentAt,
  sendCount: r.sendCount,
  acceptedAt: r.acceptedAt,
});

export class PrismaInviteStore implements InviteStore {
  constructor(private readonly prisma: PrismaClient) {}

  async create(i: Parameters<InviteStore["create"]>[0]): Promise<InviteRow> {
    return toRow(
      await this.prisma.institutionInvite.create({
        data: { institutionId: i.institutionId, email: i.email, contactName: i.contactName, role: i.role, tokenHash: i.tokenHash, invitedBy: i.invitedBy, createdAt: i.at, expiresAt: i.expiresAt },
      }),
    );
  }

  async byId(id: string) {
    const r = await this.prisma.institutionInvite.findUnique({ where: { id } });
    return r ? toRow(r) : null;
  }

  async byTokenHash(hash: string) {
    const r = await this.prisma.institutionInvite.findUnique({ where: { tokenHash: hash } });
    return r ? toRow(r) : null;
  }

  async listFor(institutionId: string) {
    return (await this.prisma.institutionInvite.findMany({ where: { institutionId }, orderBy: { createdAt: "desc" }, take: 100 })).map(toRow);
  }

  async rotate(id: string, tokenHash: string, expiresAt: Date, at: Date) {
    const r = await this.prisma.institutionInvite.updateMany({
      where: { id, status: { in: ["invited", "expired"] } },
      data: { tokenHash, expiresAt, status: "invited", sendCount: { increment: 1 }, lastSentAt: at },
    });
    return r.count === 1;
  }

  async markSent(id: string, at: Date) {
    await this.prisma.institutionInvite.update({ where: { id }, data: { lastSentAt: at } });
  }

  async markAccepted(id: string, userId: string, at: Date) {
    const r = await this.prisma.institutionInvite.updateMany({ where: { id, status: "invited" }, data: { status: "accepted", acceptedAt: at, acceptedBy: userId } });
    return r.count === 1;
  }

  async revoke(id: string) {
    const r = await this.prisma.institutionInvite.updateMany({ where: { id, status: { in: ["invited", "expired"] } }, data: { status: "revoked" } });
    return r.count === 1;
  }

  async markExpired(id: string) {
    await this.prisma.institutionInvite.updateMany({ where: { id, status: "invited" }, data: { status: "expired" } });
  }
}
