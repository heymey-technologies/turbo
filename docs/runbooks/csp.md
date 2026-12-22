# Marketing Content-Security-Policy

`apps/marketing/next.config.mjs` sends the policy as `Content-Security-Policy-Report-Only`, so nothing is blocked yet.

## Check before enforcing

1. Deploy to staging or a preview and open every page type (home, exams, legal pages, `/try`, `/download`).
2. In the browser console, look for "Content Security Policy" violations. Fix each by allowing the exact origin
   in `next.config.mjs`, or by removing the resource.
3. Leave report-only on production for at least a week and ask the founder to confirm no violations were seen.

## Flip to enforcing

In `next.config.mjs`, change the header key `Content-Security-Policy-Report-Only` to `Content-Security-Policy`.
Redeploy. If a page breaks, change it back and fix the origin list.

`script-src` allows `'unsafe-inline'` because Next.js injects inline bootstrap scripts. Removing it needs a
nonce-based policy (middleware plus `headers()` replacement) and is a separate bolt.
