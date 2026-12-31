# AGENTS.md

## Commit workflow - required for every commit

Every commit in this repository must use the
`commit-progression-changelog-builder` skill:

- `.agents/skills/commit-progression-changelog-builder/SKILL.md`

For each commit:

1. Ask the user for the commit message before committing.
2. Commit only the files already staged.
3. Prepend a progression entry to `CHANGELOG.md`.
4. Commit `CHANGELOG.md` separately as `docs(changelog): record progression for <hash>`.
5. Push both commits to `origin`.

Never force-push. Never commit secrets or `android/local.properties`.
Never read or display keylogger log contents in commit output.
