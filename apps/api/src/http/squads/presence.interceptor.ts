import type { CallHandler, ExecutionContext, NestInterceptor } from "@nestjs/common";
import { Inject, Injectable } from "@nestjs/common";
import type { ChatApi } from "@heymey/domain/modules/squads";
import type { Observable } from "rxjs";
import type { HmRequest } from "../../platform/request-context.js";
import type { Clock } from "@heymey/domain/shared";
import { CHAT_API, CLOCK } from "../../platform/tokens.js";

const SKIP_BEFORE_NEXT_WRITE_MS = 60_000;

/**
 * "Last seen" comes from signed-in activity (r30). One cheap guarded write per person per minute: this instance
 * remembers who it wrote for, and the store only writes when the stored time is older than a minute anyway.
 * A failure here never affects the request.
 */
@Injectable()
export class PresenceInterceptor implements NestInterceptor {
  private readonly lastWrite = new Map<string, number>();

  constructor(@Inject(CHAT_API) private readonly chat: ChatApi, @Inject(CLOCK) private readonly clock: Clock) {}

  intercept(context: ExecutionContext, next: CallHandler): Observable<unknown> {
    const req = context.switchToHttp().getRequest<HmRequest>();
    const userId = req.auth?.userId;
    if (userId && !req.auth?.isMinor) {
      const now = this.clock.now().getTime();
      if (now - (this.lastWrite.get(userId) ?? 0) >= SKIP_BEFORE_NEXT_WRITE_MS) {
        this.lastWrite.set(userId, now);
        if (this.lastWrite.size > 5000) this.lastWrite.clear();
        void this.chat.touch(userId).catch(() => undefined);
      }
    }
    return next.handle();
  }
}
