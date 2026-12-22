# Plan v2 security and compliance review

Reviewer: Kaaval. Branch `agent/p5-security`, based on `dev/v2` at `e43b480f`. Date: 2026-11-30.

Scope: the NestJS API (`apps/api`) and the domain package (`packages/domain`), focused on code added in plan v2:
billing and Razorpay, feed, referrals, rankings, squad chats, Desk tracks, finance, feed and growth, the papers internal
routes and the refresh grace window. This was a source review with local tests. Nothing was probed on staging or
production.

## How routes are protected

`PlatformGuard` runs before every handler and takes its rules from the contract (`packages/contracts`). A route missing
from the contract is a 404, and the contract test fails if a controller and the contract disagree. The guard checks the
auth level (`public`, `optional`, `user`, `desk`), requires a Desk session with TOTP (`isDesk`) and a Desk role for
`desk` routes, and applies the default limit of 300 requests a minute per IP plus each route's own limits. Every write
route needs an `Idempotency-Key`. Controllers parse every body, query and path parameter with Zod. Desk controllers add
a narrower role check (FINANCE or ADMIN for payments; MODERATOR or ADMIN for the feed; OPS or ADMIN for growth, tracks
and papers). Access tokens are EdDSA JWTs verified with a pinned algorithm, issuer, audience and expiry, and each one is
checked against a live session.

I checked each v2 route against its controller. Ownership checks were already in place. Users can delete only their own
posts, and a comment can be removed only by its author or the post's author. Order verification needs the order to
belong to the caller. Squad messages, reports and read markers need membership. The squad ranking scope uses the
caller's own squads. Search matches nicknames only and returns id, display name and avatar, never email. Feed text is
stored as plain text, and nothing in the API renders HTML.

## Findings

| # | Severity | Where | Issue | Fix | Test |
| --- | --- | --- | --- | --- | --- |
| 1 | High | `modules/auth/application/auth-service.ts` `refresh` | Inside the 2-minute grace window, a just-used refresh token could be replayed any number of times, and each replay minted a new, unused refresh token. Someone holding a stolen token could create many parallel live tokens, and reuse detection would never fire. | At most 3 refresh tokens may be issued for a session within one grace window (`AUTH_POLICY.refreshGraceMaxIssued`). The next replay revokes the family as `token_reuse` and audits it. The race path (`markUsed` false) has the same bound. | `auth.spec.ts` "a just-used token replayed again and again inside the grace window cannot mint unlimited tokens" |
| 2 | Medium | `modules/billing/application/payments.ts` `createOrder` | `BILLING_LIVE=false` did nothing. With live Razorpay keys in the environment, orders for real money were created while the founder's switch was off. | `createOrder` refuses with `PAYMENTS_NOT_SET_UP` when the key id starts with `rzp_live_` and `BILLING_LIVE` is not `true`. Test keys still work. | `billing-security.spec.ts` "live Razorpay keys cannot take money while BILLING_LIVE is off" |
| 3 | Low | `payments.ts` `handleWebhook` | A signed capture webhook granted the purchase without comparing the paid amount and currency with the order. Razorpay normally enforces the order amount, so this guards against misconfiguration only. | Grant only when `amount` equals the catalogue amount stored on the order and the currency is INR. A mismatch is audited as `billing.amount_mismatch` and grants nothing. | `billing-security.spec.ts` amount mismatch, replay grants once, bad signature, order ownership, refund revokes Pro |
| 4 | Medium | `modules/referrals/application/referrals-service.ts` `claim` | Two new accounts could claim each other's codes. Each was then both inviter and invitee, which paid 200 Points per person for one friendship. This was Points only, so the firewall held. | A claim against a code whose owner was invited by the claimer fails with the new error `REFERRAL_MUTUAL` (409). Contract, OpenAPI and the Dart client were regenerated. | `referrals.spec.ts` "two people cannot invite each other" |
| 5 | Low | `modules/feed/application/feed-service.ts` | A suspended account could not post but could still like posts and follow people, and both reach other learners. | `setLike(on)` and `setFollow(on)` reject suspended accounts with `FEED_RESTRICTED`. Unlike and unfollow still work. Muted accounts are unaffected. | `feed-security.spec.ts` |
| 6 | Low | `apps/api/src/bootstrap.ts` | API responses carried no hardening headers. | The `onRequest` hook now sets `X-Content-Type-Options: nosniff`, `Referrer-Policy: no-referrer`, `X-Frame-Options: DENY`, `Content-Security-Policy: default-src 'none'; frame-ancestors 'none'`, HSTS for one year and `Cross-Origin-Resource-Policy: same-site`. Because the hook runs before guards, 404s and 401s get the headers too. Same-site CORP and the unchanged CORS list keep the Flutter web app and Desk working. | `apps/api/test/security-headers.spec.ts` |

