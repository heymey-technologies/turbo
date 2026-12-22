import { Body, Controller, Get, HttpCode, Inject, Param, Post, Query, Req } from "@nestjs/common";
import { DeskReplyBody, OpenTicketBody, TicketImageUploadBody, SaveReplyBody, SupportInboxQuery, TicketReplyBody, TicketUpdateBody, z } from "@heymey/contracts";
import type { MessageRow, SupportApi, TicketImageView, TicketRow } from "@heymey/domain/modules/support";
import { DomainError } from "@heymey/domain/shared";
import { actorOf, type HmRequest, requireAuth } from "../../platform/request-context.js";
import { parse } from "../../platform/zod.js";
import { SUPPORT_API } from "../../platform/tokens.js";

const Uuid = z.uuid();
const iso = (d: Date | null) => (d ? d.toISOString() : null);

/** The ticket as the API shows it; userId is never sent to the app or Desk. */
function ticket(t: TicketRow & { userName?: string }) {
  return {
    id: t.id,
    number: t.number,
    subject: t.subject,
    category: t.category,
    priority: t.priority,
    status: t.status,
    assigneeId: t.assigneeId,
    firstReplyAt: iso(t.firstReplyAt),
    solvedAt: iso(t.solvedAt),
    createdAt: t.createdAt.toISOString(),
    updatedAt: t.updatedAt.toISOString(),
    ...(t.userName ? { userName: t.userName } : {}),
  };
}
const imageOut = (i: TicketImageView) => ({ id: i.id, url: i.url });
const message = (m: MessageRow) => ({ id: m.id, kind: m.kind, body: m.body, createdAt: m.createdAt.toISOString() });

/** Support (BOLT-0128): in-app Help for aspirants, and the Support Desk (SUPPORT_AGENT or ADMIN). */
@Controller()
export class SupportController {
  constructor(@Inject(SUPPORT_API) private readonly support: SupportApi) {}

  private agent(req: HmRequest) {
    const auth = requireAuth(req);
    if (!auth.roles.includes("SUPPORT_AGENT") && !auth.roles.includes("ADMIN")) throw new DomainError("FORBIDDEN");
    return auth;
  }

  @Post("v1/support/tickets")
  @HttpCode(200)
  async open(@Req() req: HmRequest, @Body() body: unknown) {
    const userId = requireAuth(req).userId;
    const t = await this.support.open(userId, parse(OpenTicketBody, body));
    const thread = await this.support.myTicket(userId, t.id);
    return { ticket: ticket(thread.ticket), messages: thread.messages.map(message), images: thread.images.map(imageOut) };
  }

  @Post("v1/support/images")
  @HttpCode(200)
  async requestImage(@Req() req: HmRequest, @Body() body: unknown) {
    return this.support.requestImageUpload(requireAuth(req).userId, parse(TicketImageUploadBody, body));
  }

  @Get("v1/support/tickets")
  async mine(@Req() req: HmRequest) {
    return { items: (await this.support.mine(requireAuth(req).userId)).map(ticket) };
  }

  @Get("v1/support/tickets/:ticketId")
  async myTicket(@Req() req: HmRequest, @Param("ticketId") id: string) {
    const t = await this.support.myTicket(requireAuth(req).userId, parse(Uuid, id));
    return { ticket: ticket(t.ticket), messages: t.messages.map(message), images: t.images.map(imageOut) };
  }

  @Post("v1/support/tickets/:ticketId/replies")
  @HttpCode(200)
  async userReply(@Req() req: HmRequest, @Param("ticketId") id: string, @Body() body: unknown) {
    const input = parse(TicketReplyBody, body);
    const t = await this.support.userReply(requireAuth(req).userId, parse(Uuid, id), input.body, input.imageIds);
    return { ticket: ticket(t.ticket), messages: t.messages.map(message), images: t.images.map(imageOut) };
  }

  @Get("v1/desk/support/summary")
  summary(@Req() req: HmRequest) {
    return this.support.summary(this.agent(req).userId);
  }

  @Get("v1/desk/support/tickets")
  async inbox(@Req() req: HmRequest, @Query() query: unknown) {
    const me = this.agent(req).userId;
    const q = parse(SupportInboxQuery, query);
    const page = await this.support.inbox({ ...q, me });
    return { items: page.items.map(ticket), total: page.total };
  }

  private async detail(id: string) {
    const t = await this.support.ticket(id);
    return {
      ticket: ticket(t.ticket),
      user: { ...t.user, joinedAt: iso(t.user.joinedAt) },
      messages: t.messages.map(message),
      images: t.images.map(imageOut),
    };
  }

  @Get("v1/desk/support/tickets/:ticketId")
  deskTicket(@Req() req: HmRequest, @Param("ticketId") id: string) {
    this.agent(req);
    return this.detail(parse(Uuid, id));
  }

  @Post("v1/desk/support/tickets/:ticketId/reveal-email")
  @HttpCode(200)
  reveal(@Req() req: HmRequest, @Param("ticketId") id: string) {
    this.agent(req);
    return this.support.revealEmail(actorOf(req), parse(Uuid, id));
  }

  @Post("v1/desk/support/tickets/:ticketId/replies")
  @HttpCode(200)
  async reply(@Req() req: HmRequest, @Param("ticketId") id: string, @Body() body: unknown) {
    this.agent(req);
    const tid = parse(Uuid, id);
    await this.support.reply(actorOf(req), tid, parse(DeskReplyBody, body));
    return this.detail(tid);
  }

  @Post("v1/desk/support/tickets/update")
  @HttpCode(200)
  update(@Req() req: HmRequest, @Body() body: unknown) {
    const me = this.agent(req).userId;
    const b = parse(TicketUpdateBody, body);
    return this.support.update(actorOf(req), b.ids, {
      ...(b.status ? { status: b.status } : {}),
      ...(b.priority ? { priority: b.priority } : {}),
      ...(b.assignToMe ? { assigneeId: me } : b.unassign ? { assigneeId: null } : {}),
    });
  }

  @Get("v1/desk/support/saved-replies")
  async replies(@Req() req: HmRequest) {
    this.agent(req);
    return { items: (await this.support.savedReplies()).map((r) => ({ ...r, updatedAt: r.updatedAt.toISOString() })) };
  }

  @Post("v1/desk/support/saved-replies")
  @HttpCode(200)
  async saveReply(@Req() req: HmRequest, @Body() body: unknown) {
    this.agent(req);
    const b = parse(SaveReplyBody, body);
    const r = await this.support.saveReply(actorOf(req), b.id ?? null, b);
    return { ...r, updatedAt: r.updatedAt.toISOString() };
  }

  @Post("v1/desk/support/saved-replies/:replyId/delete")
  @HttpCode(200)
  deleteReply(@Req() req: HmRequest, @Param("replyId") id: string) {
    this.agent(req);
    return this.support.deleteReply(actorOf(req), parse(Uuid, id));
  }
}
