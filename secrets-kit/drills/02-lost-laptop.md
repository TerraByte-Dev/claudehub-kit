# Drill 2: lost laptop

**Scenario.** 9:00 on a Monday. The laptop you work on was taken from your car overnight. It was
asleep, not shut down. Every key in your vault, your browser sessions and your AI agent's logins
were on it. From a phone or another computer, work out what is exposed, start revoking in the
right order, and show how you would be working again by tomorrow.

**Time box: 45 minutes.** This is a tabletop: you walk the whole list and actually open each
revoke page, but you only really rotate one low-risk key. Do the drill **without touching the
laptop it simulates**: use a phone or a second computer for everything.

## Phase 1: what is exposed (10 minutes)

- [ ] **Can you see your key list without the laptop?** KEYS.md holds names, issuers and revoke
      URLs, never values, so a copy is safe in your password manager or cloud drive. No copy
      reachable in 5 minutes = FAIL on this box; it is the first fix.
- [ ] **Was the disk encrypted?** BitLocker or Device encryption (Windows), FileVault (macOS).
      Know the answer before the drill: `manage-bde -status C:` (admin) or Settings, Privacy &
      security, Device encryption; on macOS `fdesetup status`. Not encrypted, or "not sure":
      treat **every** key as stolen. Encrypted, asleep, with a strong sign-in: the vault is
      likely safe, but signed-in sessions are not; revoke anyway, starting from the top.
- [ ] List what else lived there besides the vault: browser sessions (email, bank, hosting,
      registrar), AI tools (Claude Code, Codex, Cursor logins), `gh` / cloud CLIs (Vercel,
      Cloudflare, AWS, gcloud), SSH keys, git credentials, the password manager app itself.

## Phase 2: revoke in blast-radius order (25 minutes)

Open each page and find the exact button. Time how long each takes to find. Really rotate only
the one key you picked as low-risk; for the rest, note "found in N min" in the after-action.

| Order | What | Where |
|-------|------|-------|
| 1 | Email account sessions (it resets everything else) | Google: myaccount.google.com/device-activity; Microsoft: account.microsoft.com/devices |
| 2 | Password manager: sign the lost device out | Your password manager's devices page |
| 3 | Money: bank, payments, invoicing keys | KEYS.md Rotate-at for each |
| 4 | Hosting, DNS, registrar, cloud master tokens; database owner URLs | KEYS.md Rotate-at |
| 5 | Code: GitHub sessions, tokens and SSH keys | github.com/settings/sessions, /tokens, /keys |
| 6 | AI and other metered APIs (spend can run up fast) | KEYS.md Rotate-at |
| 7 | Everything else in KEYS.md | KEYS.md Rotate-at |
| 8 | The device itself: locate, lock, remote wipe | Windows: account.microsoft.com/devices, Find my device; Apple: icloud.com/find |

- [ ] Every key in KEYS.md has a revoke location you could reach. A row with `-` in Rotate at,
      for a real secret, is a FAIL for that row: write it on the fix list.
- [ ] Self-generated keys (signing, encryption, backup keys) are listed with what breaks when
      they change (sessions end, backups become unreadable). Know which ones you must NOT
      rotate blindly.

## Phase 3: the restore path (10 minutes)

Walk it on paper, in order, for a new machine:

1. Install the kit (`install.ps1`), restore KEYS.md from your copy.
2. For each key: issue a new one at its Rotate-at page and `secrets add NAME`. A new machine
   gets **new** keys, never the old values.
3. **Keys you cannot re-issue** (backup encryption keys, anything marked "keep a copy"): get each
   from your password manager now, during the drill.
   - [ ] Every "keep a copy" key was retrievable. One missing = FAIL; those backups are gone
         if the laptop is.
4. `secrets check` passes, `secrets audit` shows everything at 0 days.

## Pass / fail

PASS needs every box ticked above, inside 45 minutes, plus:

- [ ] The one real rotation finished: old key revoked, new key stored, `secrets audit` at 0 days
- [ ] You never needed the "lost" laptop
- [ ] After-action filed with the time-to-find for every revoke page

## Teardown

Nothing to undo except the key you rotated, which stays rotated. Put KEYS.md copies and missing
revoke URLs on the fix list if the drill found them.
