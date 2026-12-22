import { Body, Controller, Get, HttpCode, Inject, Param, Post, Query, Req, Res } from "@nestjs/common";
import type { FastifyReply } from "fastify";
import { CreateRoomBody, JoinRoomBody, RemovePeerBody, ReportRoomBody, SendSignalBody, SignalsQuery, z } from "@heymey/contracts";
import type { AuditApi } from "@heymey/domain/modules/audit";
import type { ExamsApi } from "@heymey/domain/modules/exams";
import { buildFeedIcs, type CalendarFeedApi, type RoomRow, type RoomsApi } from "@heymey/domain/modules/focus";
import { DomainError, type Clock, type SettingsPort } from "@heymey/domain/shared";
import { actorOf, type HmRequest, requireAuth } from "../../platform/request-context.js";
import { parse } from "../../platform/zod.js";
import { AUDIT_API, CALENDAR_FEED_API, CLOCK, EXAMS_API, ROOMS_API, SETTINGS } from "../../platform/tokens.js";

const Uuid = z.uuid();
/** Free public STUN servers. TURN is optional and blank by default (ADR 0016). */
export const DEFAULT_STUN_URLS = "stun:stun.l.google.com:19302,stun:stun1.l.google.com:19302,stun:stun.cloudflare.com:3478";
export const ROOM_POLL_MS = 1500;

const room = (r: RoomRow, userId: string, showCode: boolean) => ({
  id: r.id,
  title: r.title,
  squadId: r.squadId,
  maxPeople: r.maxPeople,
  inviteCode: showCode ? r.inviteCode : null,
  status: r.status === "closed" ? ("closed" as const) : ("open" as const),
  isOwner: r.ownerId === userId,
  createdAt: r.createdAt.toISOString(),
  endsAt: r.endsAt.toISOString(),
});

/**
 * Cam study rooms and the calendar subscription feed (ADR 0016). The API never sees video or audio: it keeps who is
 * in a room, relays WebRTC signalling text and serves the room timer. Under-18 accounts are refused by the platform
 * guard (MINOR_BLOCKED_OPERATIONS) and again by the focus module.
 */
