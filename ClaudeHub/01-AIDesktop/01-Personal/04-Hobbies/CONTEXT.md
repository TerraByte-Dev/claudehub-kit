# 04 — Hobbies  ·  CONTEXT

> **Games, music, making, sport, the outdoors.** One folder per hobby: getting better at it,
> or making things around it (a mod, a build, a map, a practice plan, a trip).

## Identity
The fun room. Some hobbies stay a notes file; some grow into a workshop with its own rooms
(a game with mods and tools, an instrument with a practice log and a repertoire). Both are fine.

## What goes here
- `<hobby>/`: a `CONTEXT.md` (what they want out of it), then whatever the hobby needs: a
  practice log, a build, a mod, a plan, references.
- Not here: a standalone app that isn't really part of the hobby (`../02-Projects/`), a guide
  meant for others (`../03-Writing/`), research briefs (`../../03-Research/`).

## Routing table
| Folder | Enter when… | Read first |
|--------|-------------|------------|
| _example:_ `chess/` | "chess", "my openings", "practice plan" | its `CONTEXT.md` |

Add the row when the folder is made. Remove the example row once the first real one lands.

## How Claude works here
1. **New hobby:** make `<hobby>/` with a short `CONTEXT.md` (copy
   `../../../02-Internals/00-setup/starters/side-project.md` and trim it): what they want, where
   they are now, what "better" looks like.
2. **Games: patch first.** Record the game's current version in its `CONTEXT.md` and re-check
   it before trusting anything that depends on it (meta, builds, drop rates).
3. **Games: rules before tools.** Before building anything that reads or changes a game, check
   its terms of service. Automating play, reading memory or altering the client is a ban risk:
   say so, and offer the legal route (official mod support, public APIs, stats they enter).
4. **Practice:** short, concrete sessions and a log they can see progress in. Measure the thing
   they care about (a time, a score, a song learned), not effort.
5. **Grows legs** (several stages, a mod pack, a long build) → lay it out with the ICM Doctor
   (`../../../03-Clinic/ICM Doctor/`) inside its folder.
6. **Large files** (renders, recordings, world saves) stay out of git; say where they live in
   the hobby's `CONTEXT.md`.
7. **Claude never posts, uploads or joins anything** for them; it prepares, they click.

## Links
Personal rooms → `../CONTEXT.md` · Research → `../../03-Research/` · Builder → `../../../03-Clinic/ICM Doctor/`
