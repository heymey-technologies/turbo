#!/usr/bin/env node
// Runs the pinned graphify CLI from a repo-local venv, on Windows, macOS and Linux.
//
//   pnpm graph update .            rebuild graphify-out/ from the tree (AST only, no LLM, no key)
//   pnpm graph query "<question>"  ask the graph
//
// Why this exists: `graphify` is not on PATH on most machines, and on Windows `python3` is the
// Microsoft Store alias that prints "Python was not found" and exits 49, which broke the skill's
// install step. This script finds a real Python, builds `.cache/graphify-venv` (git-ignored) with
// the same version CI pins, and forwards every argument to it.
import { spawnSync } from "node:child_process";
import { existsSync, readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";

const VERSION = "0.9.92"; // keep in step with .github/workflows/ci.yml (job "graph")
const root = new URL("..", import.meta.url).pathname.replace(/^\/([A-Za-z]:)/, "$1");
const venv = join(root, ".cache", "graphify-venv");
const win = process.platform === "win32";
const bin = (name) => join(venv, win ? "Scripts" : "bin", win ? `${name}.exe` : name);
const stamp = join(venv, ".graphifyy-version");

const run = (cmd, args, opts = {}) => spawnSync(cmd, args, { stdio: "inherit", cwd: root, ...opts });

function findPython() {
  const candidates = [
    ...(process.env.PYTHON ? [[process.env.PYTHON, []]] : []),
    ["python", []],
    ["py", ["-3"]],
    ["python3", []],
  ];
  for (const [cmd, pre] of candidates) {
    const r = spawnSync(cmd, [...pre, "-c", "import sys; assert sys.version_info >= (3, 10)"], {
      stdio: "ignore",
    });
    if (r.status === 0) return [cmd, pre];
  }
  return null;
}

function ensureVenv() {
  if (existsSync(bin("graphify")) && existsSync(stamp) && readFileSync(stamp, "utf8").trim() === VERSION) {
    return;
  }
  if (!existsSync(bin("python"))) {
    const py = findPython();
    if (!py) {
      console.error("graphify: no Python 3.10+ found. Install Python, or set PYTHON to its path.");
      process.exit(1);
    }
    const made = run(py[0], [...py[1], "-m", "venv", venv]);
    if (made.status !== 0) process.exit(made.status ?? 1);
  }
  const pip = run(bin("python"), [
    "-m",
    "pip",
    "install",
    "-q",
    "--disable-pip-version-check",
    `graphifyy==${VERSION}`,
  ]);
  if (pip.status !== 0) process.exit(pip.status ?? 1);
  writeFileSync(stamp, `${VERSION}\n`);
}

ensureVenv();
const out = run(bin("graphify"), process.argv.slice(2), {
  env: { ...process.env, PYTHONUTF8: "1" },
});
process.exit(out.status ?? 1);