@Controller()
export class RoomsController {
  constructor(
    @Inject(ROOMS_API) private readonly rooms: RoomsApi,
    @Inject(CALENDAR_FEED_API) private readonly feed: CalendarFeedApi,
    @Inject(EXAMS_API) private readonly exams: ExamsApi,
    @Inject(AUDIT_API) private readonly audit: AuditApi,
    @Inject(SETTINGS) private readonly settings: SettingsPort,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  @Get("v1/rooms")
  async list(@Req() req: HmRequest) {
    const userId = requireAuth(req).userId;
    const rows = await this.rooms.list(userId);
    return { items: rows.map((r) => ({ ...room(r, userId, r.joined || r.ownerId === userId), peopleNow: r.peopleNow, joined: r.joined })) };
  }

  @Post("v1/rooms")
  @HttpCode(200)
  async create(@Req() req: HmRequest, @Body() body: unknown) {
    const auth = requireAuth(req);
    const b = parse(CreateRoomBody, body);
    const r = await this.rooms.create(auth.userId, { title: b.title, squadId: b.squadId ?? null, minutes: b.minutes, ...(b.maxPeople ? { maxPeople: b.maxPeople } : {}) }, { minor: auth.isMinor === true });
    return room(r, auth.userId, true);
  }

  @Post("v1/rooms/join")
  @HttpCode(200)
  async join(@Req() req: HmRequest, @Body() body: unknown) {
    const auth = requireAuth(req);
    const b = parse(JoinRoomBody, body);
    const r = await this.rooms.join(auth.userId, { ...(b.roomId ? { roomId: b.roomId } : {}), ...(b.inviteCode ? { inviteCode: b.inviteCode } : {}) }, { minor: auth.isMinor === true });
    return room(r, auth.userId, true);
  }

  @Get("v1/rooms/:roomId")
  async state(@Req() req: HmRequest, @Param("roomId") id: string) {
    const userId = requireAuth(req).userId;
    const s = await this.rooms.state(userId, parse(Uuid, id));
    return {
      room: room(s.room, userId, true),
      peers: s.peers.map((p) => ({ ...p, joinedAt: p.joinedAt.toISOString() })),
      serverNow: s.serverNow.toISOString(),
      iceServers: await this.iceServers(),
      pollMs: ROOM_POLL_MS,
    };
  }

  /** Settings `rooms.stun_urls` (comma separated) and, optionally, `rooms.turn_url`, `rooms.turn_username`, `rooms.turn_credential`. */
  private async iceServers() {
    const [stun, turn, user, cred] = await Promise.all([
      this.settings.text("rooms.stun_urls", DEFAULT_STUN_URLS),
      this.settings.text("rooms.turn_url", ""),
      this.settings.text("rooms.turn_username", ""),
      this.settings.text("rooms.turn_credential", ""),
    ]);
    const urls = stun.split(",").map((s) => s.trim()).filter((s) => /^stuns?:/.test(s));
    const out = [{ urls, username: null as string | null, credential: null as string | null }];
    const turns = turn.split(",").map((s) => s.trim()).filter((s) => /^turns?:/.test(s));
    if (turns.length) out.push({ urls: turns, username: user || null, credential: cred || null });
    return out;
  }

  @Get("v1/rooms/:roomId/signals")
  async signals(@Req() req: HmRequest, @Param("roomId") id: string, @Query() query: unknown) {
    const q = parse(SignalsQuery, query);
    const rows = await this.rooms.signals(requireAuth(req).userId, parse(Uuid, id), q.after ? new Date(q.after) : null);
    return {
      items: rows.map((s) => ({ id: s.id, fromUserId: s.fromUserId, kind: s.kind as "offer", payload: s.payload, createdAt: s.createdAt.toISOString() })),
      serverNow: this.clock.now().toISOString(),
    };
  }

  @Post("v1/rooms/:roomId/signals")
  @HttpCode(200)
  send(@Req() req: HmRequest, @Param("roomId") id: string, @Body() body: unknown) {
    return this.rooms.sendSignal(requireAuth(req).userId, parse(Uuid, id), parse(SendSignalBody, body));
  }

  @Post("v1/rooms/:roomId/leave")
  @HttpCode(200)
  async leave(@Req() req: HmRequest, @Param("roomId") id: string) {
    await this.rooms.leave(requireAuth(req).userId, parse(Uuid, id));
    return { ok: true };
  }

  @Post("v1/rooms/:roomId/close")
  @HttpCode(200)
  async close(@Req() req: HmRequest, @Param("roomId") id: string) {
    return { ok: (await this.rooms.close(requireAuth(req).userId, parse(Uuid, id))).closed };
  }

  @Post("v1/rooms/:roomId/remove")
  @HttpCode(200)
  async remove(@Req() req: HmRequest, @Param("roomId") id: string, @Body() body: unknown) {
    return { ok: (await this.rooms.removePeer(requireAuth(req).userId, parse(Uuid, id), parse(RemovePeerBody, body).userId)).removed };
  }

  @Post("v1/rooms/:roomId/report")
  @HttpCode(200)
  async report(@Req() req: HmRequest, @Param("roomId") id: string, @Body() body: unknown) {
    const b = parse(ReportRoomBody, body);
    await this.rooms.report(requireAuth(req).userId, parse(Uuid, id), b.reason, b.note ?? null);
    return { ok: true };
  }

  @Post("v1/desk/rooms/:roomId/close")
  @HttpCode(200)
  async deskClose(@Req() req: HmRequest, @Param("roomId") id: string) {
    const auth = requireAuth(req);
    if (!auth.roles.includes("MODERATOR") && !auth.roles.includes("ADMIN")) throw new DomainError("FORBIDDEN");
    const roomId = parse(Uuid, id);
    const r = await this.rooms.deskClose(roomId);
    await this.audit.record({ actor: actorOf(req), action: "room.close", target: `room:${roomId}`, after: { closed: r.closed } });
    return { ok: r.closed };
  }

  // ---------------------------------------------------------------- calendar subscription feed

  @Get("v1/me/calendar-feed")
  async feedStatus(@Req() req: HmRequest) {
    const s = await this.feed.status(requireAuth(req).userId);
    return { active: s.active, createdAt: s.createdAt ? s.createdAt.toISOString() : null };
  }

  @Post("v1/me/calendar-feed")
  @HttpCode(200)
  async feedCreate(@Req() req: HmRequest) {
    const { token } = await this.feed.issue(requireAuth(req).userId);
    return { path: `/v1/calendar/${token}.ics`, createdAt: this.clock.now().toISOString() };
  }

  @Post("v1/me/calendar-feed/revoke")
  @HttpCode(200)
  async feedRevoke(@Req() req: HmRequest) {
    return { ok: (await this.feed.revoke(requireAuth(req).userId)).revoked };
  }

  /** Public: the token is the credential. It is never logged; only its hash is stored and looked up. */
  @Get("v1/calendar/:token.ics")
  async feedIcs(@Param("token") token: string, @Res({ passthrough: true }) reply: FastifyReply): Promise<string> {
    const userId = await this.feed.resolve(token);
    const [targets, tasks] = await Promise.all([this.exams.planTargets(userId), this.feed.tasks(userId)]);
    const ics = buildFeedIcs({
      now: this.clock.now(),
      exams: targets.flatMap((t) => (t.examDate ? [{ examCode: t.examCode, title: `${t.examCode.replaceAll("_", " ")} exam`, examDate: t.examDate }] : [])),
      tasks,
    });
    void reply
      .type("text/calendar; charset=utf-8")
      .header("Content-Disposition", 'inline; filename="heymey.ics"')
      .header("Cache-Control", "private, max-age=900")
      .header("Content-Security-Policy", "default-src 'none'; frame-ancestors 'none'")
      .header("X-Content-Type-Options", "nosniff")
      .header("Referrer-Policy", "no-referrer")
      .header("X-Robots-Tag", "noindex");
    return ics;
  }
}
