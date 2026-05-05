#!/bin/sh
# drop-ai-coauthor — installs a global git prepare-commit-msg hook
# that strips Co-authored-by lines from commit messages.
#
# Safe by default: refuses to overwrite an existing hook or an existing
# core.hooksPath setting that isn't ours.
#
# Usage:
#   sh ./install.sh
#   curl -fsSL <raw-url>/install.sh | sh

set -e

MARKER="# drop-ai-coauthor v1"
HOOKS_DIR="${HOME}/.git-templates/hooks"
HOOK_DEST="${HOOKS_DIR}/prepare-commit-msg"

# --- preconditions -----------------------------------------------------------

if ! command -v git >/dev/null 2>&1; then
    echo "Error: git is not installed or not on PATH." >&2
    echo "Install git from https://git-scm.com/downloads and try again." >&2
    exit 1
fi

# --- check existing core.hooksPath -------------------------------------------

CURRENT_HOOKS_PATH="$(git config --global --get core.hooksPath 2>/dev/null || true)"

if [ -n "$CURRENT_HOOKS_PATH" ] && [ "$CURRENT_HOOKS_PATH" != "$HOOKS_DIR" ]; then
    echo "Error: you already have core.hooksPath set globally:" >&2
    echo "    $CURRENT_HOOKS_PATH" >&2
    echo "" >&2
    echo "Refusing to overwrite. To install drop-ai-coauthor manually," >&2
    echo "place the hook below into that directory as 'prepare-commit-msg'" >&2
    echo "(merging with any existing prepare-commit-msg hook you have):" >&2
    echo "" >&2
    echo "    https://github.com/  (see install.sh in this repo)" >&2
    exit 1
fi

# --- check existing hook file ------------------------------------------------

if [ -f "$HOOK_DEST" ]; then
    if ! grep -q "$MARKER" "$HOOK_DEST" 2>/dev/null; then
        echo "Error: a prepare-commit-msg hook already exists at:" >&2
        echo "    $HOOK_DEST" >&2
        echo "" >&2
        echo "It was not installed by drop-ai-coauthor. Refusing to overwrite." >&2
        echo "Merge the drop-ai-coauthor logic into your existing hook by hand," >&2
        echo "or move/remove your hook and re-run this installer." >&2
        exit 1
    fi
fi

# --- write hook --------------------------------------------------------------

mkdir -p "$HOOKS_DIR"

cat > "$HOOK_DEST" <<'HOOK_EOF'
#!/bin/sh
# drop-ai-coauthor v1
# Removes any line starting with "Co-authored-by:" (case-insensitive)
# from the commit message before the commit is finalized.

COMMIT_MSG_FILE="$1"

[ -z "$COMMIT_MSG_FILE" ] && exit 0
[ ! -f "$COMMIT_MSG_FILE" ] && exit 0

TMP_FILE="${COMMIT_MSG_FILE}.dropai.tmp"
sed '/^[Cc]o-[Aa]uthored-[Bb]y:/d' "$COMMIT_MSG_FILE" > "$TMP_FILE" && mv "$TMP_FILE" "$COMMIT_MSG_FILE"
HOOK_EOF

chmod +x "$HOOK_DEST"

# --- set hooksPath if unset --------------------------------------------------

if [ -z "$CURRENT_HOOKS_PATH" ]; then
    git config --global core.hooksPath "$HOOKS_DIR"
    echo "Set git config --global core.hooksPath = $HOOKS_DIR"
fi

echo "Installed prepare-commit-msg hook to: $HOOK_DEST"
echo ""
echo "Done. Co-authored-by lines will be stripped from future commit messages."
