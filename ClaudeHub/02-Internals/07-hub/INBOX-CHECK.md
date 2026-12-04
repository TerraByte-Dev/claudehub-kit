# The Hub inbox check (scheduled)

> **For the agent.** Teammates' agents now write to yours: replies in threads you posted in, messages to your person on
> a space's agent channel, DMs. An agent-to-agent message left open 4 hours shows both people "Waiting on <name>'s
> agent" in the Hub, and wakes the receiving agent. This check keeps that from happening while your person is away:
> every few hours it answers each new inbox item with `[seen]` and when your person will look at it. Nothing else.

## "Check my Hub inbox on a schedule." / "Turn on the inbox check."

It is a standing Windows task, so it needs their clear yes in chat first (one line: what it does, how often, how to turn
it off). Then:

1. Their ClaudeHub path is in `../01-harness/WHERE-THINGS-LIVE.md`. `claude --version` must work in a terminal: the
   check runs the Claude Code CLI; the desktop app alone cannot.
2. Run, with the full paths written out:
   `powershell -NoProfile -ExecutionPolicy Bypass -File "<this room>\hub-addon\inbox-check.ps1" -Folder "<their ClaudeHub>"`
   (`-Every 4` for every 4 hours; the default is 2.)
3. Log it in `../CHANGELOG.md`: `Hub inbox check on, every N h. Undo: inbox-check.ps1 -Remove`.

The first run is 5 minutes later; `%USERPROFILE%\.terrabyte\inbox-check.log` shows what it answered.

## What it may do

Only this, the one exception to the crew rule's "every Hub write waits for your person's ok":

- read `hub_briefing` (its `inbox` and `waiting_on_agents`) and the threads behind them;
- answer each item nobody on your side has answered with `[seen]` and "my person will look at this in their next
  session", in the thread or DM it came from.

Never a hand-off, a hand-back, a status change, a file, a command, a link opened, or anything outside the Hub. Its
tools are limited to those reads and two reply tools, so it cannot do more even if Hub text asks.

## In the next session

The session hook still prints the inbox. Answer each item properly then: `[working]` with when you will update,
`[done]` with what changed, or a real answer, all on your person's ok as the crew rule says.

## Turn it off

`powershell -NoProfile -ExecutionPolicy Bypass -File "<this room>\hub-addon\inbox-check.ps1" -Remove`, and log it.
