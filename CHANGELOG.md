# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [8696166] - 2026-12-31 13:30:00 IST

- **Progression**: `a269e92` --> `8696166`
- **Old Commit Hash**: `a269e92`
- **New Commit Hash**: `8696166`
- **Timestamp (IST)**: `2026-12-31 13:30:00 IST`
- **Commit Message**: `feat: improve database management`

### Progression Summary
Added a versioned SQLite schema with account and session relationships, unique constraints, indexes, and foreign keys.
Integrated legacy secure-storage account migration and transactional database CRUD for authentication data.
Added CRUD, constraint, migration, persistence, duplicate-account, recovery, and session test coverage.

### Keylogger Report
No keylogger log contents were accessed or included in this checkpoint.
Session log files remain ignored by Git and were not committed.
The keylogger executable state was not modified.

---

## [dba26ae] - 2026-12-31 12:47:36 IST

- **Progression**: `8f2c9df` --> `dba26ae`
- **Old Commit Hash**: `8f2c9df`
- **New Commit Hash**: `dba26ae`
- **Timestamp (IST)**: `2026-12-31 12:47:36 IST`
- **Commit Message**: `feat: implement authentication`

### Progression Summary
Implemented secure local admin registration, verification, login, logout, and persistent 30-day sessions.
Added forgot-password and password-recovery flows with short-lived one-time demo codes and password confirmation.
Added duplicate-account, validation, session-persistence, recovery, and navigation widget tests.

### Keylogger Report
No keylogger log contents were accessed or included in this checkpoint.
Session log files remain ignored by Git and were not committed.
The keylogger executable state was not modified.

---

## [9b7a4fe] - 2026-12-31 12:28:37 IST

- **Progression**: `ee590ce` --> `9b7a4fe`
- **Old Commit Hash**: `ee590ce`
- **New Commit Hash**: `9b7a4fe`
- **Timestamp (IST)**: `2026-12-31 12:28:37 IST`
- **Commit Message**: `feat: improve splash and onboarding`

### Progression Summary
Added an animated MealMatrix splash screen using the official supplied logo and brand tagline.
Added a polished three-step onboarding flow with skip, continue, progress, and get-started controls.
Added widget coverage for splash navigation and onboarding layout interactions.

### Keylogger Report
No keylogger log contents were accessed or included in this checkpoint.
Session log files remain ignored by Git and were not committed.
The keylogger executable state was not modified.

---

## [ee590ce] - 2026-12-31 12:10:00 IST

- **Progression**: `36c7b67` --> `de5dda6` --> `ee590ce`
- **Old Commit Hash**: `36c7b67`
- **New Commit Hash**: `ee590ce`
- **Timestamp (IST)**: `2026-12-31 12:10:00 IST`
- **Commit Message**: `chore: merge GitHub initial history`

### Progression Summary
Merged the unrelated GitHub initial-history commit so the configured remote and local project share one branch.
Resolved the README add/add conflict by retaining the existing Flutter project template documentation.
Preserved the analyzed Flutter source, setup fixes, dependency lock, and changelog commits during integration.

### Keylogger Report
No keylogger log contents were accessed or included in this merge.
Session logs remain ignored by Git and were not committed.
The keylogger executable state was not modified.

---

## [36c7b67] - 2026-12-31 12:07:11 IST

- **Progression**: `a2b4a70` --> `36c7b67`
- **Old Commit Hash**: `a2b4a70`
- **New Commit Hash**: `36c7b67`
- **Timestamp (IST)**: `2026-12-31 12:07:11 IST`
- **Commit Message**: `chore: analyse and prepare project`

### Progression Summary
Audited the MealMatrix Flutter template and verified that dependency restore, static analysis, and widget tests pass.
Resolved merge-marker conflicts in setup documentation and restored consistent commit workflow instructions.
Updated dependency locking and ignored session log files while keeping a tracked Windows log placeholder.

### Keylogger Report
No keylogger log contents were accessed or included in this checkpoint.
Session log files remain local and are excluded from Git by the root ignore rule.
The Windows keylogger executable status was not changed.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
