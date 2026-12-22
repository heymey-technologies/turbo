import { DESK_ROLES, type Role } from "@heymey/contracts";
import type { PrismaClient } from "@heymey/db";
import type { StaffAccessRepository } from "../application/staff-access.js";

export class PrismaStaffAccess implements StaffAccessRepository {
  constructor(private readonly prisma: PrismaClient) {}

  async matrix(): Promise<Map<string, Set<string>>> {
    const rows = await this.prisma.rolePermission.findMany({ select: { role: true, permission: true } });
    const out = new Map<string, Set<string>>();
    for (const r of rows) out.set(String(r.role), (out.get(String(r.role)) ?? new Set<string>()).add(r.permission));
    return out;
  }

  async replacePermissions(role: Role, keys: readonly string[], by: string | null, at: Date): Promise<void> {
    await this.prisma.$transaction([
      this.prisma.rolePermission.deleteMany({ where: { role } }),
      this.prisma.rolePermission.createMany({ data: keys.map((permission) => ({ role, permission, updatedBy: by, updatedAt: at })) }),
    ]);
  }

  async activeAdminIds(): Promise<string[]> {
    const rows = await this.prisma.roleAssignment.findMany({ where: { role: "ADMIN", revokedAt: null }, select: { userId: true } });
    const ids = [...new Set(rows.map((r) => r.userId))];
    const off = await this.prisma.staffAccess.findMany({ where: { userId: { in: ids } }, select: { userId: true } });
    const disabled = new Set(off.map((o) => o.userId));
    return ids.filter((id) => !disabled.has(id));
  }

  async disabledAmong(userIds: readonly string[]) {
    const rows = await this.prisma.staffAccess.findMany({ where: { userId: { in: [...userIds] } } });
    return new Map(rows.map((r) => [r.userId, { at: r.disabledAt, reason: r.reason }]));
  }

  async setDisabled(userId: string, by: string, at: Date, reason: string | null): Promise<boolean> {
    const existing = await this.prisma.staffAccess.findUnique({ where: { userId } });
    if (existing) return false;
    await this.prisma.staffAccess.create({ data: { userId, disabledAt: at, disabledBy: by, reason } });
    return true;
  }

  async clearDisabled(userId: string): Promise<boolean> {
    const r = await this.prisma.staffAccess.deleteMany({ where: { userId } });
    return r.count > 0;
  }

  async holdsDeskRole(userId: string): Promise<boolean> {
    return (await this.prisma.roleAssignment.count({ where: { userId, revokedAt: null, role: { in: [...DESK_ROLES] } } })) > 0;
  }
}
