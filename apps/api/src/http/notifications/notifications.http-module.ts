import { Global, Logger, Module } from "@nestjs/common";
import type { PrismaClient } from "@heymey/db";
import { createNotificationsModule, FcmPushSender, parseServiceAccount, type PushSender } from "@heymey/domain/modules/notifications";
import type { UsersApi } from "@heymey/domain/modules/users";
import type { Clock, SettingsPort } from "@heymey/domain/shared";
import type { ApiEnv } from "../../platform/env.js";
import { CLOCK, ENV, NOTIFICATIONS_API, PRISMA, SETTINGS, USERS_API } from "../../platform/tokens.js";
import { NotificationsController } from "./notifications.controller.js";

/**
 * HTTP adapter for the `notifications` module (BOLT-0014). Owner: backend.
 * The users API fills the OffersConsentReader port (`notifications` lists `users` in module.json).
 * r23: planned nudges are pushed straight from the notify-plan job through FCM HTTP v1 when FCM_PROJECT_ID and
 * FCM_SERVICE_ACCOUNT_JSON are set; without them push is off (one "push disabled" log line, ids only) and nudges reach
 * the in-app inbox only.
 */
export function pushSenderFrom(env: Pick<ApiEnv, "FCM_PROJECT_ID" | "FCM_SERVICE_ACCOUNT_JSON">, clock: Clock, log: (line: string) => void): PushSender | undefined {
  const account = parseServiceAccount(env.FCM_SERVICE_ACCOUNT_JSON);
  if (!env.FCM_PROJECT_ID || !account) {
    log("push disabled: FCM_PROJECT_ID or FCM_SERVICE_ACCOUNT_JSON not set; nudges go to the in-app inbox only");
    return undefined;
  }
  return new FcmPushSender(env.FCM_PROJECT_ID, account, (url, init) => fetch(url, init), () => clock.now().getTime());
}

@Global()
@Module({
  controllers: [NotificationsController],
  providers: [
    {
      provide: NOTIFICATIONS_API,
      inject: [PRISMA, CLOCK, USERS_API, ENV, SETTINGS],
      useFactory: (prisma: PrismaClient, clock: Clock, users: UsersApi, env: ApiEnv, settings: SettingsPort) => {
        const sender = pushSenderFrom(env, clock, (line) => new Logger("notifications").warn(line));
        return createNotificationsModule({
          prisma,
          clock,
          settings,
          ...(sender ? { sender } : {}),
          consent: {
            offersGranted: async (userId) =>
              (await users.getConsents(userId)).choices.some((c) => c.purpose === "offers_email" && c.granted),
          },
        });
      },
    },
  ],
  exports: [NOTIFICATIONS_API],
})
export class NotificationsHttpModule {}
