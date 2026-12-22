// node --experimental-strip-types tools/test-apk-guard.mjs
import assert from "node:assert/strict";
import { isAllowedUpstream, lengthWithinCap, normalisedSearch } from "../apps/marketing/lib/apk-guard.ts";

assert.ok(isAllowedUpstream("https://github.com/x/y/releases/download/latest/a.apk"));
assert.ok(isAllowedUpstream("https://release-assets.githubusercontent.com/a"));
assert.ok(isAllowedUpstream("https://dl.heymey.app/a.apk"));
assert.ok(!isAllowedUpstream("http://github.com/a"));
assert.ok(!isAllowedUpstream("https://github.com.evil.com/a"));
assert.ok(!isAllowedUpstream("https://169.254.169.254/"));
assert.ok(!isAllowedUpstream("nonsense"));
assert.ok(lengthWithinCap(null));
assert.ok(lengthWithinCap("142927547"));
assert.ok(!lengthWithinCap("262144001"));
assert.ok(!lengthWithinCap("abc"));
assert.equal(normalisedSearch(""), "");
assert.equal(normalisedSearch("?check=1"), "?check=1");
assert.equal(normalisedSearch("?check=1&x=2"), "?check=1");
assert.equal(normalisedSearch("?x=2"), "");
assert.equal(normalisedSearch("?check=0"), "");
console.log("apk-guard ok");
