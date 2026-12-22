import "reflect-metadata";
import { randomUUID } from "node:crypto";
import { NestFactory } from "@nestjs/core";
import { FastifyAdapter, type NestFastifyApplication } from "@nestjs/platform-fastify";
import { IDEMPOTENCY_HEADER } from "@heymey/contracts";
import { AppModule } from "./app.module.js";
import type { ApiEnv } from "./platform/env.js";
import { ENV } from "./platform/tokens.js";

/**
 * Sent on every API response. The API only serves JSON, so nothing may frame it, sniff it or run it as a page.
 * Cross-Origin-Resource-Policy is same-site so the Flutter web app (app.heymey.app) and Desk keep working; CORS
 * still decides which origins may read responses. HSTS is ignored by browsers on plain-HTTP local development.
 */
export const SECURITY_HEADERS: Readonly<Record<string, string>> = {
  "X-Content-Type-Options": "nosniff",
  "Referrer-Policy": "no-referrer",
  "X-Frame-Options": "DENY",
  "Content-Security-Policy": "default-src 'none'; frame-ancestors 'none'",
  "Strict-Transport-Security": "max-age=31536000; includeSubDomains",
  "Cross-Origin-Resource-Policy": "same-site",
};

/** proxy-addr trust function: trust exactly the nearest `hops` proxies (hop index 0 = the direct peer). */
export function trustHops(hops: number): (address: string, hop: number) => boolean {
  return (_address, hop) => hop < hops;
}

/** Builds the API application (used by main.ts and by tests). Does not listen. */
export async function createApiApp(options: { logger?: false | ("log" | "warn" | "error")[]; adapter?: FastifyAdapter } = {}): Promise<NestFastifyApplication> {
  const adapter =
    options.adapter ??
    new FastifyAdapter({
      // Client IPs drive rate limits, so trust ONLY the configured proxy hops (SEC-H1). In production Caddy is
      // the single hop and overwrites X-Forwarded-For with the Cloudflare-verified client IP. 0 = trust nothing.
      trustProxy: trustHops(Number(process.env.TRUST_PROXY_HOPS ?? 0)),
      bodyLimit: 256 * 1024,
      // Signed receipt links (/v1/invoices/doc/:token) are about 150 characters; Fastify's default of 100 answered 414.
      maxParamLength: 512,
      genReqId: () => randomUUID(),
    });
  const app = await NestFactory.create<NestFastifyApplication>(AppModule, adapter, {
    logger: options.logger ?? ["log", "warn", "error"],
    // Throw instead of process.exit(1) so a serverless entry can report why start-up failed.
    abortOnError: false,
    // Razorpay signs the exact raw body of its webhooks.
    rawBody: true,
  });
  const env = app.get<ApiEnv>(ENV);
  // On EVERY response, including ones rejected by guards (401/403/429) and 404s. A Fastify hook runs before any Nest
  // guard. Update checks are not a header any more: apps ask GET /v1/app/version (Desk, App updates), so a wrong env
  // default can never lock every app out again.
  app
    .getHttpAdapter()
    .getInstance()
    .addHook("onRequest", (req, reply, done) => {
      void reply.header("X-Request-Id", String(req.id)).headers(SECURITY_HEADERS);
      done();
    });
  app.enableCors({
    origin: env.CORS_ORIGINS,
    methods: ["GET", "POST", "PUT", "PATCH", "DELETE"],
    allowedHeaders: ["Authorization", "Content-Type", IDEMPOTENCY_HEADER, "X-Guardian-Pairing", "X-HM-App-Build"],
    exposedHeaders: ["X-Request-Id", "Retry-After", "Idempotent-Replayed"],
    maxAge: 600,
  });
  app.enableShutdownHooks();
  return app;
}
