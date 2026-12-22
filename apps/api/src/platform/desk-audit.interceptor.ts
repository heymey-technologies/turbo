import { type CallHandler, type ExecutionContext, Inject, Injectable, Logger, type NestInterceptor } from "@nestjs/common";
import type { AuditApi } from "@heymey/domain/modules/audit";
import { type Observable, tap } from "rxjs";
import { AUDIT_API } from "./tokens.js";
import { actorOf, type HmRequest } from "./request-context.js";

/** "refundFinancePayment" -> "refund_finance_payment". */
export const snakeOf = (operationId: string) =>
  operationId
    .replace(/([a-z0-9])([A-Z])/g, "$1_$2")
    .replace(/[^a-zA-Z0-9]+/g, "_")
    .toLowerCase();

/**
 * Safety net: every successful Desk write leaves an audit row. Routes that already write their own, richer row (with
 * before and after) are left alone: this adds a row only when the request wrote none. It never records the body, so no
 * personal data or secret can end up here, and a failure to write never fails the staff member's action.
 */
@Injectable()
export class DeskWriteAuditInterceptor implements NestInterceptor {
  private readonly log = new Logger("desk-audit");

  constructor(@Inject(AUDIT_API) private readonly audit: AuditApi) {}

  intercept(context: ExecutionContext, next: CallHandler): Observable<unknown> {
    const req = context.switchToHttp().getRequest<HmRequest>();
    const route = req.hmRoute;
    if (!route || route.auth !== "desk" || String(route.method).toLowerCase() === "get") return next.handle();
    return next.handle().pipe(
      tap(() => {
        const requestId = String(req.id);
        if (this.audit.wasRecorded?.(requestId)) return;
        const op = route.operationId ?? "write";
        void this.audit
          .record({ actor: actorOf(req), action: `desk.${snakeOf(op)}`, target: `route:${op}`, after: { path: route.path } })
          .catch(() => this.log.warn(`could not write the safety-net audit row for ${op}`));
      }),
    );
  }
}
