import { Controller, Get, Header, Inject, Req } from "@nestjs/common";
import { DomainError } from "@heymey/domain/shared";
import { type HmRequest, requireAuth } from "../../platform/request-context.js";
import type { EmailUsageSource } from "../../platform/email-log.js";
import { EMAIL_USAGE } from "../../platform/tokens.js";

/**
 * Desk "Email and OTP usage": how many emails and codes went through Brevo and SMTP, quota left, abuse guard numbers and
 * the latest failures. ADMIN only, checked before anything is read. Counts and codes only: never an address, a code or a key.
 */
@Controller()
export class EmailUsageController {
  constructor(@Inject(EMAIL_USAGE) private readonly usage: EmailUsageSource) {}

  @Get("v1/desk/admin/email-usage")
  @Header("Cache-Control", "private, no-store")
  @Header("Vary", "Authorization")
  async emailUsage(@Req() req: HmRequest) {
    const auth = requireAuth(req);
    if (!auth.roles.includes("ADMIN")) throw new DomainError("FORBIDDEN");
    return this.usage.report();
  }
}
