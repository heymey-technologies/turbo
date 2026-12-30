import { createHash, timingSafeEqual } from "node:crypto";
import { Body, Controller, Get, Headers, HttpCode, Inject, Param, Post, Query, Req } from "@nestjs/common";
import { DeskPaperBulkBody, DeskPapersQuery, PAPERS_SECRET_HEADER, PaperIngestBody, PapersQuery, PaperStatusBody, z } from "@heymey/contracts";
import type { AuditApi } from "@heymey/domain/modules/audit";
import type { PaperPipelineApi, PaperRow, PapersApi } from "@heymey/domain/modules/content";
import { DomainError } from "@heymey/domain/shared";
import type { ApiEnv } from "../../platform/env.js";
import { actorOf, type HmRequest, requireAuth } from "../../platform/request-context.js";
import { parse } from "../../platform/zod.js";
import { AUDIT_API, ENV, PAPER_PIPELINE_API, PAPERS_API } from "../../platform/tokens.js";

const Uuid = z.uuid();

const paper = (p: PaperRow) => ({
  id: p.id,
  examCode: p.examCode,
  title: p.title,
  year: p.year,
  kind: p.kind,
  language: p.language,
  sourceUrl: p.sourceUrl,
  fileUrl: p.fileUrl,
  bytes: p.bytes,
  status: p.status,
  fetchedAt: p.fetchedAt.toISOString(),
  reviewedAt: p.reviewedAt ? p.reviewedAt.toISOString() : null,
});

function sameSecret(expected: string | undefined, provided: string | undefined) {
  if (!expected || !provided) return false;
  const a = createHash("sha256").update(expected, "utf8").digest();
  const b = createHash("sha256").update(provided, "utf8").digest();
  return timingSafeEqual(a, b);
}

/**
 * Previous year papers (BOLT-0136). Aspirants list published papers; Ops publishes, hides and starts a fetch; the
 * papers service (Render) reports what it stored. The service and the API share one secret, sent as a header.
 */
@Controller()
export class PapersController {
  constructor(
    @Inject(PAPERS_API) private readonly papers: PapersApi,
    @Inject(AUDIT_API) private readonly audit: AuditApi,
    @Inject(ENV) private readonly env: ApiEnv,
    @Inject(PAPER_PIPELINE_API) private readonly pipeline: PaperPipelineApi,
  ) {}

  private ops(req: HmRequest) {
    const auth = requireAuth(req);
    if (!auth.roles.includes("OPS") && !auth.roles.includes("ADMIN")) throw new DomainError("FORBIDDEN");
    return auth;
  }

  @Get("v1/papers")
  async list(@Req() req: HmRequest, @Query() query: unknown) {
    requireAuth(req);
    const q = parse(PapersQuery, query);
    return { items: (await this.papers.published(q.examCode ?? null, q.year ?? null)).map(paper) };
  }

  @Get("v1/desk/papers")
  async desk(@Req() req: HmRequest, @Query() query: unknown) {
    this.ops(req);
    const { offset, limit, ...filter } = parse(DeskPapersQuery, query);
    const r = await this.papers.deskList(filter, offset, limit);
    return { items: r.items.map(paper), total: r.total, counts: r.counts, facets: r.facets };
  }

  /** One chunk of a bulk publish or unpublish: chosen ids, or a filter walked in chunks. Papers that are not ready are skipped. */
  @Post("v1/desk/papers/bulk")
  @HttpCode(200)
  bulk(@Req() req: HmRequest, @Body() body: unknown) {
    this.ops(req);
    return this.papers.bulk(actorOf(req), parse(DeskPaperBulkBody, body));
  }

  @Post("v1/desk/papers/:paperId/status")
  @HttpCode(200)
  setStatus(@Req() req: HmRequest, @Param("paperId") id: string, @Body() body: unknown) {
    this.ops(req);
    return this.papers.setStatus(actorOf(req), parse(Uuid, id), parse(PaperStatusBody, body).status);
  }

