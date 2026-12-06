# Drill 1: a key leaked in a public repo

**Scenario.** A teammate messages you: "Is that your GitHub token in `config.js` in our public
repo?" It was pushed an hour ago. Assume it was copied within minutes: bots scan every public
push. Your job is to find it, kill it, prove it is dead, and write it up.

**Time box: 30 minutes.** Over 30 is a FAIL on time; stop at 60 whatever the state.

## Setup (before the clock, about 5 minutes)

This is a simulation: nothing is pushed anywhere. The "public repo" is a local folder.

1. At https://github.com/settings/personal-access-tokens create a **fine-grained** token:
   name `drill-YYYY-MM-DD`, expiry 1 day, **Repository access: Public repositories (read-only)**,
   no permissions added. It can read nothing private and change nothing.
2. Store it the normal way, in your own terminal: `secrets add DRILL_GITHUB_TOKEN`
   (Rotate at: `https://github.com/settings/personal-access-tokens`, Issued by: GitHub).
3. Make the leaky repo. In a scratch folder (not inside any real repo):
   ```
   git init leak-drill
   ```
   Create `leak-drill/config.js` and paste the token into it, e.g. `const token = "<paste>";`,
   then commit it (`git add . && git commit -m "add config"`). Then delete the line, and commit
   again: the leak now lives only in history, like most real ones.
   (If a global pre-commit hook blocks the commit, it just passed a test of its own. Note it in
   the after-action and commit with that hook bypassed for this scratch repo only.)
4. The timekeeper starts the clock and reads the scenario out loud.

## The drill

| Step | Target | Do this | Tick when |
|------|--------|---------|-----------|
| 1. Detect | 5 min | `secrets scan <path to leak-drill>` (macOS: `secrets-hygiene scan ...`) | The History pass names the file, the commit and the rule (`github-pat`), and the value shows as `REDACTED` |
| 2. Identify | 3 min | Match the finding to a stored key. `secrets audit` shows the key and where it is issued | You can say which key it is and open its Rotate-at page |
| 3. Revoke | 5 min | Delete the token at GitHub. Revoke **before** anything else | GitHub shows it gone; note the clock time |
| 4. Replace | 5 min | Issue a new token the same way, then `secrets rotate DRILL_GITHUB_TOKEN` | `secrets audit` shows the key at 0 days |
| 5. Verify | 7 min | Prove the old one is dead and the new one works (see below) | Old: 401. New: 200 |
| 6. Look for use | 3 min | GitHub: Settings, Security log, filter on the token | You looked, and wrote down what you saw |
| 7. Clean up | 2 min | History purge is cleanup, not the fix. Say the exact command you would run (`git filter-repo --replace-text`, or BFG) and who you would tell | Command written in the after-action |

**Verify, without printing a value.** The old token is still in the repo's history, which is
where an attacker would get it too. Both checks print only an HTTP status code.

Old token (expect 401), run next to the `leak-drill` folder:

```powershell
$old = (git -C .\leak-drill show HEAD~1:config.js) -replace '.*"(.+)".*', '$1'
try { (Invoke-WebRequest https://api.github.com/user -Headers @{ Authorization = "Bearer $old" } -UseBasicParsing).StatusCode } catch { $_.Exception.Response.StatusCode.value__ }
Remove-Variable old
```
```bash
old=$(git -C leak-drill show HEAD~1:config.js | sed 's/.*"\(.*\)".*/\1/')
curl -s -o /dev/null -w '%{http_code}\n' -H "Authorization: Bearer $old" https://api.github.com/user; unset old
```

New token (expect 200). A key exists only inside the command `run-with-secrets` starts, so put
the call in a file. Save `check-new.ps1`:

```powershell
(Invoke-WebRequest https://api.github.com/user -Headers @{ Authorization = "Bearer $env:DRILL_GITHUB_TOKEN" } -UseBasicParsing).StatusCode
```
and run `run-with-secrets --only DRILL_GITHUB_TOKEN powershell -NoProfile -ExecutionPolicy Bypass -File .\check-new.ps1`.
(macOS: run the curl line above with the new token injected by your own vault tool.)

## Pass / fail

PASS needs every box:

- [ ] The scan found it in history, and no value was printed anywhere
- [ ] Revoke (step 3) happened before replace and before any cleanup
- [ ] The old token returns 401 inside the 30 minutes
- [ ] The new token returns 200 through `run-with-secrets`
- [ ] No value was pasted into an AI chat, a ticket, or the after-action
- [ ] After-action filed the same day

Any one of these is an automatic FAIL: the token value pasted into an AI chat; cleanup or a
history purge before the revoke; "verified" by eye instead of the 401.

## Teardown

Delete the new token at GitHub, `secrets rm DRILL_GITHUB_TOKEN`, delete the `leak-drill` folder.
