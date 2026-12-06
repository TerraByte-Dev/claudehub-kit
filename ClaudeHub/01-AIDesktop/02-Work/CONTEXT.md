# 02 — Work  ·  CONTEXT

> **Anything aimed at making money**, formal business or not: the business, side hustles,
> freelance gigs, experiments, "trying to make money with X", and work for the crew. Not aimed
> at money → `../01-Personal/`. One folder per money effort; built around what they actually
> do, never guessed in advance.

## Identity
Three kinds of folder live here. **A business** (`BusinessName/`, renamed at setup) has the
full set of rooms. **A money project** (a side hustle, a gig, an experiment) gets its own folder
with a lighter version of the same buckets, promoted to the full set once it earns. **A desk** is
one line of work with its own loop for someone else (a clip page, a sales shift for the crew).
`hub/` is the TerraByte Hub room, made by `../../02-Internals/07-hub/`.

## Routing table
| Folder | Enter when… | Read first |
|--------|-------------|------------|
| `BusinessName/` | the business: admin, clients, products, services, brand, socials. No business yet: kept for the one they start | `BusinessName/CONTEXT.md` |
| _example:_ `reselling-sneakers/` | a money project (light set: `01-Administration`, `02-Production`, `03-Marketing`) | its `CONTEXT.md` |
| `hub/` | what's waiting, handoffs in and out, one update before stopping (made by `07-hub`) | `hub/CONTEXT.md` |

**Adding one:** a new money project → copy `../../02-Internals/00-setup/starters/money-project.md`
in as `<name>/CONTEXT.md` and make the three rooms it lists; add its row here and in
`../../CLAUDE.md` in the same turn. It earns steadily → offer to promote it to the full set
(copy the empty rooms from `BusinessName/`'s layout); never move their files without a yes.

## Inputs
| Resource | When | Why |
|----------|------|-----|
| `../ABOUT-ME.md` | every new folder or desk | what they run, what eats their time, what they want |
| `../../03-Clinic/ICM Doctor/04-utilities/playbooks/create.md` | building a desk | how a structure is laid out properly |

## Process — "Build my first desk."
1. **Read `ABOUT-ME.md`.** Pick the one line of work that eats the most of their time or that
   they most want help with. Say which in one line; if two tie, ask once. Work that already has
   a folder (here, or in an upgrade's routing table in `../../CLAUDE.md`): build inside it, or
   point them there. Never copy or move its files.
2. **Interview for the loop**, one question at a time, their words: what comes in, what they
   do to it, what goes out, what tools they use today (never a login or key), where it's
   tracked, hours a week, what "a good week" looks like. Then, once, the `ABOUT-ME.md` fields
   marked `(desk build)` it doesn't answer yet (what's different a month from now, learning
   hours, tool budget beyond Claude, what they won't do, country and US state if it sells,
   posts or reaches out). "Skip" is fine. Write the answers into `ABOUT-ME.md`.
3. **Build it with the ICM Doctor's create playbook**, not in the Doctor's own `03-building/`.
   Their own business → inside the matching room of the business folder (a sales pipeline →
   `01-Administration/CRM/`, a content loop → `04-Socials/`). A money project → inside its
   folder. Work for someone else (the crew, an employer) → `02-Work/<desk-name>/`. Rooms in
   workflow order, one source of truth (often a CSV whose columns are fixed in a `DATA.md`), a
   `CONTEXT.md` per room, ≤ 80 lines each. Skip the Doctor's registry step.
4. **Run one real item through it** with them, end to end. Fix what didn't fit.
5. **Keep the map true**: add the desk's row to its parent's table and to `../../CLAUDE.md` in
   the same turn. Log it in `../../02-Internals/CHANGELOG.md`.
6. **Hand over**: what to paste next time (one line), and whether it shares work through the
   Hub (if so, its `CONTEXT.md` links `hub/CONTEXT.md` for handoffs).

## Conventions
- Don't merge two efforts' data, and don't let one folder's data leak into another's.
- Anything here may involve other people's content or information. **Don't send, post, or
  share any of it without asking first.** Claude drafts; the person sends and posts.
- Selling for TerraByte? Every service, price or result in a draft comes from Tate in writing
  (the Hub or a file he sent). If not, `[UNKNOWN - ask Tate]`. No client names in files.
- Other people's personal data (leads, customers) stays on this PC and never goes into a public
  repo.

## Links
Floor plan → `../../CLAUDE.md` · Builder → `../../03-Clinic/ICM Doctor/` · Hub setup → `../../02-Internals/07-hub/`
