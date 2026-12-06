#!/usr/bin/env bash
# run-hygiene-tests.sh - checks for unix/secrets-hygiene (macOS, Linux, Git Bash).
#
#   bash tests/run-hygiene-tests.sh
#
# Uses fixture KEYS.md files and stub gitleaks programs in a temp folder. Never reads
# or writes a keychain item: on macOS the audit tests point --prefix at a kit-test:
# prefix with no items, so every key reads NOT IN VAULT there.

set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
TOOL="$HERE/../unix/secrets-hygiene"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/kit-test-XXXXXX")"
trap 'rm -rf "$TMP"' EXIT
pass=0; fail=0
check() { # id, description, condition-exit-code
  if [ "$3" -eq 0 ]; then pass=$((pass + 1)); printf '  [PASS] %-7s %s\n' "$1" "$2"
  else fail=$((fail + 1)); printf '  [FAIL] %-7s %s\n' "$1" "$2"; fi
}
days_ago() { date -u -d "$1 days ago" +%Y-%m-%d 2>/dev/null || date -u -v-"$1"d +%Y-%m-%d; }

OLD=$(days_ago 200); NEW=$(days_ago 3)
cat > "$TMP/KEYS.md" <<EOF
# fixture
<!-- keys:begin -->
| Key | Purpose | Issued by | Rotate at | Scope | Last rotated | Guarded |
|-----|---------|-----------|-----------|-------|--------------|---------|
| KIT_TEST_OLD | t | t | https://example.test/rotate-old | - | $OLD | - |
| KIT_TEST_NEW | t | t | https://example.test/rotate-new | - | $NEW | - |
| KIT_TEST_NODATE | t | t | - | - | - | - |
<!-- keys:end -->
EOF
grep -v KIT_TEST_NODATE "$TMP/KEYS.md" > "$TMP/KEYS-dated.md"

echo
echo "secrets-hygiene tests  ($(uname -s))"
PFX="kit-test:$$:"
mac=0; [ "$(uname -s)" = Darwin ] && mac=1

out=$("$TOOL" audit --keys "$TMP/KEYS.md" --prefix "$PFX"); rc=$?
if [ $mac -eq 1 ]; then
  echo "$out" | grep -Eq 'KIT_TEST_OLD +- +NOT IN VAULT +https://example.test/rotate-old'; check AUD-1 'macOS: a key with no Keychain item is NOT IN VAULT, URL shown' $?
else
  echo "$out" | grep -Eq "KIT_TEST_OLD +200d +ROTATE +https://example.test/rotate-old"; check AUD-1 'a 200-day-old key is ROTATE, with its rotation URL' $?
  echo "$out" | grep -Eq 'KIT_TEST_NEW +3d +ok '; check AUD-2 'a 3-day-old key is ok' $?
  echo "$out" | grep -Eq 'KIT_TEST_NODATE +- +NO DATE +\(none recorded'; check AUD-3 'no date and no URL are both called out' $?
fi
[ $rc -eq 1 ]; check AUD-4 'exit 1 when anything is flagged' $?
"$TOOL" audit --keys "$TMP/KEYS-dated.md" --days 365 --prefix "$PFX" >/dev/null; rc=$?
if [ $mac -eq 0 ]; then [ $rc -eq 0 ]; check AUD-5 '--days 365 with dated keys: exit 0' $?; fi
"$TOOL" audit --keys "$TMP/KEYS.md" --days soon >/dev/null 2>&1; [ $? -eq 2 ]; check AUD-6 'bad --days is a usage error (exit 2)' $?
"$TOOL" audit --keys "$TMP/missing.md" >/dev/null 2>&1; [ $? -eq 2 ]; check AUD-7 'missing KEYS.md is a usage error (exit 2)' $?

# ---- scan, with stub gitleaks programs (no real scanner needed) ----
mkdir -p "$TMP/bin-hit" "$TMP/bin-clean" "$TMP/bin-none" "$TMP/repo/.git" "$TMP/plain"
printf '#!/bin/sh\necho "$@" >> "%s/args.txt"\necho "Secret: REDACTED"\nexit 1\n' "$TMP" > "$TMP/bin-hit/gitleaks"
printf '#!/bin/sh\nexit 0\n' > "$TMP/bin-clean/gitleaks"
chmod +x "$TMP/bin-hit/gitleaks" "$TMP/bin-clean/gitleaks"
SYS="/usr/bin:/bin"

out=$(PATH="$TMP/bin-none:$SYS" "$TOOL" scan "$TMP/plain"); rc=$?
[ $rc -eq 3 ] && echo "$out" | grep -q 'brew install gitleaks' && echo "$out" | grep -q 'does not download'; check SCAN-1 'no gitleaks: exit 3 and install steps, nothing downloaded' $?
out=$(PATH="$TMP/bin-clean:$SYS" "$TOOL" scan "$TMP/plain"); rc=$?
[ $rc -eq 0 ] && echo "$out" | grep -q 'No leaks found'; check SCAN-2 'clean result: exit 0' $?
out=$(PATH="$TMP/bin-hit:$SYS" "$TOOL" scan "$TMP/repo"); rc=$?
[ $rc -eq 1 ] && echo "$out" | grep -q '1. Rotate first'; check SCAN-3 'a hit: exit 1 and the rotate-first steps' $?
grep -q '^git .* --redact' "$TMP/args.txt" && grep -q '^dir .* --redact' "$TMP/args.txt"; check SCAN-4 'a repo gets a history pass and a files pass, both with --redact' $?

# ---- real gitleaks, if present: a planted fake token is found and never printed ----
if command -v gitleaks >/dev/null 2>&1; then
  fake="ghp_$(LC_ALL=C tr -dc 'A-Za-z0-9' < /dev/urandom | head -c 36)"
  mkdir -p "$TMP/real"; printf 'token = "%s"\n' "$fake" > "$TMP/real/cfg.txt"
  out=$("$TOOL" scan "$TMP/real" 2>&1); rc=$?
  [ $rc -eq 1 ] && echo "$out" | grep -q 'github-pat' && ! echo "$out" | grep -qF "$fake"; check SCAN-5 'real gitleaks: fake token found (exit 1) and redacted in the output' $?
else
  echo "  [SKIP] SCAN-5  real gitleaks scan (gitleaks not installed)"
fi

echo
echo "  $((pass + fail)) checks, $pass passed, $fail failed"
echo
[ $fail -eq 0 ]
