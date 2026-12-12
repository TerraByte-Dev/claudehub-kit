// node --test hub-addon/tests/hub-session.test.mjs   (Node 18+, no dependencies)
// Runs hub-session.mjs as Claude Code would, with a throwaway home folder, so nothing real is read or written.
import { test } from "node:test";
import assert from "node:assert/strict";
import { spawnSync } from "node:child_process";
import { mkdirSync, mkdtempSync, readFileSync, writeFileSync, existsSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { fileURLToPath } from "node:url";

const SCRIPT = fileURLToPath(new URL("../hub-session.mjs", import.meta.url));

const home = () => mkdtempSync(join(tmpdir(), "hub-session-"));

function run(h, input, args = []) {
  const env = { ...process.env, HOME: h, USERPROFILE: h };
  delete env.CLAUDE_CONFIG_DIR;
  return spawnSync(process.execPath, [SCRIPT, ...args], { input, env, encoding: "utf8", timeout: 5000 });
}

function hookArgs(r) {
  assert.equal(r.status, 0);
  const out = JSON.parse(r.stdout.trim());
  assert.equal(out.hookSpecificOutput.hookEventName, "SessionStart");
  const text = out.hookSpecificOutput.additionalContext;
  const m = text.match(/hub_session_start with (\{.*?\}) and keep/);
  assert.ok(m, text);
  return { text, args: JSON.parse(m[1]) };
}

test("normal start: stable client_key, label, machine, client", () => {
  const h = home();
  mkdirSync(join(h, ".terrabyte"));
  writeFileSync(join(h, ".terrabyte", "machine"), "win-tate\r\nignored\r\n");
  const r = run(h, JSON.stringify({ session_id: "abc-123", source: "startup", cwd: join(h, "My Project"), transcript_path: "x" }));
  const { text, args } = hookArgs(r);
  assert.deepEqual(args, { client_key: "cc:abc-123", label: "My Project", machine: "win-tate", client: "claude-code" });
  assert.match(text, /^TerraByte Hub session: before any other hub_\* call/);
  assert.match(text, /required on hub_job_\* and hub_resource_\* calls/);
  assert.match(text, /claimed_by_other or session_not_yours, do not work around it/);
  assert.doesNotMatch(text, /resumed conversation/);
  assert.equal(r.stdout.trim().split("\n").length, 1);
});

test("resume and compact add the resumed sentence, same client_key", () => {
  for (const source of ["resume", "compact"]) {
    const r = run(home(), JSON.stringify({ session_id: "abc-123", source, cwd: "/x/y" }));
    const { text, args } = hookArgs(r);
    assert.equal(args.client_key, "cc:abc-123");
    assert.match(text, /This is a resumed conversation: calling hub_session_start again with the same client_key resumes the same Hub session and its claims\.$/);
  }
});

test("missing session_id falls back to a random id", () => {
  const a = hookArgs(run(home(), JSON.stringify({ source: "startup", cwd: "/x/y" }))).args;
  const b = hookArgs(run(home(), JSON.stringify({ source: "startup", cwd: "/x/y" }))).args;
  assert.match(a.client_key, /^cc:[0-9a-f-]{36}$/);
  assert.notEqual(a.client_key, b.client_key);
});

test("a UTF-8 BOM before the JSON (PowerShell pipes) is ignored", () => {
  const { args } = hookArgs(run(home(), "\uFEFF" + JSON.stringify({ session_id: "bom", cwd: "/x/y" }) + "\r\n"));
  assert.equal(args.client_key, "cc:bom");
});

test("label is capped at 80 characters", () => {
  const { args } = hookArgs(run(home(), JSON.stringify({ session_id: "s", cwd: "/x/" + "a".repeat(120) })));
  assert.equal(args.label.length, 80);
});

test("a bad or missing machine file is ignored", () => {
  for (const content of ["Win Tate!\n", "-leading-dash\n", "x".repeat(41) + "\n", "\n"]) {
    const h = home();
    mkdirSync(join(h, ".terrabyte"));
    writeFileSync(join(h, ".terrabyte", "machine"), content);
    const { args } = hookArgs(run(h, JSON.stringify({ session_id: "s", cwd: "/x/y" })));
    assert.equal("machine" in args, false, content);
  }
  const { args } = hookArgs(run(home(), JSON.stringify({ session_id: "s", cwd: "/x/y" })));
  assert.equal("machine" in args, false);
});

test("garbage or empty stdin: no output, exit 0", () => {
  for (const input of ["not json {", "", "[1,2]", "null", "\"str\""]) {
    const r = run(home(), input);
    assert.equal(r.status, 0, input);
    assert.equal(r.stdout, "", input);
  }
});

test("install merges once, keeps existing hooks, writes machine only when given", () => {
  const h = home();
  const claude = join(h, ".claude");
  mkdirSync(claude);
  const radar = { matcher: "startup", hooks: [{ type: "command", command: "radar-blip hook session-start" }] };
  writeFileSync(join(claude, "settings.json"), JSON.stringify({ model: "opus", hooks: { SessionStart: [radar], Stop: [radar] } }));

  let r = run(h, "", ["install"]);
  assert.equal(r.status, 0, r.stdout);
  assert.equal(existsSync(join(h, ".terrabyte", "hub-session.mjs")), true);
  assert.equal(existsSync(join(h, ".terrabyte", "machine")), false);
  r = run(h, "", ["install", "--machine", "mac-t8"]);
  assert.equal(r.status, 0, r.stdout);
  assert.match(r.stdout, /already there/);
  assert.equal(readFileSync(join(h, ".terrabyte", "machine"), "utf8"), "mac-t8\n");

  const s = JSON.parse(readFileSync(join(claude, "settings.json"), "utf8"));
  assert.equal(s.model, "opus");
  assert.deepEqual(s.hooks.Stop, [radar]);
  assert.equal(s.hooks.SessionStart.length, 2);
  assert.deepEqual(s.hooks.SessionStart[0], radar);
  assert.equal(s.hooks.SessionStart[1].matcher, "startup|resume|clear|compact");
  assert.match(s.hooks.SessionStart[1].hooks[0].command, /^node ".*\/\.terrabyte\/hub-session\.mjs"$/);

  // The installed copy works as the hook and picks up the machine name.
  const env = { ...process.env, HOME: h, USERPROFILE: h };
  const hooked = spawnSync(process.execPath, [join(h, ".terrabyte", "hub-session.mjs")], { input: JSON.stringify({ session_id: "s", cwd: "/x/y" }), env, encoding: "utf8" });
  assert.equal(hookArgs(hooked).args.machine, "mac-t8");
});

test("install refuses a bad machine name and an unparseable settings file, changing nothing", () => {
  const h = home();
  let r = run(h, "", ["install", "--machine", "Tate's PC"]);
  assert.equal(r.status, 1);
  assert.equal(existsSync(join(h, ".terrabyte")), false);
  assert.equal(existsSync(join(h, ".claude", "settings.json")), false);

  mkdirSync(join(h, ".claude"));
  writeFileSync(join(h, ".claude", "settings.json"), "{ // a comment\n}");
  r = run(h, "", ["install", "--machine", "win-tate"]);
  assert.equal(r.status, 1);
  assert.match(r.stdout, /did not parse, so nothing was changed/);
  assert.equal(readFileSync(join(h, ".claude", "settings.json"), "utf8"), "{ // a comment\n}");
  assert.equal(existsSync(join(h, ".terrabyte")), false);
});
