import { Prisma, type PrismaClient } from "@heymey/db";
import type { ReferralRow, ReferralStore } from "../application/referrals-service.js";

export class PrismaReferralStore implements ReferralStore {
  constructor(private readonly prisma: PrismaClient) {}

  async codeOf(userId: string) {
    return (await this.prisma.referralCode.findUnique({ where: { userId } }))?.code ?? null;
  }

  async saveCode(userId: string, code: string) {
    try {
      await this.prisma.referralCode.upsert({ where: { userId }, create: { userId, code }, update: {} });
      return true;
    } catch (e) {
      if (e instanceof Prisma.PrismaClientKnownRequestError && e.code === "P2002") return false;
      throw e;
    }
  }

  async ownerOf(code: string) {
    return (await this.prisma.referralCode.findUnique({ where: { code } }))?.userId ?? null;
  }

  async create(r: { referrerId: string; inviteeId: string; code: string; claimedAt: Date }): Promise<ReferralRow | null> {
    try {
      return await this.prisma.referral.create({ data: r });
    } catch (e) {
      if (e instanceof Prisma.PrismaClientKnownRequestError && e.code === "P2002") return null;
      throw e;
    }
  }

  async byInvitee(inviteeId: string) {
    return this.prisma.referral.findUnique({ where: { inviteeId } });
  }

  async byReferrer(referrerId: string) {
    return this.prisma.referral.findMany({ where: { referrerId }, orderBy: { claimedAt: "asc" }, take: 500 });
  }

  async referrerRewardsIn(referrerId: string, month: string) {
    return this.prisma.referral.count({ where: { referrerId, referrerRewardMonth: month, referrerRewardedAt: { not: null } } });
  }

  async update(id: string, patch: Partial<Pick<ReferralRow, "qualifiedAt" | "inviteeRewardedAt" | "referrerRewardedAt" | "referrerRewardMonth">>) {
    await this.prisma.referral.update({ where: { id }, data: patch });
  }

  async unsettled(since: Date, afterId: string | null, limit: number) {
    return this.prisma.referral.findMany({
      where: {
        claimedAt: { gte: since },
        OR: [{ inviteeRewardedAt: null }, { referrerRewardedAt: null }],
        ...(afterId ? { id: { gt: afterId } } : {}),
      },
      orderBy: { id: "asc" },
      take: limit,
    });
  }
}
