#!/usr/bin/env node
// Android versionCode and versionName for CI builds (sideload APK and Play bundle alike).
//
// versionCode = whole minutes since 2026-01-01T00:00Z. It only ever grows, it is shared by every workflow (unlike
// github.run_number, which each workflow counts on its own), and it stays far below Play's 2100000000 limit
// (about 4000 years). Every earlier beta used a run number below 1000, so the first build here is already higher.
// versionName = the `version:` name in apps/mobile/pubspec.yaml (without the +build part).
//
// Prints `code=<n>` and `name=<x.y.z>` lines, ready for $GITHUB_OUTPUT.
import { readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";

export const EPOCH_MS = Date.UTC(2026, 0, 1);

export function versionCode(nowMs) {
  const code = Math.floor((nowMs - EPOCH_MS) / 60000);
  if (!Number.isInteger(code) || code < 1000 || code > 2100000000) throw new Error(`versionCode out of range: ${code}`);
  return code;
}

export function versionName(pubspec) {
  const m = /^version:\s*(\d+\.\d+\.\d+)(?:\+\d+)?\s*$/m.exec(pubspec);
  if (!m) throw new Error("apps/mobile/pubspec.yaml has no version: x.y.z line");
  return m[1];
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  if (process.argv.includes("--self-test")) {
    const assert = (await import("node:assert/strict")).default;
    assert.equal(versionCode(Date.UTC(2026, 11, 1)), 480960);
    assert.ok(versionCode(Date.UTC(2026, 11, 1, 0, 1)) > versionCode(Date.UTC(2026, 11, 1)));
    assert.throws(() => versionCode(EPOCH_MS));
    assert.equal(versionName("name: x\nversion: 0.1.0+1\n"), "0.1.0");
    assert.throws(() => versionName("version: 1.0\n"));
    console.log("version-code self-test ok");
  } else {
    const pubspec = readFileSync(new URL("../../apps/mobile/pubspec.yaml", import.meta.url), "utf8");
    console.log(`code=${versionCode(Date.now())}`);
    console.log(`name=${versionName(pubspec)}`);
  }
}