Checked and found sound: Razorpay signatures (checkout and webhook) use HMAC-SHA256 with `timingSafeEqual`. The webhook
needs the raw body and the signature header. Amounts come only from the server catalogue. `markPaid` and `markRefunded`
are conditional updates, so replays grant or revoke once. Refunds reverse Sparks or revoke the entitlement. The papers
internal routes compare the shared secret in constant time, refuse every call when it is unset and accept only official
source hosts. Unknown errors return only a request id, and logs redact emails and 6-digit codes. CORS origins come from
`CORS_ORIGINS`. The body limit is 256 KB.

## Open items (not fixed here)

| # | Severity | Where | Issue | Why it is open, and what to do |
| --- | --- | --- | --- | --- |
| O-1 | Needs validation | `bootstrap.ts`, `TRUST_PROXY_HOPS` | The default is 0, and the comment still describes a Caddy hop. On Vercel, with 0 hops, `req.ip` is Vercel's internal peer, so every caller may share one IP rate-limit bucket. That would let one abuser lock everyone out of the per-IP limits (OTP, refresh), and it would also weaken those limits. | This depends on how Vercel presents the client address, which is not visible in source. Check one request's `req.ip` on staging, then set `TRUST_PROXY_HOPS=1` in Vercel if needed. Release checklist item. |
| O-2 | Low | `billing/application/payments.ts` `grant` | `markPaid` and the Sparks credit or entitlement are separate writes. A crash between them leaves an order paid with nothing granted, and a retry will not repair it because `markPaid` returns false. This is a reliability gap that affects the buyer, not an attack path. | Wrap the grant in one Prisma transaction, which needs a store API change. Until then, Desk Finance can find paid orders without an entitlement. |
| O-3 | Low | `referrals-service.ts` `settle` | The monthly cap of 20 rewarded invites is a count followed by a write. Concurrent page loads could pay a referrer a few invites over the cap. Payments stay idempotent per referral, so nobody is paid twice for one invite. | Fixing it needs a transaction or a counter row with a check constraint. The overshoot is bounded by concurrency and is Points only. |
| O-4 | Low | `squads/rankings.controller.ts` | Each `/v1/rankings` call reads one profile per scored person (N+1, noted as a shortcut in the code), with a limit of 300 calls per 10 minutes per user. Many accounts could make this expensive. | Batch the user and exam reads before boards grow, or lower the limit. That is a contract change for the squads owner. |
| O-5 | Low | feed routes | `DELETE /v1/posts/{id}`, `DELETE /v1/comments/{id}`, `GET /v1/feed`, `GET /v1/posts/{id}` and `GET /v1/people/{id}` have only the default per-IP limit. Writes are owner-only, so the risk is load, not access. | Add per-user limits in `routes-feed.ts` when the feed owner next touches the contract. |
| O-6 | Info | access tokens | Roles live in the access token, so removing a Desk role takes up to 15 minutes to apply unless the sessions are revoked. | Removing a role should also revoke the person's sessions (Desk Admin flow). |
| O-7 | Info | `payments.ts` | Any `refund.created` or `refund.processed` event revokes the whole purchase, including partial refunds. | This is a product rule, so the founder decides. Partial refunds are rare at launch. |

## Release checklist

- Keep all keys in Vercel, Supabase and GitHub settings only, never in the repo or the app. Keep `RAZORPAY_KEY_SECRET`
  and `RAZORPAY_WEBHOOK_SECRET` server-side. Only the key id goes to the client.
- Set a webhook secret in the Razorpay dashboard for `https://<api host>/v1/webhooks/razorpay`, and store the same value
  as `RAZORPAY_WEBHOOK_SECRET`. Without it, every webhook is refused, so refunds will not revoke anything.
- Leave `BILLING_LIVE=false` until the company, GST, Razorpay KYC and the move to Vercel Pro are in place. Live keys are
  now refused while it is false. The founder flips it.
- Set `TRUST_PROXY_HOPS` after checking O-1 on staging.
- Keep `API_DEBUG_ERRORS` unset in production.
- Supabase: turn RLS on for every table in the `public` schema with no policies for `anon` or `authenticated`. The API
  connects with the service role through Prisma, and clients must never reach tables directly. Keep the service role key
  server-only. Pro packs use signed URLs.
- Backups: Supabase Free has none. The nightly `pg_dump` to R2 must be running, and a restore drill must pass before
  Dec 2. Take a fresh backup before every production migration.
- Run `pnpm firewall:check` (green on this branch) and `gitleaks`, `osv-scanner` and Semgrep in CI before the release.

Decision for this branch: approve, with O-1 to be checked on staging before Dec 2.
