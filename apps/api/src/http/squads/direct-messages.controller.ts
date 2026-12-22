import { Body, Controller, Delete, Get, HttpCode, Inject, Param, Post, Query, Req } from "@nestjs/common";
import {
  ChatImageUploadBody,
  ChatReactBody,
  DeleteMessageBody,
  DirectChatSettingsBody,
  DirectPinBody,
  StarBody,
  DirectMessagesQuery,
  OpenDirectChatBody,
  ReportChatBody,
  SendDirectMessageBody,
  z,
} from "@heymey/contracts";
import type { DirectMessagesApi, DirectMessageView } from "@heymey/domain/modules/squads";
import { type HmRequest, requireAuth } from "../../platform/request-context.js";
import { parse } from "../../platform/zod.js";
import { DIRECT_MESSAGES_API } from "../../platform/tokens.js";

const Uuid = z.uuid();
const iso = (d: Date | null) => (d ? d.toISOString() : null);

const message = (m: DirectMessageView) => ({ ...m, createdAt: m.createdAt.toISOString(), expiresAt: iso(m.expiresAt) });
const ok = { ok: true };

/** One-to-one messages (r29). Thin: who may message whom, encryption, timers and moderation live in the squads module. */
@Controller()
export class DirectMessagesController {
  constructor(@Inject(DIRECT_MESSAGES_API) private readonly dm: DirectMessagesApi) {}

  @Get("v1/chats/direct")
  async chats(@Req() req: HmRequest) {
    const r = await this.dm.chats(requireAuth(req).userId);
    return {
      totalUnread: r.totalUnread,
      items: r.items.map((i) => ({ ...i, last: i.last ? { ...i.last, createdAt: i.last.createdAt.toISOString() } : null })),
    };
  }

  @Post("v1/chats/direct")
  @HttpCode(200)
  open(@Req() req: HmRequest, @Body() body: unknown) {
    return this.dm.open(requireAuth(req).userId, parse(OpenDirectChatBody, body).userId);
  }

  @Get("v1/chats/direct/:chatId/messages")
  async messages(@Req() req: HmRequest, @Param("chatId") id: string, @Query() query: unknown) {
    const q = parse(DirectMessagesQuery, query);
    const r = await this.dm.messages(requireAuth(req).userId, parse(Uuid, id), q.after ? new Date(q.after) : null);
    return {
      ...r,
      items: r.items.map(message),
      pinned: r.pinned ? message(r.pinned) : null,
      presence: { online: r.presence.online, lastSeenAt: iso(r.presence.lastSeenAt) },
    };
  }

  @Post("v1/chats/direct/:chatId/messages")
  @HttpCode(200)
  async send(@Req() req: HmRequest, @Param("chatId") id: string, @Body() body: unknown) {
    const b = parse(SendDirectMessageBody, body);
    return message(
      await this.dm.send(requireAuth(req).userId, parse(Uuid, id), {
        body: b.body,
        replyToId: b.replyToId ?? null,
        imageId: b.imageId ?? null,
        forwarded: b.forwarded === true,
      }),
    );
  }

  @Post("v1/chats/direct/:chatId/images")
  @HttpCode(200)
  async imageUpload(@Req() req: HmRequest, @Param("chatId") id: string, @Body() body: unknown) {
    const r = await this.dm.imageUploadUrl(requireAuth(req).userId, parse(Uuid, id), parse(ChatImageUploadBody, body).contentType);
    return { ...r, expiresAt: r.expiresAt.toISOString() };
  }

  @Post("v1/chats/direct/:chatId/pin")
  @HttpCode(200)
  pin(@Req() req: HmRequest, @Param("chatId") id: string, @Body() body: unknown) {
    return this.dm.pin(requireAuth(req).userId, parse(Uuid, id), parse(DirectPinBody, body).messageId);
  }

  @Post("v1/chats/direct/messages/:messageId/react")
  @HttpCode(200)
  async react(@Req() req: HmRequest, @Param("messageId") id: string, @Body() body: unknown) {
    await this.dm.react(requireAuth(req).userId, parse(Uuid, id), parse(ChatReactBody, body).emoji);
    return ok;
  }

  @Post("v1/chats/direct/messages/:messageId/star")
  @HttpCode(200)
  async star(@Req() req: HmRequest, @Param("messageId") id: string, @Body() body: unknown) {
    await this.dm.star(requireAuth(req).userId, parse(Uuid, id), parse(StarBody, body).starred);
    return ok;
  }

  @Post("v1/chats/direct/messages/:messageId/delete")
  @HttpCode(200)
  async deleteMessage(@Req() req: HmRequest, @Param("messageId") id: string, @Body() body: unknown) {
    await this.dm.deleteMessage(requireAuth(req).userId, parse(Uuid, id), parse(DeleteMessageBody, body).scope);
    return ok;
  }

  @Post("v1/chats/direct/:chatId/read")
  @HttpCode(200)
  read(@Req() req: HmRequest, @Param("chatId") id: string) {
    return this.dm.markRead(requireAuth(req).userId, parse(Uuid, id));
  }

  @Post("v1/chats/direct/:chatId/settings")
  @HttpCode(200)
  settings(@Req() req: HmRequest, @Param("chatId") id: string, @Body() body: unknown) {
    return this.dm.settings(requireAuth(req).userId, parse(Uuid, id), parse(DirectChatSettingsBody, body));
  }

  @Delete("v1/chats/direct/:chatId")
  remove(@Req() req: HmRequest, @Param("chatId") id: string) {
    return this.dm.remove(requireAuth(req).userId, parse(Uuid, id));
  }

  @Post("v1/chats/direct/messages/:messageId/report")
  @HttpCode(200)
  async report(@Req() req: HmRequest, @Param("messageId") id: string, @Body() body: unknown) {
    const b = parse(ReportChatBody, body);
    await this.dm.report(requireAuth(req).userId, parse(Uuid, id), b.reason, b.note ?? null);
    return { ok: true };
  }
}
