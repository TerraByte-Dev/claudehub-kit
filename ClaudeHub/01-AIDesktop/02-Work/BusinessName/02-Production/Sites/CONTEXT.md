# Sites  ·  CONTEXT

> **Websites you run**, yours or clients': one folder per site with where it's hosted and how it's deployed.

## What goes here
- `<site>/`: the code (or where its repo lives), a `CONTEXT.md` with domain, host, how to deploy, who owns it.

## Routing table
| Folder | Enter when… | Read first |
|--------|-------------|------------|
| _example:_ `main-site/` | "update the homepage", "is the site up?" | its `CONTEXT.md` |

Add a row when a folder is made. Remove the example row once the first real one lands.

## How Claude works here
1. **Never deploy without your ok.** Show the change first (a preview or a screenshot).
2. **No hosting or DNS keys in files**; run deploys through `run-with-secrets`.
3. **Check it live after a deploy** and say what you checked.
4. A client's site also links its folder in `../Clients/`.

## Links
Production → `../CONTEXT.md`
