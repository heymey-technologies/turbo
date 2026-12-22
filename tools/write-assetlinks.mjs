#!/usr/bin/env node
// Writes /.well-known/assetlinks.json for the marketing site and the Flutter web app, so Android trusts
// heymey.app passkeys for the HeyMey app (Digital Asset Links). Fingerprints come from ANDROID_CERT_SHA256:
// comma-separated, colon-separated SHA-256 of the signing certificates (upload key and Play app signing key).
// Without it the committed placeholder stays, and passkeys on Android will not work. docs/ENV_SETUP.md "Auth".
import { mkdirSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const PACKAGE = process.env.ANDROID_PACKAGE_NAME ?? "app.heymey.heymey_mobile";
const PLACEHOLDER = "REPLACE_WITH_ANDROID_CERT_SHA256";
const fingerprints = (process.env.ANDROID_CERT_SHA256 ?? "").split(",").map((s) => s.trim().toUpperCase()).filter(Boolean);
const bad = fingerprints.filter((f) => !/^([0-9A-F]{2}:){31}[0-9A-F]{2}$/.test(f));
if (bad.length) {
  console.error(`write-assetlinks: ANDROID_CERT_SHA256 has ${bad.length} value(s) that are not AA:BB:... SHA-256 fingerprints`);
  process.exit(1);
}
if (!fingerprints.length) console.warn("write-assetlinks: ANDROID_CERT_SHA256 is not set; writing the placeholder");

const body = `${JSON.stringify(
  [
    {
      relation: ["delegate_permission/common.handle_all_urls", "delegate_permission/common.get_login_creds"],
      target: { namespace: "android_app", package_name: PACKAGE, sha256_cert_fingerprints: fingerprints.length ? fingerprints : [PLACEHOLDER] },
    },
  ],
  null,
  2,
)}\n`;
for (const dir of ["apps/marketing/public/.well-known", "apps/mobile/web/.well-known"]) {
  mkdirSync(join(root, dir), { recursive: true });
  writeFileSync(join(root, dir, "assetlinks.json"), body);
}
console.log(`write-assetlinks: ${fingerprints.length || "placeholder"} fingerprint(s) written`);
