#!/usr/bin/env node
// TerraByte Hub session hook (Claude Code SessionStart). Node 18+, no dependencies, no network.
//   node hub-session.mjs                          the hook: reads the SessionStart JSON on stdin and prints one
//                                                 JSON object telling the model how to open its Hub session
//   node hub-session.mjs install [--machine <n>]  copy this file to ~/.terrabyte/hub-session.mjs, add the hook to
//                                                 ~/.claude/settings.json (once), and with --machine write
//                                                 ~/.terrabyte/machine
// Each Claude Code window is its own Hub session. The hook never calls the Hub: Claude Code reaches the Hub through
// OAuth or a vault-launched key this script cannot see, and a session is only valid with the key that opened it. So
// the hook hands the model a stable client_key ("cc:" + Claude Code's session_id, which survives resume and compact)
// and one first instruction: call hub_session_start with it. There is no SessionEnd hook (it would have no key): a
// closed or crashed window is ended by the Hub's 30-minute idle rule and its job leases.
// The hook never fails a session: any error means exit 0 with no output.
import { randomUUID } from "node:crypto";
import { copyFileSync, existsSync, mkdirSync, readFileSync, renameSync, writeFileSync } from "node:fs";
import { homedir } from "node:os";
import { basename, dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const fwd = (p) => p.replace(/\\/g, "/");
const HOME = homedir();
const TB = join(HOME, ".terrabyte");
const MACHINE_FILE = join(TB, "machine");
const TARGET = join(TB, "hub-session.mjs");
const SETTINGS = join(process.env.CLAUDE_CONFIG_DIR || join(HOME, ".claude"), "settings.json");
const SELF = fileURLToPath(import.meta.url);
const MACHINE = /^[a-z0-9][a-z0-9._-]{0,39}$/;
const SESSION_ID = /^[A-Za-z0-9._-]{1,128}$/;

// ------------------------------------------------------------------------------------------------------------ hook

function machineName() {
  try {
    const first = readFileSync(MACHINE_FILE, "utf8").split(/\r?\n/)[0].trim();
    return MACHINE.test(first) ? first : "";
  } catch {
    return "";
  }
}

function context(input, machine) {
  const id = typeof input.session_id === "string" && SESSION_ID.test(input.session_id) ? input.session_id : randomUUID();
  const label = basename(typeof input.cwd === "string" && input.cwd ? input.cwd : process.cwd()).slice(0, 80);
  const args = { client_key: `cc:${id}` };
  if (label) args.label = label;
  if (machine) args.machine = machine;
  args.client = "claude-code";
  let text =
    `TerraByte Hub session: before any other hub_* call, call hub_session_start with ${JSON.stringify(args)} ` +
    "and keep the session_id it returns. Pass session: <that id> to every hub_* call (required on hub_job_* and " +
    "hub_resource_* calls). If a call is refused as claimed_by_other or session_not_yours, do not work around it: " +
    "wait, or work on something else. The same client_key resumes this session after a resume or compact.";
  if (input.source === "resume" || input.source === "compact") {
    text += " This is a resumed conversation: calling hub_session_start again with the same client_key resumes the same Hub session and its claims.";
  }
  return { hookSpecificOutput: { hookEventName: "SessionStart", additionalContext: text } };
}

function hook() {
  if (process.stdin.isTTY) return;
  const input = JSON.parse(readFileSync(0, "utf8").replace(/^\uFEFF/, "")); // PowerShell pipes send a BOM
  if (!input || typeof input !== "object" || Array.isArray(input)) return;
  process.stdout.write(JSON.stringify(context(input, machineName())) + "\n");
}

// --------------------------------------------------------------------------------------------------------- install

function install(argv) {
  const at = argv.indexOf("--machine");
  const machine = at >= 0 ? String(argv[at + 1] || "").trim() : "";
  if (at >= 0 && !MACHINE.test(machine)) {
    console.log("--machine needs a short lowercase name like win-tate or mac-t8 (a-z, 0-9, . _ -; up to 40). Nothing was changed.");
    process.exitCode = 1;
    return;
  }
  const command = `node "${fwd(TARGET)}"`;
  const hookEntry = { matcher: "startup|resume|clear|compact", hooks: [{ type: "command", command, timeout: 10 }] };
  let s = {};
  const had = existsSync(SETTINGS);
  if (had) {
    const raw = readFileSync(SETTINGS, "utf8").replace(/^\uFEFF/, "");
    let p = null;
    try { p = raw.trim() ? JSON.parse(raw) : {}; } catch {}
    const obj = (v) => v === undefined || (v && typeof v === "object" && !Array.isArray(v));
    if (!p || typeof p !== "object" || Array.isArray(p) || !obj(p.hooks)) {
      console.log(`${fwd(SETTINGS)} did not parse, so nothing was changed. Merge this into it by hand:\n${JSON.stringify({ hooks: { SessionStart: [hookEntry] } }, null, 2)}`);
      process.exitCode = 1;
      return;
    }
    s = p;
  }

  mkdirSync(TB, { recursive: true });
  const same = (a, b) => (process.platform === "win32" ? a.toLowerCase() === b.toLowerCase() : a === b);
  if (!same(resolve(SELF), resolve(TARGET))) copyFileSync(SELF, TARGET);
  if (machine) writeFileSync(MACHINE_FILE, machine + "\n");

  s.hooks = s.hooks || {};
  if (!Array.isArray(s.hooks.SessionStart)) s.hooks.SessionStart = [];
  const hooked = s.hooks.SessionStart.some((e) => Array.isArray(e?.hooks) && e.hooks.some((x) => typeof x?.command === "string" && /hub-session\.mjs/.test(x.command)));
  if (!hooked) {
    s.hooks.SessionStart.push(hookEntry);
    mkdirSync(dirname(SETTINGS), { recursive: true });
    if (had) copyFileSync(SETTINGS, `${SETTINGS}.hub-session-bak`);
    const tmp = `${SETTINGS}.hub-session-tmp`;
    writeFileSync(tmp, JSON.stringify(s, null, 2) + "\n");
    renameSync(tmp, SETTINGS);
  }
  const named = machineName();
  console.log([
    `Hub session hook ${hooked ? "already there" : "added"} in ${fwd(SETTINGS)}${!hooked && had ? ` (backup: ${fwd(SETTINGS)}.hub-session-bak)` : ""}.`,
    `Hook file: ${fwd(TARGET)}. Machine name: ${named || "not set (run install again with --machine <name> to set it)"}.`,
    "Every new Claude Code window opens its own Hub session on its first Hub call.",
  ].join("\n"));
}

// ------------------------------------------------------------------------------------------------------------ main

const [cmd, ...rest] = process.argv.slice(2);
if (cmd === "install") {
  install(rest);
} else {
  try { hook(); } catch {}
  process.exitCode = 0;
}
