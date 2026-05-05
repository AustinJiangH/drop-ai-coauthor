# drop-ai-coauthor — installs a global git prepare-commit-msg hook
# that strips Co-authored-by lines from commit messages.
#
# Safe by default: refuses to overwrite an existing hook or an existing
# core.hooksPath setting that isn't ours.
#
# Usage:
#   powershell -ExecutionPolicy Bypass -File .\install.ps1
#   irm <raw-url>/install.ps1 | iex

$ErrorActionPreference = 'Stop'

$Marker   = '# drop-ai-coauthor v1'
$HooksDir = Join-Path $HOME    '.git-templates\hooks'
$HookDest = Join-Path $HooksDir 'prepare-commit-msg'

# --- preconditions -----------------------------------------------------------

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Write-Error "git is not installed or not on PATH. Install Git for Windows from https://git-scm.com/downloads and try again."
    exit 1
}

# --- check existing core.hooksPath -------------------------------------------

$currentHooksPath = (git config --global --get core.hooksPath) 2>$null

if ($currentHooksPath -and ($currentHooksPath -ne $HooksDir)) {
    Write-Host "Error: you already have core.hooksPath set globally:" -ForegroundColor Red
    Write-Host "    $currentHooksPath" -ForegroundColor Red
    Write-Host ""
    Write-Host "Refusing to overwrite. To install drop-ai-coauthor manually,"
    Write-Host "place the hook from this installer into that directory as"
    Write-Host "'prepare-commit-msg' (merging with any existing hook you have)."
    exit 1
}

# --- check existing hook file ------------------------------------------------

if (Test-Path $HookDest) {
    $existing = Get-Content $HookDest -Raw -ErrorAction SilentlyContinue
    if ($existing -notmatch [regex]::Escape($Marker)) {
        Write-Host "Error: a prepare-commit-msg hook already exists at:" -ForegroundColor Red
        Write-Host "    $HookDest" -ForegroundColor Red
        Write-Host ""
        Write-Host "It was not installed by drop-ai-coauthor. Refusing to overwrite."
        Write-Host "Merge the drop-ai-coauthor logic into your existing hook by hand,"
        Write-Host "or move/remove your hook and re-run this installer."
        exit 1
    }
}

# --- write hook --------------------------------------------------------------

New-Item -ItemType Directory -Path $HooksDir -Force | Out-Null

$hookBody = @'
#!/bin/sh
# drop-ai-coauthor v1
# Removes any line starting with "Co-authored-by:" (case-insensitive)
# from the commit message before the commit is finalized.

COMMIT_MSG_FILE="$1"

[ -z "$COMMIT_MSG_FILE" ] && exit 0
[ ! -f "$COMMIT_MSG_FILE" ] && exit 0

TMP_FILE="${COMMIT_MSG_FILE}.dropai.tmp"
sed '/^[Cc]o-[Aa]uthored-[Bb]y:/d' "$COMMIT_MSG_FILE" > "$TMP_FILE" && mv "$TMP_FILE" "$COMMIT_MSG_FILE"
'@

# Write with LF line endings so Git Bash / msys runs it cleanly.
$lfBody = $hookBody -replace "`r`n", "`n"
[System.IO.File]::WriteAllText($HookDest, $lfBody)

# --- set hooksPath if unset --------------------------------------------------

if (-not $currentHooksPath) {
    git config --global core.hooksPath $HooksDir
    Write-Host "Set git config --global core.hooksPath = $HooksDir"
}

Write-Host "Installed prepare-commit-msg hook to: $HookDest"
Write-Host ""
Write-Host "Done. Co-authored-by lines will be stripped from future commit messages."
