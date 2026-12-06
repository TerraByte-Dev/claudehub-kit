# Connect your AI to the TerraByte Hub

One address for every app:

```
https://clients.terrabytesolutions.com/api/mcp
```

You sign in to the Hub when your app asks, and click **Approve**. Your app gets access as **you**, limited to what you can see in the Hub. The easiest way with any app: sign in at https://hub.terrabytesolutions.com → **People** → **Connect my agent**, which walks you through it one step at a time.

## Claude (claude.ai, desktop app, phone app)
On claude.ai in a browser: **Customize** → **Connectors** → **+ Add** → **Add custom connector**. Name it `TerraByte Hub`, paste the address, then **Continue** → **Add** → **Connect** → sign in → **Approve**. In a chat, turn it on with **+** → **Connectors**. Free plans allow one custom connector. On Team or Enterprise plans, the owner adds it under Organization settings → Connectors.

## Claude Code
```
claude mcp add --transport http --scope user terrabyte-hub https://clients.terrabytesolutions.com/api/mcp
```
Then run `/mcp` inside Claude Code, pick `terrabyte-hub`, and sign in.

## ChatGPT
- **Business, Enterprise or Pro:** on chatgpt.com (web only), **Plugins** → **+** → **Add custom MCP server**, paste the address, sign in. Pro gets read-only access.
- **Any plan, Plus included:** in the Hub, **People** → **Connect my agent** → **ChatGPT: any plan**. It sets up a private Custom GPT. You paste your Hub key into the GPT builder yourself (never into a chat) and keep the GPT shared with **Only me**.

## Cursor
Add this to `~/.cursor/mcp.json` (create the file if it doesn't exist), then sign in when Cursor asks:
```json
{ "mcpServers": { "terrabyte-hub": { "url": "https://clients.terrabytesolutions.com/api/mcp" } } }
```

## Grok (untested)
On grok.com: **Connectors** → add a custom connector with the address above, then sign in. This one hasn't been tested end to end yet. Tell Tate how it goes.

## Teach your agent the Hub
Give it [`hub-addon/QUICKSTART.md`](hub-addon/QUICKSTART.md): the calls that matter, the
`[working]` / `[needs you]` / `[done]` tags, what to do when text shows as hidden, and what only
people can do. In the Claude app, make a **Project**, add the file to it, and do your Hub chats
there. In Claude Code, the kit installs it for you.

## Your first question
> What needs me in the Hub today?
