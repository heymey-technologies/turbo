import { Body, Controller, Get, HttpCode, Inject, Param, Post, Query, Req } from "@nestjs/common";
import {
  AddSquadMembersBody,
  ChatImageUploadBody,
  ChatPresenceQuery,
  ChatPrivacyBody,
  ChatReactBody,
  DeleteMessageBody,
  ForwardBody,
  MuteSquadBody,
  PinMessageBody,
  SetSquadAdminBody,
  ShareToChatBody,
  StarBody,
  UpdateSquadInfoBody,
  z,
} from "@heymey/contracts";
import type { ChatApi, ChatView } from "@heymey/domain/modules/squads";
import { type HmRequest, requireAuth } from "../../platform/request-context.js";
import { parse } from "../../platform/zod.js";
import { CHAT_API } from "../../platform/tokens.js";

const Uuid = z.uuid();
const ok = { ok: true } as const;

/** One view row on the wire: dates as ISO strings. */
export function chatView(m: ChatView) {
  return { ...m, createdAt: m.createdAt.toISOString() };
}

/**
 * WhatsApp-style squad chat (r30). Thin: every rule (who is admin, the delete window, receipts, privacy, the text
 * filter) lives in the squads module.
 */
@Controller()
export class ChatController {
  constructor(@Inject(CHAT_API) private readonly chat: ChatApi) {}

  @Post("v1/squads/:squadId/info")
  @HttpCode(200)
  async info(@Req() req: HmRequest, @Param("squadId") id: string, @Body() body: unknown) {
    await this.chat.updateInfo(requireAuth(req).userId, parse(Uuid, id), parse(UpdateSquadInfoBody, body));
    return ok;
  }

  @Post("v1/squads/:squadId/members")
  @HttpCode(200)
  addMembers(@Req() req: HmRequest, @Param("squadId") id: string, @Body() body: unknown) {
    return this.chat.addMembers(requireAuth(req).userId, parse(Uuid, id), parse(AddSquadMembersBody, body).userIds);
  }

  @Post("v1/squads/:squadId/members/:userId/remove")
  @HttpCode(200)
  async remove(@Req() req: HmRequest, @Param("squadId") id: string, @Param("userId") target: string) {
    await this.chat.removeMember(requireAuth(req).userId, parse(Uuid, id), parse(Uuid, target));
    return ok;
  }

  @Post("v1/squads/:squadId/members/:userId/admin")
  @HttpCode(200)
  async admin(@Req() req: HmRequest, @Param("squadId") id: string, @Param("userId") target: string, @Body() body: unknown) {
    await this.chat.setAdmin(requireAuth(req).userId, parse(Uuid, id), parse(Uuid, target), parse(SetSquadAdminBody, body).admin);
    return ok;
  }

  @Post("v1/squads/:squadId/delete")
  @HttpCode(200)
  async deleteSquad(@Req() req: HmRequest, @Param("squadId") id: string) {
    await this.chat.deleteSquad(requireAuth(req).userId, parse(Uuid, id));
    return ok;
  }

  @Post("v1/squads/:squadId/mute")
  @HttpCode(200)
  async mute(@Req() req: HmRequest, @Param("squadId") id: string, @Body() body: unknown) {
    await this.chat.setMuted(requireAuth(req).userId, parse(Uuid, id), parse(MuteSquadBody, body).muted);
    return ok;
  }

  @Post("v1/squads/:squadId/pin")
  @HttpCode(200)
  async pin(@Req() req: HmRequest, @Param("squadId") id: string, @Body() body: unknown) {
    await this.chat.pin(requireAuth(req).userId, parse(Uuid, id), parse(PinMessageBody, body).messageId);
    return ok;
  }

  @Post("v1/squads/:squadId/images")
  @HttpCode(200)
  async imageUpload(@Req() req: HmRequest, @Param("squadId") id: string, @Body() body: unknown) {
    const r = await this.chat.imageUploadUrl(requireAuth(req).userId, parse(Uuid, id), parse(ChatImageUploadBody, body).contentType);
    return { ...r, expiresAt: r.expiresAt.toISOString() };
  }

  @Post("v1/squads/messages/:messageId/react")
  @HttpCode(200)
  async react(@Req() req: HmRequest, @Param("messageId") id: string, @Body() body: unknown) {
    await this.chat.react(requireAuth(req).userId, parse(Uuid, id), parse(ChatReactBody, body).emoji);
    return ok;
  }

  @Post("v1/squads/messages/:messageId/star")
  @HttpCode(200)
  async star(@Req() req: HmRequest, @Param("messageId") id: string, @Body() body: unknown) {
    await this.chat.star(requireAuth(req).userId, parse(Uuid, id), parse(StarBody, body).starred);
    return ok;
  }

  @Post("v1/squads/messages/:messageId/delete")
  @HttpCode(200)
  async deleteMessage(@Req() req: HmRequest, @Param("messageId") id: string, @Body() body: unknown) {
    await this.chat.deleteMessage(requireAuth(req).userId, parse(Uuid, id), parse(DeleteMessageBody, body).scope);
    return ok;
  }

  @Get("v1/squads/messages/:messageId/info")
  async messageInfo(@Req() req: HmRequest, @Param("messageId") id: string) {
    const r = await this.chat.messageInfo(requireAuth(req).userId, parse(Uuid, id));
    return { ...r, sentAt: r.sentAt.toISOString() };
  }

  @Get("v1/chats/starred")
  async starred(@Req() req: HmRequest) {
    const rows = await this.chat.starred(requireAuth(req).userId);
    return { items: rows.map((r) => ({ ...r, message: chatView(r.message) })) };
  }

  @Post("v1/chats/forward")
  @HttpCode(200)
  forward(@Req() req: HmRequest, @Body() body: unknown) {
    const b = parse(ForwardBody, body);
    return this.chat.forward(requireAuth(req).userId, b.messageIds, b.targets);
  }

  @Post("v1/chats/share")
  @HttpCode(200)
  share(@Req() req: HmRequest, @Body() body: unknown) {
    const b = parse(ShareToChatBody, body);
    return this.chat.share(requireAuth(req).userId, {
      target: { targetType: b.targetType, targetId: b.targetId },
      objectType: b.objectType,
      objectId: b.objectId,
      title: b.title,
      subtitle: b.subtitle ?? null,
      note: b.note ?? null,
    });
  }

  @Get("v1/chats/privacy")
  privacy(@Req() req: HmRequest) {
    return this.chat.privacy(requireAuth(req).userId);
  }

  @Post("v1/chats/privacy")
  @HttpCode(200)
  setPrivacy(@Req() req: HmRequest, @Body() body: unknown) {
    return this.chat.setPrivacy(requireAuth(req).userId, parse(ChatPrivacyBody, body));
  }

  @Get("v1/chats/presence")
  async presence(@Req() req: HmRequest, @Query() query: unknown) {
    const ids = parse(ChatPresenceQuery, query).userIds.split(",").map((x) => parse(Uuid, x.trim()));
    const rows = await this.chat.presence(requireAuth(req).userId, ids);
    return { items: rows.map((r) => ({ ...r, lastSeenAt: r.lastSeenAt ? r.lastSeenAt.toISOString() : null })) };
  }
}
