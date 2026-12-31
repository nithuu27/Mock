# Keylogger Logs Directory

Store session `.log` files inside `setup/keylogger/Windows/logs/` (for example,
`2026-12-10__14-05-33.log`).

The commit agent (`.agents/skills/commit-progression-changelog-builder/`) checks this folder
for session logs and adds a changelog report. Keylogger contents must not be read or displayed.

## Scripts (in `Windows/`)

| Script | What it does |
|---|---|
| `build.ps1` | Compiles the Windows keylogger source with MSVC when available. |
| `run.ps1` | Starts the Windows keylogger with the correct working directory. |
| `check.ps1` | Reports whether the executable and logging session are available. |

The keylogger is optional and must not be committed. Session `.log` files are ignored by Git.
