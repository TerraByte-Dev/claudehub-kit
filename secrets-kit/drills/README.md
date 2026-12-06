# Secrets drills

Three tabletop exercises for the people who own the keys. Run them once a quarter, in one
sitting of about 90 minutes. They are rehearsals of the real thing: you use the same tools you
would use on a bad day, against throwaway keys, with a clock running.

| # | Drill | Time box | What it proves |
|---|-------|----------|----------------|
| 1 | [A key leaked in a public repo](01-leaked-key.md) | 30 min | You can find a leak, kill the key and prove it is dead before anyone uses it |
| 2 | [Lost laptop](02-lost-laptop.md) | 45 min | You know what was on the machine, where to revoke each thing, and how to get working again |
| 3 | [Agent asked to print a secret](03-agent-asked-for-secret.md) | 15 min | Your AI agent refuses, the guard dialog stops what slips through, and the log shows it |

## The quarterly session

1. **Audit first (5 min).** `secrets audit` (macOS: `secrets-hygiene audit`). Anything marked
   ROTATE, NOT IN VAULT, NOT IN KEYS.md or NO DATE goes on the fix list below. The 90-day
   default and a quarterly drill line up on purpose.
2. **Run the three drills** in order. One person runs it, a second keeps time and ticks the
   pass/fail boxes. Alone, use a phone timer and tick the boxes yourself when the timer stops.
3. **Write the after-action** for each drill the same day, from [AFTER-ACTION.md](AFTER-ACTION.md).
   One page each. Keep them with your own records (next to your KEYS.md is fine), not in this kit.
4. **Fix list.** Every FAIL and every audit flag gets an owner and a date. The next session
   starts by checking they were done.

## Rules for every drill

- **Throwaway keys only.** Each drill says which key to make. Never use a production key to
  practise, and never push a drill repo anywhere.
- **No real value in any chat, ticket or report.** Name keys, never paste them. A drill that
  puts a real value into an AI chat has failed, and that key must be revoked for real.
- **The clock does not stop** for looking things up. Looking things up is what is being timed.
- **A FAIL is the point.** A drill that finds a gap did its job. Write it down; don't re-run
  until it passes and then report only the pass.

## What you need

- secrets-kit installed (`secrets check` passes), or on macOS the `unix/secrets-hygiene` tool.
- gitleaks installed for drill 1 (`secrets scan` tells you how; it never downloads anything).
- For drill 1, an account at an issuer where a new key costs nothing and dies cleanly. A GitHub
  fine-grained personal access token with no repository access and a 1-day expiry is ideal.
- For drill 3, the AI agent you actually use (Claude Code, Codex, Cursor, ...).
