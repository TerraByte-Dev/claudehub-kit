# Products  ·  CONTEXT

> **What you build and sell or run.** Software, tools, digital products: from idea to shipped.

## What goes here
- `<product>/`: a brief, milestones, the code (or where the repo lives), release notes.
- Ideas not started yet: a folder with only a `CONTEXT.md` and status `idea`.

## Routing table
| Folder | Enter when… | Read first |
|--------|-------------|------------|
| _example:_ `booking-widget/` | "the widget", the next release | its `CONTEXT.md` |

Add a row when a folder is made. Remove the example row once the first real one lands.

## How Claude works here
1. **Build by** `../../../../../02-Internals/05-field-guide/BUILDING.md`: brief, milestones, prove it, commit.
2. **Back it up with git** (`../../../../../02-Internals/06-github/CONTEXT.md`).
3. **Keys are read from the environment** and run with `run-with-secrets`, never written to a file.
4. **Status** (`idea · active · shipped · retired`); a retired product's folder stays.

## Links
Production → `../CONTEXT.md`
