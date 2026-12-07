# install.ps1 - install secrets-kit for the current Windows user.
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1
#
# Copies bin\ (launchers) and lib\ (scripts) to %LOCALAPPDATA%\secrets-kit,
# creates the KEYS.md registry there (never overwrites an existing one) and puts
# only bin\ on the user PATH.
# Re-run it to update: scripts are replaced, KEYS.md and stored keys are kept.
# Reads and writes no secret values.

[CmdletBinding()]
param(
    [string]$InstallDir = (Join-Path $env:LOCALAPPDATA 'secrets-kit'),
    # Skip the sandbox warning: you are sure this is your own terminal.
    [switch]$RealTerminal
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if ($env:OS -ne 'Windows_NT') {
    Write-Host 'secrets-kit is Windows-only: it stores keys in Windows Credential Manager.' -ForegroundColor Red
    exit 1
}

# Is this a Claude Code sandbox (or a packaged app) whose writes to %LOCALAPPDATA% never
# reach the real PC? Then every check below can pass and `secrets` is still missing in a
# real terminal. We cannot see out of a sandbox, so look for its signs.
$sandboxWhy = @()
if (-not $RealTerminal) {
    if ($env:CLAUDECODE) { $sandboxWhy += 'CLAUDECODE is set (this shell was started by Claude Code)' }
    if ($env:CLAUDE_CODE_ENTRYPOINT) { $sandboxWhy += 'CLAUDE_CODE_ENTRYPOINT is set' }
    if ($env:SANDBOX_RUNTIME) { $sandboxWhy += 'SANDBOX_RUNTIME is set' }
    if ($env:LOCALAPPDATA -like '*\Packages\*\LocalCache\*') { $sandboxWhy += "LOCALAPPDATA is a packaged-app copy ($env:LOCALAPPDATA)" }
}

$InstallDir = [IO.Path]::GetFullPath($InstallDir)
$bin = Join-Path $InstallDir 'bin'
foreach ($d in 'bin', 'lib') {
    $dst = Join-Path $InstallDir $d
    New-Item -ItemType Directory -Force -Path $dst | Out-Null
    Copy-Item -Path (Join-Path $PSScriptRoot "$d\*") -Destination $dst -Force
    # A zip downloaded from GitHub marks every file as from the internet.
    Get-ChildItem -Path $dst -File | Unblock-File
}
# bin\ is on PATH, so it holds launchers only. A .ps1 there (left by an older
# install) would win over the .cmd in PowerShell and run in the user's own shell.
Get-ChildItem -Path $bin -Filter *.ps1 | Remove-Item -Force

$keys = Join-Path $InstallDir 'KEYS.md'
if (-not (Test-Path $keys)) { Copy-Item -Path (Join-Path $PSScriptRoot 'KEYS.md') -Destination $keys }
# Optional config (prefix, guarded keys). Copied once, never overwritten; the
# example file documents the keys. Most installs run on the defaults.
$cfgSrc = Join-Path $PSScriptRoot 'secrets-kit.config.psd1'
$cfgDst = Join-Path $InstallDir 'secrets-kit.config.psd1'
if ((Test-Path $cfgSrc) -and -not (Test-Path $cfgDst)) { Copy-Item -Path $cfgSrc -Destination $cfgDst }

# User PATH. Read the raw registry value so %VAR% entries stay unexpanded, and
# write it back as the same value kind. [Environment]::SetEnvironmentVariable
# would expand every entry and silently downgrade the value to REG_SZ.
$envKey = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey('Environment', $true)
try {
    $raw  = [string]$envKey.GetValue('Path', '', 'DoNotExpandEnvironmentNames')
    $kind = [Microsoft.Win32.RegistryValueKind]::ExpandString
    if ($envKey.GetValueNames() -contains 'Path') { $kind = $envKey.GetValueKind('Path') }

    $present = @($raw -split ';' | Where-Object {
        $_ -and [Environment]::ExpandEnvironmentVariables($_).TrimEnd('\') -eq $bin.TrimEnd('\')
    }).Count -gt 0

    if ($present) {
        $pathNote = 'already on your user PATH'
    } else {
        $new = if ($raw.Trim(';')) { $raw.TrimEnd(';') + ';' + $bin } else { $bin }
        $envKey.SetValue('Path', $new, $kind)
        # A bare registry write does not tell Explorer, so new terminals would
        # not see the change until you sign out. Setting any variable through
        # .NET broadcasts WM_SETTINGCHANGE; this throwaway one does exactly that.
        [Environment]::SetEnvironmentVariable('SECRETS_KIT_PATH_REFRESH', '1', 'User')
        [Environment]::SetEnvironmentVariable('SECRETS_KIT_PATH_REFRESH', $null, 'User')
        $pathNote = 'added to your user PATH'
    }
} finally { $envKey.Close() }

# So the check below can find the commands without a new terminal.
if (-not (@($env:Path -split ';') -contains $bin)) { $env:Path = "$env:Path;$bin" }

Write-Host ''
Write-Host "  Installed to $InstallDir ($bin $pathNote)." -ForegroundColor Green
if ($sandboxWhy.Count -gt 0) {
    # Show the check's lines, but never its ALL CHECKS PASSED: it cannot be trusted here.
    & (Join-Path $bin 'secrets.cmd') check 2>&1 | ForEach-Object {
        $line = "$_"
        if ($line -match 'ALL CHECKS PASSED') { Write-Host '  (checks passed INSIDE this sandbox only)' -ForegroundColor Yellow } else { Write-Host $line }
    }
    Write-Host ''
    Write-Host '  ################################################################' -ForegroundColor Red
    Write-Host '  SANDBOX: NOT VERIFIED. This looks like Claude Code''s sandboxed shell.' -ForegroundColor Red
    foreach ($w in $sandboxWhy) { Write-Host "    - $w" -ForegroundColor Red }
    Write-Host '  Files and PATH changes written here can stay inside the sandbox, so' -ForegroundColor Red
    Write-Host '  `secrets` may be missing in your real terminal. Do this now:' -ForegroundColor Red
    Write-Host '    1. Open PowerShell from the Start menu (outside Claude Code).' -ForegroundColor Red
    Write-Host "    2. Run: powershell -NoProfile -ExecutionPolicy Bypass -File ""$PSCommandPath""" -ForegroundColor Red
    Write-Host '    3. In that terminal, run: secrets list   (an empty list is fine)' -ForegroundColor Red
    Write-Host '  Sure this is your own terminal? Re-run with -RealTerminal.' -ForegroundColor Red
    Write-Host '  ################################################################' -ForegroundColor Red
    Write-Host ''
    exit 2
}
& (Join-Path $bin 'secrets.cmd') check
$code = $LASTEXITCODE

Write-Host '  Next: open a NEW terminal (PATH changes only reach new ones; in VS Code/Cursor restart the editor), then' -ForegroundColor Cyan
Write-Host '    secrets add OPENAI_API_KEY        # hidden prompt - never paste keys into an AI chat' -ForegroundColor Cyan
Write-Host '    run-with-secrets <your command>   # runs it with your keys in its environment' -ForegroundColor Cyan
Write-Host ''
exit $code
