# drop-ai-coauthor

Strip `Co-authored-by:` lines (e.g. from AI assistants) out of every git commit message you write — installed globally with one command.

It installs a `prepare-commit-msg` hook into `~/.git-templates/hooks/` and points `git config --global core.hooksPath` at it.

## Install

### macOS / Linux / Git Bash / WSL

```sh
curl -fsSL https://raw.githubusercontent.com/AustinJiangH/drop-ai-coauthor/main/install.sh | sh
```

### Windows (PowerShell)

```powershell
irm https://raw.githubusercontent.com/AustinJiangH/drop-ai-coauthor/main/install.ps1 | iex
```

## Safety

The installer **refuses to overwrite** anything you've set up:

- If `core.hooksPath` is already pointing somewhere else, it bails and tells you.
- If a `prepare-commit-msg` hook already exists at the target and wasn't installed by this tool, it bails and tells you.

Re-running the installer after a previous drop-ai-coauthor install is safe (idempotent).

## What it does

1. Verifies `git` is on your PATH.
2. Creates `~/.git-templates/hooks/` if needed.
3. Writes `prepare-commit-msg` there.
4. Sets `git config --global core.hooksPath ~/.git-templates/hooks` *only if it wasn't already set*.

After install, any commit-message line beginning with `Co-authored-by:` (case-insensitive) is removed before the commit is finalized.

## Uninstall

Delete the hook and unset the config:

```sh
rm ~/.git-templates/hooks/prepare-commit-msg
git config --global --unset core.hooksPath   # only if you want to fully revert
```

## License

MIT — see [LICENSE](LICENSE).
