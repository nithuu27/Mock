# Project Template

Reusable Flutter project template with four top-level folders, a commit-progression skill,
a Windows keylogger, a changelog, and a ready-to-paste build prompt.

## Folder contract

| Folder | Purpose |
|---|---|
| `assets/` | Screenshots in `assets/screenshots/` for README, changelog, and store listings. |
| `.agents/` | The commit agent skill (`commit-progression-changelog-builder`). |
| `setup/` | Template scaffolding: keylogger, `AGENTS.md`, `COMMIT_COMMAND.md`, and this README. |
| `apk/` | Release APKs copied here after `flutter build apk --release`. Generated, never hand-edited. |
| `Source-Code/` | The Flutter application. Run all Flutter commands from this folder. |

## Quick start

1. Open the AI chat and select an agent or model.
2. Paste the app prompt, filling in the app name, statement, outcome, template, and working folder.
3. Scaffold or update the Flutter app in `Source-Code/`.
4. Verify analyze/test/build results.
5. Capture approved screenshots and copy release artifacts to `apk/`.
6. Use the commit workflow for checkpoints and push to `origin`.

## Commit workflow

The commit skill is
`.agents/skills/commit-progression-changelog-builder/SKILL.md`.

1. Stage only the files selected for the checkpoint.
2. Ask for the commit message.
3. Create the primary commit.
4. Prepend a progression entry to `CHANGELOG.md`.
5. Create a separate changelog commit.
6. Push both commits to `origin`.

The helper script is:

```powershell
python .agents/skills/commit-progression-changelog-builder/scripts/update_changelog.py `
  --changelog CHANGELOG.md --from-git `
  --keylog-dir setup/keylogger/Windows/logs `
  --summary "<3-4 line summary>" `
  --keylog-comparison "<3-4 line keylogger report>" `
  --auto-commit --auto-push
```

## Keylogger

The Windows keylogger is source and executable content under `setup/keylogger/Windows/`.
Logs are written to `setup/keylogger/Windows/logs/` and ignored by Git.
The setup scripts support build, run, and check operations:

```powershell
cd setup\keylogger\Windows
.\build.ps1
.\run.ps1
.\check.ps1
```
