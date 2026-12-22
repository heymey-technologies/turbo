import { DESK_ROLES, type Role } from "@heymey/contracts";
import type { PrismaClient } from "@heymey/db";
import type { RoleRepository } from "../application/roles-service.js";
import { isRole } from "../domain/roles.js";

export class PrismaRoleRepository implements RoleRepository {
  constructor(
    private readonly prisma: PrismaClient,
    private readonly now: () => Date = () => new Date(),
  ) {}

  async activeRoles(userId: string): Promise<Role[]> {
    const rows = await this.prisma.roleAssignment.findMany({ where: { userId, revokedAt: null }, select: { role: true } });
    const roles = rows.map((r) => String(r.role)).filter(isRole);
    // A staff member switched off in Desk keeps their account but none of their Desk roles.
    if (!roles.some((r) => DESK_ROLES.includes(r))) return roles;
    const off = await this.prisma.staffAccess.findUnique({ where: { userId }, select: { userId: true } });
    return off ? roles.filter((r) => !DESK_ROLES.includes(r)) : roles;
  }

  async grantIfAbsent(input: { userId: string; role: Role; grantedBy: string; scopeId?: string | null }): Promise<boolean> {
    // Serialised per user so two concurrent grants of the same role cannot both insert.
    return this.prisma.$transaction(async (tx) => {
      await tx.$executeRaw`SELECT pg_advisory_xact_lock(hashtext(${`role:${input.userId}`}))`;
      const existing = await tx.roleAssignment.findFirst({
        where: { userId: input.userId, role: input.role, revokedAt: null, scopeId: input.scopeId ?? null },
        select: { id: true },
      });
      if (existing) return false;
      await tx.roleAssignment.create({
        data: { userId: input.userId, role: input.role, grantedBy: input.grantedBy, scopeId: input.scopeId ?? null },
      });
      return true;
    });
  }

  async listStaff(deskRoles: readonly Role[]) {
    const rows = await this.prisma.roleAssignment.findMany({
      where: { revokedAt: null, role: { in: [...deskRoles] } },
      select: { userId: true, role: true, grantedAt: true },
      orderBy: { grantedAt: "asc" },
    });
    const ids = [...new Set(rows.map((r) => r.userId))];
    const users = await this.prisma.user.findMany({ where: { id: { in: ids }, deletedAt: null }, select: { id: true, email: true } });
    const email = new Map(users.map((u) => [u.id, u.email]));
    const byUser = new Map<string, { role: Role; grantedAt: Date }[]>();
    for (const r of rows) {
      if (!email.has(r.userId) || !isRole(String(r.role))) continue;
      const list = byUser.get(r.userId) ?? [];
      if (!list.some((x) => x.role === r.role)) list.push({ role: r.role as Role, grantedAt: r.grantedAt });
      byUser.set(r.userId, list);
    }
    return [...byUser].map(([userId, roles]) => ({ userId, email: email.get(userId) ?? null, roles }));
  }

  async findUserByEmail(email: string): Promise<{ id: string; isMinor: boolean } | null> {
    const found = await this.prisma.user.findUnique({ where: { email }, select: { id: true, deletedAt: true, minorUntil: true } });
    if (!found || found.deletedAt) return null;
    return { id: found.id, isMinor: found.minorUntil !== null && found.minorUntil.getTime() > this.now().getTime() };
  }

  async revoke(userId: string, role: Role, at: Date): Promise<boolean> {
    const r = await this.prisma.roleAssignment.updateMany({ where: { userId, role, revokedAt: null }, data: { revokedAt: at } });
    return r.count > 0;
  }

  async countActive(role: Role): Promise<number> {
    const rows = await this.prisma.roleAssignment.findMany({ where: { role, revokedAt: null }, select: { userId: true } });
    const ids = [...new Set(rows.map((r) => r.userId))];
    if (!ids.length) return 0;
    const off = await this.prisma.staffAccess.count({ where: { userId: { in: ids } } });
    return ids.length - off;
  }
}