  @Get("v1/desk/papers/service")
  async status(@Req() req: HmRequest) {
    this.ops(req);
    const url = this.env.PAPERS_SERVICE_URL;
    const secret = this.env.PAPERS_SERVICE_SECRET;
    if (!url || !secret) return { configured: false, reachable: false, service: null };
    try {
      const r = await fetch(`${url.replace(/\/$/, "")}/status`, {
        headers: { [PAPERS_SECRET_HEADER]: secret },
        signal: AbortSignal.timeout(8000),
      });
      return { configured: true, reachable: r.ok, service: r.ok ? ((await r.json()) as unknown) : null };
    } catch {
      // A free Render instance sleeps; the first call wakes it.
      return { configured: true, reachable: false, service: null };
    }
  }

  /**
   * Queue a crawl of every enabled source and return at once. The papers service (Render, about 50 s to wake from
   * sleep) picks the jobs up on its next tick, so no Vercel function ever waits for it.
   */
  @Post("v1/desk/papers/run")
  @HttpCode(200)
  async run(@Req() req: HmRequest) {
    this.ops(req);
    const actor = actorOf(req);
    const { items } = await this.pipeline.sources();
    let queued = 0;
    for (const s of items.filter((x) => x.enabled)) {
      if ((await this.pipeline.runNow(actor, s.id)).queued) queued++;
    }
    await this.audit.record({ actor, action: "papers.run", target: "papers:all", after: { queued } });
    return { started: queued > 0, message: queued > 0 ? `Queued ${queued} sources. They are fetched the next time the papers tool runs on the founder's computer.` : "Already queued in the last minute." };
  }

  /**
   * Ask the papers service to re-queue stuck answer keys. The service only queues jobs (idempotent per parser version),
   * so the call is short; a sleeping free instance surfaces as PAPERS_SERVICE_UNAVAILABLE and the button can be pressed again.
   */
  @Post("v1/desk/papers/rekey")
  @HttpCode(200)
  async rekey(@Req() req: HmRequest) {
    this.ops(req);
    const actor = actorOf(req);
    const url = this.env.PAPERS_SERVICE_URL;
    const secret = this.env.PAPERS_SERVICE_SECRET;
    if (!url || !secret) throw new DomainError("PAPERS_SERVICE_UNAVAILABLE");
    let queued: Record<string, number>;
    try {
      const r = await fetch(`${url.replace(/\/$/, "")}/internal/jobs/rekey`, {
        method: "POST",
        headers: { [PAPERS_SECRET_HEADER]: secret },
        signal: AbortSignal.timeout(20000),
      });
      if (!r.ok) throw new Error(`papers service answered ${r.status}`);
      queued = ((await r.json()) as { queued?: Record<string, number> }).queued ?? {};
    } catch {
      throw new DomainError("PAPERS_SERVICE_UNAVAILABLE");
    }
    const total = Object.values(queued).reduce((a, b) => a + b, 0);
    await this.audit.record({ actor, action: "papers.rekey", target: "papers:all", after: { queued } });
    return { queued, message: total > 0 ? `Queued ${total} jobs to read answer keys again. Answers appear on pending drafts as they finish.` : "Nothing is stuck, or it was already queued for this parser version." };
  }

  @Get("v1/internal/papers/known")
  async known(@Headers(PAPERS_SECRET_HEADER) secret: string | undefined) {
    if (!sameSecret(this.env.PAPERS_SERVICE_SECRET, secret)) throw new DomainError("WEBHOOK_UNAUTHORIZED");
    return { urls: (await this.papers.all(null)).items.map((p) => p.sourceUrl) };
  }

  @Post("v1/internal/papers")
  @HttpCode(200)
  ingest(@Headers(PAPERS_SECRET_HEADER) secret: string | undefined, @Body() body: unknown) {
    if (!sameSecret(this.env.PAPERS_SERVICE_SECRET, secret)) throw new DomainError("WEBHOOK_UNAUTHORIZED");
    return this.papers.ingest(parse(PaperIngestBody, body).items);
  }
}
