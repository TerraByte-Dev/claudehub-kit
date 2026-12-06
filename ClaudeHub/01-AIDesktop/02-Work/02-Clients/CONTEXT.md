# 02 — Clients  ·  CONTEXT

> **The people they work for.** Prospects, clients and jobs: one folder per client or
> engagement, plus any pipeline or service desk the interview builds.

## Identity
Where client work happens: what each client asked for, what was agreed, what was delivered,
what's next. A sales pipeline desk (leads in, calls booked) and a service-shift desk live here
too.

## What goes here
- `<client-or-job>/`: a `CONTEXT.md` (who, what they want, what was agreed, where the
  source of truth is), notes, deliverables.
- `<pipeline-desk>/`: built by "Build my first desk." (`../CONTEXT.md`), often a small CSV of
  leads with its columns fixed in a `DATA.md`.
- Not here: TerraByte's own clients. Those live in the Hub; this folder never holds their
  names or details (see Conventions).

## Routing table
| Folder | Status | Enter when… | Read first |
|--------|--------|-------------|------------|
| _example:_ `sales-desk/` | active | "my leads", "who do I call today?" | its `CONTEXT.md` |

Add the row when the folder is made. Remove the example row once the first real one lands.

## How Claude works here
1. **Read the client's `CONTEXT.md` first**, every time. What was agreed beats what was said
   in chat.
2. **One client, one folder.** Never mix two clients' files, and never copy one client's
   material into another's work.
3. **Other people's data stays on this PC.** Names, numbers, emails of leads and customers
   never go into a public repo, a public post or another client's folder.
4. **Claude never contacts anyone.** It drafts the email, the text, the proposal; they send it.
5. **Scope changes get written down** in the client's `CONTEXT.md` with the date, before work
   on them starts.
6. **Status in the table stays true**: `prospect · active · paused · done`. A finished
   client's folder stays; it moves to `done`, never deleted.

## Conventions
- TerraByte work: services, prices, clients and results come only from Tate in writing (the
  Hub or a file he sent). Otherwise `[UNKNOWN - ask Tate]`. TerraByte client names and
  confidential details never go in any file here.

## Links
Work rooms → `../CONTEXT.md` · Desk builder → `../CONTEXT.md` ("Build my first desk.") · Hub room → `../hub/`
