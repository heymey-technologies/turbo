import { Prisma, type PrismaClient } from "@heymey/db";
import type { BatchRow, InstitutionRow, InstitutionsStore, InviteRow, PlanRow, SeatRow } from "../application/institutions-service.js";

const day = (d: Date | null) => (d ? d.toISOString().slice(0, 10) : null);
const toDate = (s: string | null | undefined) => (s ? new Date(`${s}T00:00:00.000Z`) : null);

type DbInstitution = { id: string; name: string; type: string; contactName: string; contactEmail: string; contactPhone: string | null; status: string };
const inst = (r: DbInstitution): InstitutionRow => ({ id: r.id, name: r.name, type: r.type as InstitutionRow["type"], contactName: r.contactName, contactEmail: r.contactEmail, contactPhone: r.contactPhone, status: r.status as InstitutionRow["status"] });
const batch = (r: { id: string; institutionId: string; name: string; examCode: string; examDate: Date | null; archivedAt: Date | null }): BatchRow => ({ id: r.id, institutionId: r.institutionId, name: r.name, examCode: r.examCode, examDate: day(r.examDate), archivedAt: r.archivedAt });
const plan = (r: { id: string; institutionId: string; seats: number; startsAt: Date; endsAt: Date; pricePaise: number; status: string; paidVia: string; paymentRef: string | null }): PlanRow => ({ ...r, status: r.status as PlanRow["status"] });
const seat = (r: { id: string; institutionId: string; batchId: string; planId: string; userId: string; status: string; consentAt: Date; consentVersion: string; joinedAt: Date }): SeatRow => ({
  id: r.id, institutionId: r.institutionId, batchId: r.batchId, planId: r.planId, userId: r.userId, status: r.status as SeatRow["status"], consentAt: r.consentAt, consentVersion: r.consentVersion, joinedAt: r.joinedAt,
});

const isUnique = (e: unknown) => e instanceof Prisma.PrismaClientKnownRequestError && e.code === "P2002";

export class PrismaInstitutionsStore implements InstitutionsStore {
  constructor(private readonly prisma: PrismaClient) {}

  async createInstitution(i: Parameters<InstitutionsStore["createInstitution"]>[0]) {
    const { at, ...data } = i;
    return inst(await this.prisma.institution.create({ data: { ...data, createdAt: at } }));
  }
  async institution(id: string) {
    const r = await this.prisma.institution.findUnique({ where: { id } });
    return r ? inst(r) : null;
  }
  async institutions(ids: string[] | null) {
    const rows = await this.prisma.institution.findMany({ where: ids ? { id: { in: ids } } : {}, orderBy: [{ name: "asc" }, { id: "asc" }] });
    return rows.map(inst);
  }
  async updateInstitution(id: string, patch: Partial<Omit<InstitutionRow, "id">>) {
    return inst(await this.prisma.institution.update({ where: { id }, data: patch }));
  }

  async adminInstitutionIds(userId: string) {
    const rows = await this.prisma.institutionAdmin.findMany({ where: { userId, revokedAt: null }, select: { institutionId: true } });
    return rows.map((r) => r.institutionId);
  }
  async isAdminOf(userId: string, institutionId: string) {
    return (await this.prisma.institutionAdmin.count({ where: { userId, institutionId, revokedAt: null } })) > 0;
  }
  async admins(institutionId: string) {
    return this.prisma.institutionAdmin.findMany({ where: { institutionId, revokedAt: null }, select: { userId: true, grantedAt: true }, orderBy: { grantedAt: "asc" } });
  }
  async addAdmin(institutionId: string, userId: string, by: string, at: Date) {
    if (await this.isAdminOf(userId, institutionId)) return false;
    try {
      await this.prisma.institutionAdmin.create({ data: { institutionId, userId, grantedBy: by, grantedAt: at } });
      return true;
    } catch (e) {
      if (isUnique(e)) return false;
      throw e;
    }
  }
  async removeAdmin(institutionId: string, userId: string, at: Date) {
    const r = await this.prisma.institutionAdmin.updateMany({ where: { institutionId, userId, revokedAt: null }, data: { revokedAt: at } });
    return r.count > 0;
  }

  async createBatch(b: Parameters<InstitutionsStore["createBatch"]>[0]) {
    return batch(await this.prisma.batch.create({ data: { institutionId: b.institutionId, name: b.name, examCode: b.examCode, examDate: toDate(b.examDate), createdBy: b.createdBy, createdAt: b.at } }));
  }
  async batch(id: string) {
    const r = await this.prisma.batch.findUnique({ where: { id } });
    return r ? batch(r) : null;
  }
  async batches(institutionId: string) {
    return (await this.prisma.batch.findMany({ where: { institutionId }, orderBy: [{ createdAt: "asc" }, { id: "asc" }] })).map(batch);
  }
  async updateBatch(id: string, patch: { name?: string; examDate?: string | null; archivedAt?: Date | null }) {
    const data: Prisma.BatchUpdateInput = {};
    if (patch.name !== undefined) data.name = patch.name;
    if (patch.examDate !== undefined) data.examDate = toDate(patch.examDate);
    if (patch.archivedAt !== undefined) data.archivedAt = patch.archivedAt;
    return batch(await this.prisma.batch.update({ where: { id }, data }));
  }

