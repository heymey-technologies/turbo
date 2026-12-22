#!/usr/bin/env node
// openapi-generator (dart, v7.17.0) drops `null` from required properties that are nullable OBJECTS or $refs
// (OpenAPI 3.1 `type: ["object","null"]`, `allOf: [{$ref}, {type: ["object","null"]}]`, `anyOf: [{$ref}, {type: "null"}]`).
// It then emits `X.fromJson(json['k'])!`, which throws on valid server JSON in release builds. Example: a mock question
// whose `source.pyq` is null made Exam Hall show "Something went wrong" on every start.
// This pass makes exactly those fields nullable in the generated models. Run by dart-api-codegen.mjs after the
// generator; also runnable on its own: `node tools/dart-api-nullable-fix.mjs`.
import { existsSync, readFileSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const pascal = (s) => s.charAt(0).toUpperCase() + s.slice(1);
const snake = (s) => s.replace(/([a-z0-9])([A-Z])/g, "$1_$2").replace(/([A-Z])([A-Z][a-z])/g, "$1_$2").toLowerCase();

/** True when the property schema is an object or $ref that also allows null. */
export function isNullableObject(v) {
  if (!v || typeof v !== "object") return false;
  const hasNull = (x) => x?.type === "null" || (Array.isArray(x?.type) && x.type.includes("null"));
  if (Array.isArray(v.type) && v.type.includes("object") && v.type.includes("null")) return true;
  for (const key of ["allOf", "anyOf", "oneOf"]) {
    const parts = v[key];
    if (Array.isArray(parts) && parts.some(hasNull) && parts.some((x) => x.$ref || x.type === "object" || (Array.isArray(x.type) && x.type.includes("object")))) {
      return true;
    }
  }
  return false;
}

/** [{ className, key }] for every required, nullable object property (top level and array items one level deep). */
export function nullableObjectFields(schemas) {
  const out = [];
  const visit = (className, schema) => {
    if (!schema?.properties) return;
    for (const [key, v] of Object.entries(schema.properties)) {
      if ((schema.required ?? []).includes(key) && isNullableObject(v)) out.push({ className, key });
      if (v.type === "array" && v.items?.properties) visit(`${className}${pascal(key)}Inner`, v.items);
      else if (v.properties && !v.$ref) visit(`${className}${pascal(key)}`, v);
    }
  };
  for (const [name, schema] of Object.entries(schemas)) visit(name, schema);
  return out;
}

/**
 * Rewrites one generated model's source so `key` is nullable. Returns the new source (unchanged if already done).
 * Works line by line with plain string checks (no regular expression is built from `key`).
 */
export function makeFieldNullable(src, key) {
  const lines = src.split("\n");
  const out = [];
  for (const line of lines) {
    const t = line.trim();
    // field declaration: "  Type name;" -> "  Type? name;"
    if (line.startsWith("  ") && !line.startsWith("   ") && t.endsWith(` ${key};`) && !t.includes("(") && !t.includes("=")) {
      const typePart = t.slice(0, t.length - (` ${key};`).length);
      out.push(typePart.endsWith("?") ? line : `  ${typePart}? ${key};`);
      continue;
    }
    // "assert(json[r'key'] != null, ...)" lines are dropped
    if (t.startsWith(`assert(json[r'${key}'] != null,`)) continue;
    // "key: Foo.fromJson(json[r'key'])!," -> without the trailing bang
    if (t.startsWith(`${key}: `) && t.includes(`r'${key}'`) && t.endsWith(")!,")) {
      out.push(line.slice(0, line.length - 3) + "),");
      continue;
    }
    out.push(line);
  }
  return out.join("\n");
}

export function fixNullableObjects(root) {
  const spec = JSON.parse(readFileSync(join(root, "packages/contracts/openapi/openapi.json"), "utf8"));
  let changed = 0;
  for (const { className, key } of nullableObjectFields(spec.components.schemas)) {
    const file = join(root, "dart/hm_api/lib/model", `${snake(className)}.dart`);
    if (!existsSync(file)) {
      console.warn(`dart-api-nullable-fix: no model file for ${className}.${key}`);
      continue;
    }
    const before = readFileSync(file, "utf8");
    const after = makeFieldNullable(before, key);
    if (after !== before) {
      writeFileSync(file, after);
      changed += 1;
    }
  }
  return changed;
}

if (process.argv[1] && fileURLToPath(import.meta.url) === process.argv[1]) {
  const root = join(dirname(fileURLToPath(import.meta.url)), "..");
  console.log(`dart-api-nullable-fix: ${fixNullableObjects(root)} field(s) made nullable`);
}
