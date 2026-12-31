Use the `commit-progression-changelog-builder` skill
(`.agents/skills/commit-progression-changelog-builder/SKILL.md`) for this commit.

Follow it exactly:

1. Ask me for the commit message and wait for my reply.
2. Commit the files that are already staged; do not stage files on your own.
3. Prepend the progression entry to `CHANGELOG.md`.
4. Commit `CHANGELOG.md` separately as `docs(changelog): record progression for <hash>`.
5. Push both commits to `origin`.
