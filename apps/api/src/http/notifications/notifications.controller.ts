import { Body, Controller, Delete, Get, HttpCode, Inject, Param, Post, Put, Query, Req } from "@nestjs/common";
import { NoticesQuery, PutAlertSettingsBody, RegisterPushTokenBody, z } from "@heymey/contracts";
import type { NotificationsApi } from "@heymey/domain/modules/notifications";
import { type HmRequest, requireAuth } from "../../platform/request-context.js";
import { parse } from "../../platform/zod.js";
import type { UsersApi } from "@heymey/domain/modules/users";
import { NOTIFICATIONS_API, USERS_API } from "../../platform/tokens.js";

const DeviceId = z.string().min(8).max(128);

/** Push tokens + alert settings (blueprint §17.1 step 11, §19.8 Q78, §6). Thin: contract parse -> one use case. */
@Controller()
export class NotificationsController {
  constructor(
    @Inject(NOTIFICATIONS_API) private readonly notifications: NotificationsApi,
    @Inject(USERS_API) private readonly users: UsersApi,
  ) {}

  @Post("v1/me/push-tokens")
  @HttpCode(200)
  register(@Req() req: HmRequest, @Body() body: unknown) {
    const auth = requireAuth(req);
    return this.notifications.registerToken(auth.userId, parse(RegisterPushTokenBody, body), auth.deviceId);
  }

  @Delete("v1/me/push-tokens/:deviceId")
  @HttpCode(200)
  remove(@Req() req: HmRequest, @Param("deviceId") deviceId: string) {
    return this.notifications.deleteToken(requireAuth(req).userId, parse(DeviceId, deviceId));
  }

  @Get("v1/me/notices")
  async notices(@Req() req: HmRequest, @Query() query: unknown) {
    const q = parse(NoticesQuery, query);
    const page = await this.notifications.notices(requireAuth(req).userId, { cursor: q.cursor ?? null, limit: q.limit, all: q.all === "true" });
    // Each row carries the actor's avatar seed so the app can draw the person, not a generic icon.
    const actors = [...new Set(page.items.flatMap((i) => (i.actorId ? [i.actorId] : [])))];
    const keys = new Map(await Promise.all(actors.map(async (id) => [id, (await this.users.getById(id))?.avatarKey ?? null] as const)));
    return { ...page, items: page.items.map((i) => ({ ...i, actorAvatarKey: i.actorId ? (keys.get(i.actorId) ?? null) : null })) };
  }

  @Post("v1/me/notices/:noticeId/open")
  @HttpCode(200)
  open(@Req() req: HmRequest, @Param("noticeId") noticeId: string) {
    return this.notifications.openNotice(requireAuth(req).userId, parse(z.uuid(), noticeId));
  }

  @Post("v1/me/notices/read")
  @HttpCode(200)
  readNotices(@Req() req: HmRequest) {
    return this.notifications.markNoticesRead(requireAuth(req).userId);
  }

  @Get("v1/me/alert-settings")
  get(@Req() req: HmRequest) {
    return this.notifications.getSettings(requireAuth(req).userId);
  }

  @Put("v1/me/alert-settings")
  @HttpCode(200)
  put(@Req() req: HmRequest, @Body() body: unknown) {
    return this.notifications.putSettings(requireAuth(req).userId, parse(PutAlertSettingsBody, body));
  }
}
