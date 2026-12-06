# Make my Hub agent automatic

> **For the agent.** Your person said "make my Hub agent automatic" (or "turn on the Hub watch").
> Today they type "check the hub" and click to allow every Hub write. After this, a `/hub-watch`
> pass runs every 30 minutes on its own: it answers their Hub inbox, does what they answered on
> their to-dos, and leaves `[working]` / `[needs you]` / `[done]` notes. All of it stays inside the
> Hub: nothing is sent outside it, nothing is paid or approved. Facts about `/loop`, scheduled tasks
> and permission rules were checked against the Claude docs on 2026-12-06 (links at the end).

## 1. Tell them, then one yes

Three lines: what the watch does (above), that it runs only while Claude is open on this PC, and
the three changes below. They need **Claude Code**: a terminal, or the Claude desktop app's
**Code** tab. The app's chat can't run a loop (section 5 covers it).

Show the exact diff of all three changes and ask once. Their global `CLAUDE.md` asks for a
confirmation on any edit to permissions or to that file, and this is that confirmation. Back up
every file you change to `<file>.bak-YYYYMMDD` first.

## 2. The three changes

1. **Find the Hub room.** In the kit it's `ClaudeHub\01-AIDesktop\02-Work\hub` (also in
   `02-Internals\01-harness\WHERE-THINGS-LIVE.md`). Add-on only: `%USERPROFILE%\Hub`. Write its full
   path out.
2. **The skill.** Copy `skills/hub-watch/SKILL.md` from this folder to
   `~/.claude/skills/hub-watch/SKILL.md`, with `{{HUB_ROOM_PATH}}` filled in. If one already
   exists and differs, show them the difference and ask before replacing it.
3. **Fewer prompts, in the Hub room only.** Write `<Hub room>\.claude\settings.json` from
   `templates/hub-room-settings.json`. `allow` covers Hub reads and the note, reply, space-post and DM tools.
   `ask` makes the tools that send outside the Hub, book calls, draft money or move deals prompt
   every time. Your own Hub tools are usually named `mcp__terrabyte-hub__...`. If yours start with
   something else (say `mcp__claude_ai_TerraByte_Hub__`, when the Hub came in as a claude.ai
   connector), use that prefix for every line. If the file exists, merge the two lists into it
   and keep theirs. Check that it parses. Never add `defaultMode`, Auto mode or
   `bypassPermissions` here.
4. **The crew rule.** The block in `RULE-FALLBACK.md` now ends with the watch exception. Compare
   it with the `## TerraByte Hub (crew loop)` block in `~/.claude/CLAUDE.md`, and replace that
   block with this file's copy, and copy `QUICKSTART.md` to `~/.claude/rules/hub-quickstart.md`
   (the add-on's step 9). The watch leans on it. If their file has the line `In the Hub you
   draft updates and handoffs; they go up when I say ok.`, add after it: `Except when I've turned
   on /hub-watch: it answers inside the Hub by its own rules, never outside it.`

Log one line per change in `02-Internals\CHANGELOG.md` with its undo (section 6). In the kit,
also add a row to `02-Internals\03-extensions\REGISTRY.md`: hub-watch · skill · answers the Hub
inbox every 30 minutes · `~/.claude/skills/hub-watch/` · remove: section 6.

## 3. Prove it once

The new skill and the room's settings load in a new session opened **in the Hub room**. Tell
them:

- **Desktop app:** Code tab, **New session**, **Select folder**: the Hub room.
- **Terminal:** `cd "<Hub room>"`, then `claude`.

Then type `/hub-watch`. It ends with one line (`Hub watch HH:MM: nothing new.`) or one line per
thing it did. Hub reads and notes don't prompt. A prompt for anything else means it's working as
intended: they answer it.

## 4. Keep it running (pick one)

**Terminal (recommended, the always-on loop).** In that Hub-room session type:

```
/loop 30m /hub-watch
```

- It runs while that session stays open, between turns, never in the middle of one. Each run
  starts up to 15 minutes late, on purpose (jitter). Closing the terminal stops it.
- To stop it, type `cancel the hub watch loop`. Esc doesn't stop a fixed-interval loop. It ends by
  itself 30 days after it starts (7 days on Claude Code older than v2.1.330): type the line again.
- Each pass uses some of their plan's usage. A quiet pass is small.

**Desktop app, Code tab: a scheduled task.** The docs don't say whether `/loop` works in the Code
tab, so use the app's local scheduled tasks (Claude Desktop 1.1.5368 or later):

1. Code tab → **Scheduled** (in the sidebar, or under its **More** menu) → **New task**. A menu
   with **Create with Claude** / **Set up manually**: pick **Set up manually**.
2. Name `hub-watch`. Instructions: `Run /hub-watch.`
3. **Advanced settings** → **General** → turn on **Only on this computer**. **Local folder**: the
   Hub room.
4. **Trigger**: **Hourly**. The form allows at most hourly. For every 30 minutes, ask Claude in a
   Code-tab session afterwards: `Make my hub-watch scheduled task run every 30 minutes.`
5. Permission mode **Accept edits** (the pass writes its state file), then **Create**.
6. On the task's page click **Run now**. If it stops on a prompt for a Hub read or note, open the
   run's session and choose always allow. Its **Always allowed** panel lists those approvals and
   can revoke them.

It runs only while the app is open and the PC is awake. A missed run gets one catch-up run on wake.

**Cloud (`/schedule`).** The docs say cloud scheduled tasks work on Pro (research preview) and can
use a claude.ai custom connector. Nobody has tried one with the Hub yet. A cloud run can't see this
PC's skill or state file, and it runs in Auto mode. Don't set one up unless they ask, and then
say it's untested.

## 5. The Claude app's chat (fewer clicks, not automatic)

The chat answers only when they ask ("check the hub"). To stop the per-tool prompts there:
**Customize** → **Connectors** → **TerraByte Hub** → **Tool permissions**. Set the read tools and
`hub_reply`, `hub_space_post`, `hub_dm_send`, `hub_dm_mark`, `hub_mentions_mark`, `hub_notifications_mark_read`,
`hub_work_item_update_status` and `hub_note_add` to **Always allow**. Leave `hub_outreach_send`,
`hub_browser_task`, `hub_call_book`, `hub_call_reschedule`, `hub_friend_invite`,
`hub_invoice_draft`, `hub_quote_draft`, `hub_deal_move_stage`, `hub_deal_update` and
`hub_space_trash` on **Needs approval**, or set them to **Blocked**. The **Always allow** button on
a prompt in a chat does the same for that one tool.

## 6. Turn it off

- Loop: `cancel the hub watch loop`, or close that session. Scheduled task: its page → **Paused**
  or **Delete** (its folder `~/.claude/scheduled-tasks/hub-watch/` stays; delete it too).
- Delete `~/.claude/skills/hub-watch/` and `<Hub room>\.hub-watch.json`.
- Restore `<Hub room>\.claude\settings.json` from its backup, or delete it if you created it.
- The crew-rule exception applies only while the watch is on, so it can stay. Log each line.

## Never

Bypass permissions, `--dangerously-skip-permissions` or Auto mode for them. Auto mode only if they
ask for it, explained first (`02-Internals\01-harness\PERMISSIONS.md`).

## Sources

`https://code.claude.com/docs/en/scheduled-tasks` (`/loop`) ·
`https://code.claude.com/docs/en/desktop-scheduled-tasks` ·
`https://code.claude.com/docs/en/routines` (cloud) ·
`https://code.claude.com/docs/en/permissions` (MCP rule names) ·
`https://claude.com/docs/connectors/getting-started` (connector tool permissions)
