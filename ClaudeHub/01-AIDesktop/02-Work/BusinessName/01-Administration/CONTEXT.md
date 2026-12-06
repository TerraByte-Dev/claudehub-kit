# 01 — Administration  ·  CONTEXT

> **The back office, run through Claude.** You say what you need in plain words ("add a lead", "are we making money?", "draft an NDA"); Claude finds the room below, reads its `CONTEXT.md` and does the work.

## What goes here
- One room per back-office job (table below), plus `INBOX.md`, `OUTBOX.md` and `TODO.md`.
- Not here: the work itself (`../02-Production/`), brand rules (`../03-Brand/`).

## Routing table
| Folder | Enter when… | Read first |
|--------|-------------|------------|
| `CRM/` | leads, accounts, deals, pipeline, "where's the business?" | `CRM/CONTEXT.md` |
| `Finance/` | income, expenses, invoices, profit, break-even, runway | `Finance/CONTEXT.md` |
| `Sales/` | pricing, a quote, a proposal, a discovery call, qualifying a lead | `Sales/CONTEXT.md` |
| `Legal/` | contracts (MSA, SOW, NDA), compliance, company facts, a legal question | `Legal/CONTEXT.md` |
| `Operations/` | onboarding a client, the monthly close, tools you pay for, SOPs | `Operations/CONTEXT.md` |
| `Brand/` | asking for a brand asset: logo, icon, social image, image prompt | `Brand/CONTEXT.md` |
| `Ventures/` | a new revenue line or experiment, "what should we try next?" | `Ventures/CONTEXT.md` |
| `Ops-Cockpit/` | the app or automations you want to run the business from | `Ops-Cockpit/CONTEXT.md` |
| `Logs/` | write a report, the day's session notes, find an old result | `Logs/CONTEXT.md` |

## Talking to Claude here (inbox and outbox)
- `INBOX.md`: you write requests here when you're away from the chat (`### YYYY-MM-DD HH:MM — title`,
  then the ask). An entry without `[done]` is open.
- `OUTBOX.md`: Claude answers here in the same format and marks the inbox entry `[done]`.
- `TODO.md`: loose items as `- [ ]` rows; anything with a date also gets a calendar event, on your yes.
- Long results (a report, an audit, a data pull) → `Logs/Reports/YYYY-MM-DD-<slug>.md`, linked from
  `OUTBOX.md`. The day's running notes → `Logs/Sessions/YYYY-MM-DD-session.md`.

**Session start:** read `INBOX.md` (work every open entry), glance at `TODO.md` for anything due
soon, and write one dated line to `OUTBOX.md` saying what you're picking up.

## How Claude works here
1. **Match the request to a row, read that room's `CONTEXT.md`, do it.** A request that spans rooms gets chained (a won deal → CRM, then Legal, then Operations).
2. **Don't invent commands or numbers.** No row fits: say so and suggest the closest room.
3. **Claude never sends, posts, signs or pays.** It drafts; you act from your own accounts.
4. **Log what matters**: a decision or answer worth keeping goes in the day's session file.

## Links
Business → `../CONTEXT.md` · Research → `../../../03-Research/`
