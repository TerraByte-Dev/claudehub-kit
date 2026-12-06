# run-hygiene-tests.ps1 - checks for secrets audit, the run-with-secrets audit log and
# secrets scan. Windows PowerShell 5.1.
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File .\tests\run-hygiene-tests.ps1
#
# How it stays safe (same rules as run-tests.ps1):
#   * Runs against a COPY of the kit in %TEMP% with its own KEYS.md and its own
#     throwaway credential prefix kit-test:<random>:. The real store and the real
#     KEYS.md are never read or touched.
#   * Every value is generated here. At the end, all captured output, the temp
#     KEYS.md and the audit log are scanned for every generated value; one hit
#     fails the run. Throwaway credentials are deleted in teardown, and teardown
#     refuses to delete anything outside a kit-test: prefix.
#   * No guarded key, so no dialog appears on the desktop.

param([string]$KitRoot = (Split-Path $PSScriptRoot -Parent))

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$KitRoot = [IO.Path]::GetFullPath($KitRoot)
$PS = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'

$script:Results = @()
$script:Captured = New-Object System.Text.StringBuilder
$script:Values = @()

function Check {
    param([string]$Id, [string]$Name, [bool]$Pass, [string]$Detail = '')
    $script:Results += [pscustomobject]@{ Id = $Id; Pass = $Pass }
    $tag = if ($Pass) { 'PASS' } else { 'FAIL' }
    Write-Host ("  [{0}] {1,-7} {2}" -f $tag, $Id, $Name) -ForegroundColor $(if ($Pass) { 'Green' } else { 'Red' })
    if ($Detail -and -not $Pass) { Write-Host "          $Detail" -ForegroundColor DarkGray }
}
function Skip { param([string]$Id, [string]$Name, [string]$Why) Write-Host ("  [SKIP] {0,-7} {1} ({2})" -f $Id, $Name, $Why) -ForegroundColor DarkGray }
function New-Value { $v = 'kittest-' + [guid]::NewGuid().ToString('N'); $script:Values += $v; return $v }
function Write-Utf8 { param([string]$Path, [string]$Text) [IO.File]::WriteAllText($Path, $Text, (New-Object Text.UTF8Encoding($false))) }

