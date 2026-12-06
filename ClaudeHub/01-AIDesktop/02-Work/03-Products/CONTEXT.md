# 03 — Products  ·  CONTEXT

> **What they make once and deliver many times.** A product, a service package, a template, a
> site, a demo. One folder per offer.

## Identity
The difference from `../02-Clients/`: a client folder is one job for one person; a product
folder is the repeatable thing that gets sold or delivered to many. When the same work has been
done for three clients, it probably belongs here.

## What goes here
- `<offer>/`: a `CONTEXT.md` (what it is, who it's for, what's included, where its price
  lives), the build or source, a delivery checklist, a demo.
- A product they help build for someone else (a crew project, an open-source tool): its desk
  goes here, linked to wherever the real repo lives.
- Not here: one-off client work (`../02-Clients/`), marketing for the offer
  (`../04-Marketing/`), shared templates (`../05-Resources/`).

## Routing table
| Folder | Status | Enter when… | Read first |
|--------|--------|-------------|------------|
| _example:_ `website-package/` | draft · selling · retired | "the website offer", "what's included?" | its `CONTEXT.md` |

Add the row when the folder is made. Remove the example row once the first real one lands.

## How Claude works here
1. **What's included is written down** before anything is sold: one list in the offer's
   `CONTEXT.md`. Delivery follows that list.
2. **One price source.** The price lives in one place (their pricing file, or the Hub for
   TerraByte work); every other file points to it.
3. **Every delivery leaves a checklist**: the steps, in order, so the next delivery is faster
   and someone else could run it. Generic steps go to `../05-Resources/`.
4. **Demos use made-up data.** No real client's names, numbers or files in a demo.
5. **Code** follows `../../../02-Internals/05-field-guide/BUILDING.md` and is backed up with git
   (`../../../02-Internals/06-github/CONTEXT.md`). Keys run through `run-with-secrets`.
6. **Retire, don't delete.** An offer they stop selling gets status `retired`.

## Conventions
- TerraByte offers, prices and results come only from Tate in writing (the Hub or a file he
  sent). Otherwise `[UNKNOWN - ask Tate]`.

## Links
Work rooms → `../CONTEXT.md` · Building → `../../../02-Internals/05-field-guide/BUILDING.md`
