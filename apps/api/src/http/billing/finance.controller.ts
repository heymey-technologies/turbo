import { Body, Controller, Get, HttpCode, Inject, Param, Post, Query, Req } from "@nestjs/common";
import { FinancePaymentsQuery, FinanceRangeQuery, RefundBody, z } from "@heymey/contracts";
import type { AuditApi } from "@heymey/domain/modules/audit";
import { refundDecision, type FinanceDeskApi, type FinancePaymentRow } from "@heymey/domain/modules/billing";
import type { RolesApi } from "@heymey/domain/modules/roles";
import type { Clock } from "@heymey/domain/shared";
import { requirePermission } from "../../platform/permission.js";
import { actorOf, type HmRequest } from "../../platform/request-context.js";
import { parse } from "../../platform/zod.js";
import { AUDIT_API, CLOCK, FINANCE_DESK_API, ROLES_API } from "../../platform/tokens.js";

const Uuid = z.uuid();
const DAY_MS = 24 * 3600 * 1000;
const iso = (d: Date | null) => (d ? d.toISOString() : null);

function view(p: FinancePaymentRow) {
  return {
    id: p.id,
    userId: p.userId,
    email: p.email,
    productId: p.productId,
    productTitle: p.productTitle,
    productKind: p.productKind,
    orderId: p.orderId,
    paymentId: p.paymentId,
    amountPaise: p.amountPaise,
    refundedPaise: p.refundedPaise,
    status: p.status,
    createdAt: p.createdAt.toISOString(),
    paidAt: iso(p.paidAt),
    invoiceNumber: p.invoiceNumber,
  };
}

/**
 * Desk Finance (r22). FINANCE or ADMIN through the role permission matrix, checked on the server. Razorpay keys are used
 * only inside the billing module; nothing here returns a key, a secret or a raw gateway response.
 */
@Controller()
export class FinanceController {
  constructor(
    @Inject(FINANCE_DESK_API) private readonly finance: FinanceDeskApi,
    @Inject(ROLES_API) private readonly roles: RolesApi,
    @Inject(AUDIT_API) private readonly audit: AuditApi,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  private range(q: { from?: string | undefined; to?: string | undefined }) {
    const to = q.to ? new Date(q.to) : this.clock.now();
    const from = q.from ? new Date(q.from) : new Date(to.getTime() - 30 * DAY_MS);
    return { from, to };
  }

  @Get("v1/desk/finance/payments")
  async payments(@Req() req: HmRequest, @Query() query: unknown) {
    await requirePermission(this.roles, req, "finance.view");
    const q = parse(FinancePaymentsQuery, query);
    const page = await this.finance.list({
      status: q.status ?? null,
      plan: q.plan ?? null,
      from: q.from ? new Date(q.from) : null,
      to: q.to ? new Date(q.to) : null,
      before: q.before ?? null,
      limit: q.limit,
    });
    return { items: page.items.map(view), nextBefore: page.nextBefore };
  }

  @Get("v1/desk/finance/payments/:purchaseId")
  async detail(@Req() req: HmRequest, @Param("purchaseId") id: string) {
    const auth = await requirePermission(this.roles, req, "finance.view");
    const d = await this.finance.detail(parse(Uuid, id));
    const p = d.payment;
    const hint = refundDecision({
      status: p.status,
      productKind: p.productKind,
      paymentId: p.paymentId,
      paidPaise: p.amountPaise,
      alreadyRefundedPaise: d.refunds.filter((r) => r.status !== "failed").reduce((s, r) => s + r.amountPaise, 0),
      reason: "duplicate_charge",
      amountPaise: null,
      actorIsAdmin: auth.roles.includes("ADMIN"),
    });
    return {
      payment: view(p),
      invoice: d.invoice,
      entitlement: d.entitlement
        ? { kind: d.entitlement.kind, startsAt: d.entitlement.startsAt.toISOString(), endsAt: iso(d.entitlement.endsAt), revokedAt: iso(d.entitlement.revokedAt) }
        : null,
      subscription: d.subscription,
      refunds: d.refunds.map((r) => ({ id: r.id, amountPaise: r.amountPaise, reason: r.reason, note: r.note, status: r.status, razorpayRefundId: r.razorpayRefundId, createdAt: r.createdAt.toISOString() })),
      refundHint: hint.ok
        ? "This payment can be refunded. Pick the reason that fits."
        : p.productKind === "sparks" && p.status === "paid"
          ? "Sparks are not refundable once added, unless the law requires it."
          : hint.reason,
    };
  }

  @Post("v1/desk/finance/payments/:purchaseId/refund")
  @HttpCode(200)
  async refund(@Req() req: HmRequest, @Param("purchaseId") id: string, @Body() body: unknown) {
    const auth = await requirePermission(this.roles, req, "finance.refund");
    const b = parse(RefundBody, body);
    return this.finance.refund(actorOf(req), auth.roles.includes("ADMIN"), { purchaseId: parse(Uuid, id), amountPaise: b.amountPaise ?? null, reason: b.reason, note: b.note });
  }

  @Get("v1/desk/finance/summary")
  async summary(@Req() req: HmRequest, @Query() query: unknown) {
    await requirePermission(this.roles, req, "finance.view");
    const { from, to } = this.range(parse(FinanceRangeQuery, query));
    const s = await this.finance.summary(from, to);
    return { from: from.toISOString(), to: to.toISOString(), count: s.count, grossPaise: s.grossPaise, refundedPaise: s.refundedPaise, keptPaise: s.keptPaise, lines: s.lines };
  }

  @Get("v1/desk/finance/attention")
  async attention(@Req() req: HmRequest) {
    await requirePermission(this.roles, req, "finance.view");
    const items = await this.finance.attention();
    return { items: items.map((i) => ({ ...i, at: i.at.toISOString() })) };
  }

  @Get("v1/desk/finance/reconciliation")
  async reconciliation(@Req() req: HmRequest, @Query() query: unknown) {
    await requirePermission(this.roles, req, "finance.view");
    const { from, to } = this.range(parse(FinanceRangeQuery, query));
    return this.finance.reconciliation(from, to);
  }

  @Get("v1/desk/finance/export")
  async export(@Req() req: HmRequest, @Query() query: unknown) {
    await requirePermission(this.roles, req, "finance.export");
    const { from, to } = this.range(parse(FinanceRangeQuery, query));
    const out = await this.finance.exportCsv(from, to);
    await this.audit.record({ actor: actorOf(req), action: "finance.export", target: "payments:csv", after: { rows: out.rows, from: from.toISOString(), to: to.toISOString() } });
    return { filename: `heymey-payments-${from.toISOString().slice(0, 10)}-to-${to.toISOString().slice(0, 10)}.csv`, rows: out.rows, csv: out.csv };
  }
}
