# BusinessName  ·  CONTEXT

> **Your business**, laid out the way a working small company runs: run it, make and deliver the work, keep the brand, get it seen. Setup renames this folder to the business's name. No business yet? It stays `BusinessName`, ready for freelance work under your own name or the business you start later.

## What goes here
- Everything about a business **you own**: its back office, its work, its brand, its channels.
- Not here: work you do for someone else's business (an employer, a crew you help). Those desks go straight in `../` (see `../CONTEXT.md`). Personal projects go in `../../01-Personal/`.

## Routing table
| Folder | Enter when… | Read first |
|--------|-------------|------------|
| `01-Administration/` | money, clients and deals, pricing, contracts, SOPs, reports, "what's on my list?" | `01-Administration/CONTEXT.md` |
| `02-Production/` | doing the work: clients' jobs, products, services, sites, content, media | `02-Production/CONTEXT.md` |
| `03-Brand/` | logo, colours, type, voice, brand rules | `03-Brand/CONTEXT.md` |
| `04-Socials/` | the business's social channels: ideas, posts, what went out | `04-Socials/CONTEXT.md` |

## How Claude works here
1. **Route, don't dump.** Read this table, then only the room the job belongs to.
2. **One source of truth per fact:** clients and deals in `01-Administration/CRM/`, money in `01-Administration/Finance/`, prices in `01-Administration/Sales/`. Other files point there.
3. **Claude never sends, posts, signs or pays.** It drafts; you act from your own accounts.
4. **Keep the map true.** A new room gets a row in its parent's table in the same turn.
5. No keys, passwords or account numbers in any file; keys live in secrets-kit.

## Links
Work rooms → `../CONTEXT.md` · Who you are → `../../ABOUT-ME.md`
