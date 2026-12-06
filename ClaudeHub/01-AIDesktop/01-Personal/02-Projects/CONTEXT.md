# 02 — Projects  ·  CONTEXT

> **Things they build for themselves.** An app, a script, a bot, a site, a small tool. One
> folder per project, each with its own `CONTEXT.md` from the side-project starter.

## Identity
The personal workshop. A project lives here from the first idea to done (or shelved). The
status column below is the source of truth for which ones are live.

## What goes here
- A project folder per build: brief, milestones, code, notes.
- Ideas that aren't started yet: a folder with only a `CONTEXT.md` and status `idea`.
- Not here: research briefs (`../../03-Research/`), anything for money or the crew
  (`../../02-Work/`), a game mod or tracker that is really part of a hobby (`../04-Hobbies/`).

## Routing table
| Folder | Status | Enter when… | Read first |
|--------|--------|-------------|------------|
| _example:_ `price-tracker/` | idea · active · shelved · done | "the price tracker", "watch that item" | its `CONTEXT.md` |

Add the row in the same turn the folder is made. Remove the example row once the first real
one lands.

## How Claude works here
1. **New project:** make `<name>/`, copy
   `../../../02-Internals/00-setup/starters/side-project.md` in as its `CONTEXT.md`, fill it in
   with them, add the row above with status `idea` or `active`.
2. **Building:** follow `../../../02-Internals/05-field-guide/BUILDING.md`: a one-page brief,
   milestones they can each see working, prove it, commit.
3. **Show it running** before calling a milestone done. Say what was tested and what wasn't.
4. **Back it up** with git once it has more than a few files
   (`../../../02-Internals/06-github/CONTEXT.md`).
5. **Keys:** read from the environment and run with `run-with-secrets`; never in a file.
6. **Shelve, don't delete.** A project they stop gets status `shelved`; its folder stays.
7. **Grows into something bigger** (several stages, weeks of work) → lay it out with the ICM
   Doctor (`../../../03-Clinic/ICM Doctor/`). Starts earning money → it belongs in
   `../../02-Work/`; ask before moving anything.

## Links
Personal rooms → `../CONTEXT.md` · Building → `../../../02-Internals/05-field-guide/BUILDING.md` ·
Starter → `../../../02-Internals/00-setup/starters/side-project.md`
