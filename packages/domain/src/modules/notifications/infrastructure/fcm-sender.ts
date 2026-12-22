import { createSign } from "node:crypto";
import type { PushSender } from "../application/ports.js";

/** The parts of a Google service account key FCM HTTP v1 needs. */
export interface FcmServiceAccount {
  client_email: string;
  private_key: string;
}

/** Parses FCM_SERVICE_ACCOUNT_JSON. Returns null when it is missing or unusable (push then stays off, inbox only). */
export function parseServiceAccount(json: string | undefined): FcmServiceAccount | null {
  if (!json) return null;
  try {
    const v = JSON.parse(json) as Partial<FcmServiceAccount>;
    return typeof v.client_email === "string" && typeof v.private_key === "string" ? { client_email: v.client_email, private_key: v.private_key } : null;
  } catch {
    return null;
  }
}

type FetchLike = (url: string, init: { method: string; headers: Record<string, string>; body: string }) => Promise<{ status: number; text(): Promise<string> }>;

const SCOPE = "https://www.googleapis.com/auth/firebase.messaging";
const TOKEN_URL = "https://oauth2.googleapis.com/token";
const b64url = (s: string | Buffer) => Buffer.from(s).toString("base64url");

/**
 * Firebase Cloud Messaging, HTTP v1, with a service account (OAuth2 JWT bearer grant). The access token is kept in
 * memory until 5 minutes before it expires. Only ids and the nudge text leave the server: never an email or a name.
 * A token FCM reports as unregistered or invalid comes back as "invalid_token" so it is revoked.
 */
export class FcmPushSender implements PushSender {
  private access: { token: string; until: number } | null = null;

  constructor(
    private readonly projectId: string,
    private readonly account: FcmServiceAccount,
    private readonly fetchFn: FetchLike,
    private readonly nowMs: () => number,
  ) {}

  private async accessToken(): Promise<string> {
    const now = this.nowMs();
    if (this.access && this.access.until > now) return this.access.token;
    const iat = Math.floor(now / 1000);
    const head = b64url(JSON.stringify({ alg: "RS256", typ: "JWT" }));
    const claims = b64url(JSON.stringify({ iss: this.account.client_email, scope: SCOPE, aud: TOKEN_URL, iat, exp: iat + 3600 }));
    const signature = createSign("RSA-SHA256").update(`${head}.${claims}`).sign(this.account.private_key).toString("base64url");
    const res = await this.fetchFn(TOKEN_URL, {
      method: "POST",
      headers: { "content-type": "application/x-www-form-urlencoded" },
      body: `grant_type=${encodeURIComponent("urn:ietf:params:oauth:grant-type:jwt-bearer")}&assertion=${head}.${claims}.${signature}`,
    });
    if (res.status !== 200) throw new Error(`fcm oauth ${res.status}`);
    const body = JSON.parse(await res.text()) as { access_token: string; expires_in: number };
    this.access = { token: body.access_token, until: now + (body.expires_in - 300) * 1000 };
    return body.access_token;
  }

  async send(msg: Parameters<PushSender["send"]>[0]): Promise<"sent" | "invalid_token" | "failed"> {
    let token: string;
    try {
      token = await this.accessToken();
    } catch {
      return "failed";
    }
    const data: Record<string, string> = { sendLogId: msg.sendLogId, templateKey: msg.templateKey };
    if (msg.route) data.route = msg.route;
    if (msg.noticeId) data.noticeId = msg.noticeId;
    const message = {
      token: msg.token,
      data,
      ...(msg.title && msg.body ? { notification: { title: msg.title, body: msg.body } } : {}),
      android: { priority: "NORMAL" },
    };
    const res = await this.fetchFn(`https://fcm.googleapis.com/v1/projects/${encodeURIComponent(this.projectId)}/messages:send`, {
      method: "POST",
      headers: { authorization: `Bearer ${token}`, "content-type": "application/json" },
      body: JSON.stringify({ message }),
    });
    if (res.status === 200) return "sent";
    const text = await res.text();
    if (res.status === 404 || (res.status === 400 && /UNREGISTERED/.test(text))) return "invalid_token";
    return "failed";
  }
}