  async rotateInvite(i: { batchId: string; code: string; expiresAt: Date | null; by: string; at: Date }) {
    try {
      await this.prisma.$transaction([
        this.prisma.batchInvite.updateMany({ where: { batchId: i.batchId, revokedAt: null }, data: { revokedAt: i.at } }),
        this.prisma.batchInvite.create({ data: { batchId: i.batchId, code: i.code, expiresAt: i.expiresAt, createdBy: i.by, createdAt: i.at } }),
      ]);
      return true;
    } catch (e) {
      if (isUnique(e)) return false;
      throw e;
    }
  }
  async revokeInvites(batchId: string, at: Date) {
    await this.prisma.batchInvite.updateMany({ where: { batchId, revokedAt: null }, data: { revokedAt: at } });
  }
  async liveInvites(batchIds: string[]): Promise<InviteRow[]> {
    if (!batchIds.length) return [];
    return this.prisma.batchInvite.findMany({ where: { batchId: { in: batchIds }, revokedAt: null }, select: { id: true, batchId: true, code: true, expiresAt: true, revokedAt: true } });
  }
  async inviteByCode(code: string): Promise<InviteRow | null> {
    return this.prisma.batchInvite.findUnique({ where: { code }, select: { id: true, batchId: true, code: true, expiresAt: true, revokedAt: true } });
  }

  async createPlan(p: Parameters<InstitutionsStore["createPlan"]>[0]) {
    const { at, ...data } = p;
    return plan(await this.prisma.seatPlan.create({ data: { ...data, createdAt: at } }));
  }
  async plan(id: string) {
    const r = await this.prisma.seatPlan.findUnique({ where: { id } });
    return r ? plan(r) : null;
  }
  async planByPaymentRef(ref: string) {
    const r = await this.prisma.seatPlan.findFirst({ where: { paymentRef: ref, paidVia: "razorpay" } });
    return r ? plan(r) : null;
  }
  async activatePlan(id: string, startsAt: Date, endsAt: Date) {
    const r = await this.prisma.seatPlan.updateMany({ where: { id, status: "pending" }, data: { status: "active", startsAt, endsAt } });
    return r.count > 0;
  }
  async plans(institutionId: string) {
    return (await this.prisma.seatPlan.findMany({ where: { institutionId }, orderBy: [{ startsAt: "desc" }, { id: "asc" }] })).map(plan);
  }
  async cancelPlan(id: string, at: Date) {
    const r = await this.prisma.seatPlan.updateMany({ where: { id, status: { in: ["active", "pending"] } }, data: { status: "cancelled", cancelledAt: at } });
    return r.count > 0;
  }

  async seatsUsed(planIds: string[]) {
    const out = new Map<string, number>();
    if (!planIds.length) return out;
    const rows = await this.prisma.seat.groupBy({ by: ["planId"], where: { planId: { in: planIds }, status: "active" }, _count: { _all: true } });
    for (const r of rows) out.set(r.planId, r._count._all);
    return out;
  }
  async learnersIn(batchIds: string[]) {
    const out = new Map<string, number>();
    if (!batchIds.length) return out;
    const rows = await this.prisma.seat.groupBy({ by: ["batchId"], where: { batchId: { in: batchIds }, status: "active" }, _count: { _all: true } });
    for (const r of rows) out.set(r.batchId, r._count._all);
    return out;
  }

  async claimSeat(s: { userId: string; institutionId: string; batchId: string; consentVersion: string; at: Date }) {
    try {
      return await this.prisma.$transaction(async (tx) => {
        // Lock the candidate plans so two learners joining at once cannot both take the last seat.
        const locked = await tx.$queryRaw<{ id: string }[]>`
          SELECT "id"::text AS id FROM "SeatPlan"
          WHERE "institutionId" = ${s.institutionId}::uuid AND "status" = 'active' AND "startsAt" <= ${s.at} AND "endsAt" > ${s.at}
          ORDER BY "endsAt" ASC, "id" ASC FOR UPDATE`;
        for (const { id } of locked) {
          const p = await tx.seatPlan.findUniqueOrThrow({ where: { id } });
          const used = await tx.seat.count({ where: { planId: id, status: "active" } });
          if (used >= p.seats) continue;
          const created = await tx.seat.create({
            data: { institutionId: s.institutionId, batchId: s.batchId, planId: id, userId: s.userId, consentAt: s.at, consentVersion: s.consentVersion, joinedAt: s.at },
          });
          return { seat: seat(created), plan: plan(p) };
        }
        return "no_seats" as const;
      });
    } catch (e) {
      if (isUnique(e)) return "already" as const;
      throw e;
    }
  }
  async seat(id: string) {
    const r = await this.prisma.seat.findUnique({ where: { id } });
    return r ? seat(r) : null;
  }
  async activeSeatOf(userId: string) {
    const r = await this.prisma.seat.findFirst({ where: { userId, status: "active" } });
    return r ? seat(r) : null;
  }
  async activeSeatsOfBatch(batchId: string) {
    return (await this.prisma.seat.findMany({ where: { batchId, status: "active" }, orderBy: { id: "asc" } })).map(seat);
  }
  async activeSeatsOfPlan(planId: string) {
    return (await this.prisma.seat.findMany({ where: { planId, status: "active" }, orderBy: { id: "asc" } })).map(seat);
  }
  async endSeat(id: string, status: "left" | "removed", reason: string, by: string | null, at: Date) {
    const r = await this.prisma.seat.updateMany({ where: { id, status: "active" }, data: { status, endedAt: at, endedBy: by, endReason: reason } });
    return r.count > 0;
  }
  async overdueSeats(now: Date, limit: number) {
    const rows = await this.prisma.seat.findMany({
      where: { status: "active", plan: { OR: [{ status: "cancelled" }, { endsAt: { lte: now } }] } },
      include: { plan: { select: { status: true } } },
      orderBy: { id: "asc" },
      take: limit,
    });
    return rows.map((r) => ({ seat: seat(r), reason: (r.plan.status === "cancelled" ? "plan_cancelled" : "plan_ended") as "plan_cancelled" | "plan_ended" }));
  }
}
