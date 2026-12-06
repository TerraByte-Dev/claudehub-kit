# TerraByte Kit

Your own Claude workspace, set up the way TerraByte runs its own:

- **A proper workspace** (the ICM way: numbered rooms, each with a note that tells Claude what
  happens there), plus the **ICM Doctor** to lay out new projects and fix tangled ones.
- **Your API keys kept out of files.** `secrets add` stores a key in Windows Credential Manager;
  Claude runs a tool with it through `run-with-secrets`, so keys never sit in `.env` files,
  chats or commits. `secrets audit` flags keys due for rotation, every use is logged by name,
  `secrets scan` looks for leaks, and three quarterly drills rehearse the bad days.
- **Connected to the TerraByte Hub**, so you and the crew hand work back and forth there
  instead of passing files around.

Already have a ClaudeHub, or an older kit from Tate? Same steps. Claude backs up your text and
settings files first (videos, `.git`, `.venv` and `.env` aren't copied; nothing touches them),
adds the kit next to your folders, and proves at the end that nothing of yours moved or changed.

## Just the Hub, from any AI app (5 minutes)

Sign in at https://hub.terrabytesolutions.com, open **People** and press **Connect my agent**.
Pick your app (the Claude app, Claude Code, ChatGPT on any plan, or something else) and follow
the steps one at a time until it shows **Connected ✓**. Then ask your agent "what needs me?".
Prefer it on one page? [`CONNECT.md`](CONNECT.md) has the address and short steps for Claude, Claude Code,
ChatGPT, Cursor and Grok.

## The whole kit (Windows 11, about an hour, most of it Claude working; one restart)

You need a **Claude Pro or Max** plan and the **Claude desktop app** (or Claude Code in a
terminal). For the Hub part, your `@terrabytesolutions.com` sign-in from Tate.

1. **Put `TerraByte-Kit.zip` in your Downloads folder.** Or skip this: the prompt downloads it
   from this page.
2. **Open Claude in the folder you normally use it in.** Desktop app: **Code** tab, **Select
   folder**. No such folder yet? Choose your user folder (`C:\Users\<you>`). Then, before you
   paste: click the **mode picker** beside Send and choose **Accept edits** (terminal: press
   Shift+Tab until it says *accept edits on*). That saves you a click on every file Claude writes.
3. **Paste the prompt in [`PROMPT.md`](PROMPT.md)** and press Enter.

Then click **Allow** when Claude asks to run a command (expect about 25; that's normal), answer
a few questions, and store your Hub key yourself: open a new terminal, run
`secrets add TB_HUB_TOKEN` and paste it at the hidden prompt (never into the chat). At the end you restart Claude once and paste one line: `Finish my TerraByte setup.`
That last part takes about 10 minutes.

Stopped halfway? Paste the prompt again; it picks up where it left off.

## First steps after setup

Your workspace splits your life in two. **`01-Personal`** is anything not aimed at money.
**`02-Work`** is anything aimed at making money, formal business or not: your business, side
hustles, freelance gigs, experiments, "trying to make money with X". Setup asks your business
name (none is fine) and any money projects you want folders for. Each room's `CONTEXT.md` tells
Claude what goes there.

```
ClaudeHub\01-AIDesktop\
  01-Personal\          01-Administration  02-Projects  03-Writing  04-Hobbies
  02-Work\
    <Your Business>\    (named at setup; "BusinessName" until then)
      01-Administration\  CRM  Finance  Sales  Legal  Operations  Brand  Ventures  Ops-Cockpit  Logs
                           INBOX.md  OUTBOX.md  TODO.md
      02-Production\      Clients  Products  Services  Sites  Content  Media  Resources
      03-Brand\
      04-Socials\
    <a side hustle>\     01-Administration  02-Production  03-Marketing (grows to the full set once it earns)
    hub\                the TerraByte Hub room
  03-Research\  04-Toolshed\
```

1. **Store your first API key.** Pick any key you have for a tool you use (a video, voice or AI
   service; HeyGen is just the example). Open a **new** terminal (Start menu, Terminal) and run
   `secrets add HEYGEN_API_KEY` (use the name that fits your key), then paste the key at the
   hidden prompt; it shows `*`. Then run `secrets list`: you see the name, never the value.
   Claude runs a tool with it as `run-with-secrets --only HEYGEN_API_KEY <command>`. Never paste
   a key into the chat.
2. **Build your first desk.** Open Claude in `ClaudeHub\01-AIDesktop\02-Work` and paste
   `Build my first desk.`
3. **Daily:** open `ClaudeHub\01-AIDesktop\02-Work\hub` and paste `What's waiting on me?`

Claude never posts, sends or approves anything without your ok in the chat (money, won/lost and
approvals are always your click in the Hub), and never moves, renames or deletes your files. The
one exception is the Hub watch below, which you turn on yourself and which writes only inside the
Hub.

## Make your Hub agent automatic (2 minutes)

Without this, you type "check the hub" and click **Allow** for every note your agent leaves.
With it, a `/hub-watch` pass runs every 30 minutes: it answers your Hub inbox, does what you
answered on your to-dos, and leaves `[working]` / `[needs you]` / `[done]` notes. It never sends
anything outside the Hub, and it never pays, approves or marks a deal won or lost.

- **Claude Code (recommended: the always-on loop).** Open Claude in
  `ClaudeHub\02-Internals\07-hub` and paste
  `Read hub-addon/AUTOMATIC.md and make my Hub agent automatic.` Claude installs the skill and
  stops the prompts for Hub reads and notes in your Hub room. Then, in a new session on
  `ClaudeHub\01-AIDesktop\02-Work\hub`, type `/loop 30m /hub-watch`. It runs while that session
  stays open, for up to 30 days; `cancel the hub watch loop` stops it. In the desktop app's
  **Code** tab, Claude sets it up as a **Scheduled** task instead, which runs while the app is open.
- **The Claude app's chat** (good for talking it through, not automatic): **Customize** →
  **Connectors** → **TerraByte Hub** → **Tool permissions**. Set the read and note tools to
  **Always allow**, and leave the ones that send, book or touch money on **Needs approval**.
  `AUTOMATIC.md` lists which are which.

## License

MIT (see [`LICENSE`](LICENSE)). The ICM methodology is the work of Jake Van Clief & David
McDermott. The TerraByte name and logo are not licensed for reuse.
