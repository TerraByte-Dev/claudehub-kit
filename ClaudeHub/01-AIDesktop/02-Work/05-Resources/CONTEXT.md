# 05 — Resources  ·  CONTEXT

> **The shared shelf.** Templates, checklists, SOPs and reference material the other work rooms
> reach for. Built once, used everywhere.

## Identity
If something is done twice across clients, products or desks, the reusable part lands here: an
email template, a proposal outline, an onboarding checklist, a how-to for a tool. Rooms link
to these files; they don't keep their own copies.

## What goes here
- `templates/`: documents to copy and fill (proposal, invoice, intake form, email).
- `sops/`: step-by-step procedures, one per file, written so an agent or a new person could
  run them cold.
- `reference/`: stable notes worth keeping: a tool's quirks, a platform's limits (dated), a
  glossary.
- Not here: anything for one client (`../02-Clients/`), research briefs
  (`../../03-Research/`), large media (keep it outside git; note where it lives).

## Routing table
| Folder | Enter when… | Read first |
|--------|-------------|------------|
| _example:_ `sops/` | "how do I onboard a client?", "write this up so it's repeatable" | the SOP's own file |

Add a row when a folder is made. Remove the example row once the first real one lands.

## How Claude works here
1. **Look here before writing something new.** A template or SOP may already exist.
2. **Every repeat task leaves an SOP.** When work in another room is done the second time,
   write the generic steps here (no client names, no private details) and link it from that
   room.
3. **One purpose line on top of every file**: what it is and when to use it.
4. **Templates use `{placeholders}`**, never a real client's details.
5. **Date anything that goes stale** (prices of tools, platform limits, legal rules).
6. **Copy, don't move.** A room that needs a template copies it; the original stays here.

## Links
Work rooms → `../CONTEXT.md` · Research → `../../03-Research/`