# Runs a launcher through cmd.exe, the way a person or an MCP entry does, from a
# one-off batch file so quoting is cmd's own. Captures stdout, stderr, exit code.
function Invoke-Kit {
    param([string]$Launcher, [string[]]$KitArgs = @(), [string]$StdinFile = $null, [hashtable]$Env = @{})
    $dir = Join-Path $env:TEMP ('kt-call-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
    New-Item -ItemType Directory -Path $dir | Out-Null
    $o = Join-Path $dir 'out.txt'; $e = Join-Path $dir 'err.txt'; $w = Join-Path $dir 'call.cmd'
    $quoted = @($KitArgs | ForEach-Object {
        $a = $_ -replace '%', '%%'
        if ($a -match '[\s"]' -or $a -eq '') { '"' + ($a -replace '"', '""') + '"' } else { $a }
    })
    $line = '"' + $Launcher + '"'
    if ($quoted.Count -gt 0) { $line += ' ' + ($quoted -join ' ') }
    if ($StdinFile) { $line += ' < "' + $StdinFile + '"' }
    $line += ' 1> "' + $o + '" 2> "' + $e + '"'
    $body = "@echo off`r`n"
    foreach ($k in $Env.Keys) { $body += 'set "' + $k + '=' + $Env[$k] + '"' + "`r`n" }
    $body += $line + "`r`nexit /b %ERRORLEVEL%`r`n"
    [IO.File]::WriteAllText($w, $body, [Text.Encoding]::ASCII)
    $p = Start-Process -FilePath (Join-Path $env:SystemRoot 'System32\cmd.exe') -ArgumentList @('/d', '/c', ('"' + $w + '"')) -NoNewWindow -Wait -PassThru
    $out = if (Test-Path $o) { [IO.File]::ReadAllText($o) } else { '' }
    $err = if (Test-Path $e) { [IO.File]::ReadAllText($e) } else { '' }
    Remove-Item $dir -Recurse -Force -ErrorAction SilentlyContinue
    [void]$script:Captured.AppendLine("--- $Launcher ($($KitArgs.Count) args) ---").AppendLine($out).AppendLine($err)
    return [pscustomobject]@{ Out = $out; Err = $err; All = ($out + "`n" + $err); Code = $p.ExitCode }
}

function Get-StoreValue {
    param([string]$Expr)
    $r = & $PS -NoProfile -ExecutionPolicy Bypass -Command ". '$(Join-Path $Tmp 'lib\CredentialStore.ps1')'; $Expr" 2>&1
    return [string]($r | Select-Object -Last 1)
}
function Remove-TestSecrets {
    $last = Get-StoreValue "if (`$script:SecretsPrefix -cnotlike 'kit-test:*') { throw ('refusing: prefix is ' + `$script:SecretsPrefix) }; `$n = 0; foreach (`$c in @(Get-SecretIndex)) { [void](Remove-Secret `$c.Name); `$n++ }; `$n"
    if ($last -notmatch '^\d+$') { throw "teardown did not run cleanly ($last). Remove credentials under $Prefix* in Credential Manager by hand." }
    return [int]$last
}

$rand = [guid]::NewGuid().ToString('N').Substring(0, 8)
$Tmp = Join-Path $env:TEMP "kit-test-$rand"
$Prefix = "kit-test:$rand" + ':'
New-Item -ItemType Directory -Path $Tmp | Out-Null
Copy-Item -Path (Join-Path $KitRoot 'bin') -Destination (Join-Path $Tmp 'bin') -Recurse
Copy-Item -Path (Join-Path $KitRoot 'lib') -Destination (Join-Path $Tmp 'lib') -Recurse
Write-Utf8 (Join-Path $Tmp 'secrets-kit.config.psd1') "@{ Prefix = '$Prefix' }`r`n"
Write-Utf8 (Join-Path $Tmp 'KEYS.md') @'
# Key registry (test copy)

<!-- keys:begin -->
| Key | Purpose | Issued by | Rotate at | Scope | Last rotated | Guarded |
|-----|---------|-----------|-----------|-------|--------------|---------|
| KIT_TEST_A | test | test | https://example.test/rotate-a | - | 2020-01-01 | - |
| KIT_TEST_REGONLY | test | test | https://example.test/rotate-regonly | - | 2020-01-01 | - |
<!-- keys:end -->
'@
$Secrets = Join-Path $Tmp 'bin\secrets.cmd'
$Rws = Join-Path $Tmp 'bin\run-with-secrets.cmd'
$Keys = Join-Path $Tmp 'KEYS.md'
$Log = Join-Path $Tmp 'audit.log'

Write-Host ''
Write-Host "secrets-kit hygiene tests  KitRoot=$KitRoot" -ForegroundColor White
$got = Get-StoreValue '$script:SecretsPrefix'
if ($got -cne $Prefix) { Remove-Item $Tmp -Recurse -Force; throw "the temp kit did not take the throwaway prefix (got '$got'); refusing to run." }
Write-Host "  temp kit: $Tmp   prefix: $Prefix" -ForegroundColor DarkGray
Write-Host ''

try {
    # ---- seed: A is registered and stored; VAULTONLY is stored, then dropped from KEYS.md ----
    foreach ($k in 'KIT_TEST_A', 'KIT_TEST_VAULTONLY') {
        $f = Join-Path $Tmp "$k.txt"; Write-Utf8 $f (New-Value)
        $r = Invoke-Kit $Secrets @('add', $k, '-Stdin') $f
        Remove-Item $f
        if ($r.Code -ne 0) { throw "seeding $k failed (exit $($r.Code))" }
    }
    # Drop VAULTONLY's row, and backdate A's "Last rotated" so AUD-1 proves the vault's date wins.
    $txt = [IO.File]::ReadAllText($Keys) -replace '(?m)^\| KIT_TEST_VAULTONLY \|.*\r?\n', ''
    Write-Utf8 $Keys ($txt -replace '(?m)^(\| KIT_TEST_A \|(?:[^|]*\|){4}) \d{4}-\d\d-\d\d \|', '$1 2020-01-01 |')

    # ---- secrets audit ----
    $r = Invoke-Kit $Secrets @('audit')
    $lineA = ($r.Out -split "`n" | Where-Object { $_ -match 'KIT_TEST_A\s' }) -join ''
    Check 'AUD-1' 'audit: a freshly stored key is ok at 0d and shows its rotation URL (vault date wins over KEYS.md)' (($lineA -match '\s0d\s+ok\s') -and ($lineA -match 'https://example\.test/rotate-a')) "line: $lineA"
    Check 'AUD-2' 'audit: a KEYS.md row with no stored value is NOT IN VAULT' ($r.Out -match 'KIT_TEST_REGONLY\s+-\s+NOT IN VAULT\s+https://example\.test/rotate-regonly') ''
    Check 'AUD-3' 'audit: a stored key with no KEYS.md row is NOT IN KEYS.md' ($r.Out -match 'KIT_TEST_VAULTONLY\s+\d+d\s+NOT IN KEYS\.md') ''
    Check 'AUD-4' 'audit: exit 1 when anything is flagged' ($r.Code -eq 1) "exit=$($r.Code)"
    $r = Invoke-Kit $Secrets @('audit', '--days', '0')
    Check 'AUD-5' 'audit --days 0: the same key is now due (ROTATE)' ($r.Out -match 'KIT_TEST_A\s+0d\s+ROTATE') ''
    $r = Invoke-Kit $Secrets @('audit', '--days', 'soon')
    Check 'AUD-6' 'audit with a bad --days is a usage error (exit 2)' ($r.Code -eq 2) "exit=$($r.Code)"
    $yes = Join-Path $Tmp 'yes.txt'; Write-Utf8 $yes "y`r`n"
    [void](Invoke-Kit $Secrets @('rm', 'KIT_TEST_VAULTONLY') $yes)
    Write-Utf8 $Keys (([IO.File]::ReadAllText($Keys)) -replace '(?m)^\| KIT_TEST_REGONLY \|.*\r?\n', '')
    $r = Invoke-Kit $Secrets @('audit')
    Check 'AUD-7' 'audit: exit 0 once vault and KEYS.md agree and nothing is old' (($r.Code -eq 0) -and ($r.Out -match '1 keys: 1 ok')) "exit=$($r.Code)"

    # ---- run-with-secrets audit log ----
    Check 'LOG-0' 'no audit log before the first run-with-secrets' (-not (Test-Path $Log)) ''
    $r = Invoke-Kit $Rws @('--only', 'KIT_TEST_A', 'powershell', '-NoProfile', '-Command', '[bool]$env:KIT_TEST_A')
    $lines = @(if (Test-Path $Log) { [IO.File]::ReadAllLines($Log) } else { @() })
    Check 'LOG-1' 'run-with-secrets still works: the child sees the key (True)' (($r.Out -match '^True') -and ($r.Code -eq 0)) "out=$($r.Out.Trim()) exit=$($r.Code)"
    $f = if ($lines.Count -gt 0) { $lines[-1] -split "`t" } else { @() }
    Check 'LOG-2' 'one line: time, released, keys=KIT_TEST_A, cmd=powershell, user, parents, cwd' (($lines.Count -eq 1) -and ($f.Count -eq 7) -and ($f[0] -match '^\d{4}-\d\d-\d\dT') -and ($f[1] -eq 'released') -and ($f[2] -eq 'keys=KIT_TEST_A') -and ($f[3] -eq 'cmd=powershell') -and ($f[4] -like 'user=*') -and ($f[5] -match '^parents=cmd\.exe') -and ($f[6] -like 'cwd=*')) "lines=$($lines.Count) line=$(if ($lines.Count) { $lines[-1] })"
    $r = Invoke-Kit $Rws @('--only', 'CHILD_NAME=KIT_TEST_A', 'powershell', '-NoProfile', '-Command', '[bool]$env:CHILD_NAME')
    $r2 = Invoke-Kit $Rws @('--only', 'KIT_TEST_NOPE', 'powershell', '-NoProfile', '-Command', '1')
    $lines2 = @([IO.File]::ReadAllLines($Log))
    Check 'LOG-3' 'a renamed key logs CHILD=VAULT' (($lines2.Count -ge 2) -and ($lines2[1] -match "`tkeys=CHILD_NAME=KIT_TEST_A`t")) "line=$(if ($lines2.Count -ge 2) { $lines2[1] })"
    Check 'LOG-4' 'a key not in KEYS.md is refused (exit 127) and logged as refused with the reason' (($r2.Code -eq 127) -and ($lines2.Count -eq 3) -and ($lines2[2] -match "`trefused`tkeys=KIT_TEST_NOPE`t") -and ($lines2[2] -match 'reason=not-in-KEYS\.md$')) "exit=$($r2.Code) line=$(if ($lines2.Count -ge 3) { $lines2[2] })"
    Check 'LOG-5' 'append-only: earlier lines are unchanged, one new line per use' (($lines.Count -eq 1) -and ($lines2[0] -ceq $lines[0])) ''

    # ---- secrets scan ----
    $r = Invoke-Kit $Secrets @('scan', $Tmp) $null @{ PATH = (Join-Path $env:SystemRoot 'System32') }
    Check 'SCAN-1' 'scan without gitleaks: exit 3, says how to install it, downloads nothing' (($r.Code -eq 3) -and ($r.Out -match 'winget install') -and ($r.Out -match 'does not download')) "exit=$($r.Code)"
    $gl = Get-Command gitleaks -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $gl) {
        Skip 'SCAN-2' 'scan finds a planted fake token' 'gitleaks not installed'
    } else {
        $chars = [char[]]'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789'
        $rng = New-Object Random
        $fake = 'ghp_' + (-join (1..36 | ForEach-Object { $chars[$rng.Next($chars.Length)] }))
        $script:Values += $fake
        $clean = Join-Path $Tmp 'scan-clean'; New-Item -ItemType Directory $clean | Out-Null
        Write-Utf8 (Join-Path $clean 'app.js') "const name = 'hello';`n"
        $r = Invoke-Kit $Secrets @('scan', $clean)
        Check 'SCAN-2' 'scan of a clean folder: exit 0, no leaks' (($r.Code -eq 0) -and ($r.Out -match 'No leaks found')) "exit=$($r.Code)"
        $repo = Join-Path $Tmp 'scan-repo'; New-Item -ItemType Directory $repo | Out-Null
        $hooks = Join-Path $Tmp 'no-hooks'; New-Item -ItemType Directory $hooks | Out-Null
        $g = @('-C', $repo, '-c', 'user.name=kit-test', '-c', 'user.email=kit-test@example.invalid', '-c', "core.hooksPath=$hooks", '-c', 'commit.gpgsign=false', '-c', 'core.autocrlf=false')
        # git writes progress and warnings to stderr; under Stop that would abort the run.
        $ErrorActionPreference = 'Continue'
        & git init -q $repo 2>&1 | Out-Null
        Write-Utf8 (Join-Path $repo 'config.js') "const token = '$fake';`n"
        & git @g add config.js 2>&1 | Out-Null
        & git @g commit -q -m 'add config' 2>&1 | Out-Null
        & git @g rm -q config.js 2>&1 | Out-Null
        & git @g commit -q -m 'remove config' 2>&1 | Out-Null
        $ErrorActionPreference = 'Stop'
        $r = Invoke-Kit $Secrets @('scan', $repo)
        Check 'SCAN-3' 'scan of a repo: a token deleted from the files is still found in history (exit 1)' (($r.Code -eq 1) -and ($r.Out -match 'History \(every commit\)') -and ($r.Out -match 'github-pat')) "exit=$($r.Code)"
        Check 'SCAN-4' 'scan prints the rotate-first steps on a hit' ($r.Out -match '1\. Rotate first') ''
        Check 'SCAN-5' 'scan output never contains the token (redacted)' (($r.All -notlike "*$fake*") -and ($r.Out -match 'REDACTED')) ''
    }

    # ---- no value anywhere ----
    $hay = $script:Captured.ToString() + [IO.File]::ReadAllText($Keys) + $(if (Test-Path $Log) { [IO.File]::ReadAllText($Log) } else { '' })
    $hits = @($script:Values | Where-Object { $hay.Contains($_) })
    Check 'LEAK' "no generated value ($($script:Values.Count)) appears in any output, KEYS.md or the audit log" ($hits.Count -eq 0) "$($hits.Count) hit(s)"
} finally {
    $n = Remove-TestSecrets
    Write-Host ''
    Write-Host "  teardown: removed $n throwaway credential(s) under $Prefix*; deleting $Tmp" -ForegroundColor DarkGray
    Remove-Item -Path $Tmp -Recurse -Force -ErrorAction SilentlyContinue
}

Write-Host ''
$failed = @($script:Results | Where-Object { -not $_.Pass })
Write-Host ("  {0} checks, {1} passed, {2} failed" -f $script:Results.Count, ($script:Results.Count - $failed.Count), $failed.Count) -ForegroundColor $(if ($failed.Count -eq 0) { 'Green' } else { 'Red' })
Write-Host ''
exit ([int]($failed.Count -gt 0))
