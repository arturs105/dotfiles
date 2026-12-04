---
name: sync-branch
description: Merge base branch (main, release/*, or feature branch) into current branch, resolve conflicts, verify build, push, watch PR CI until green.
argument-hint: "[base-branch] [--no-watch]"
disable-model-invocation: true
allowed-tools: Bash, Read, Edit, Grep, Glob, Monitor, AskUserQuestion, Skill
---

# Sync Branch

Bring current branch up to date with its base, resolve conflicts, push, watch CI. Be concise.

Args: `$ARGUMENTS`. First non-flag arg = base branch. `--no-watch` = skip CI phase.

## Phase 0: Preflight

1. `git rev-parse --abbrev-ref HEAD` → `<head>`. Detached HEAD → stop.
2. `git status --porcelain` non-empty → stop, report. Never stash (stash stack shared across worktrees).
3. Resolve `<base>`, first hit wins:
   - explicit arg
   - `gh pr view --json number,baseRefName,url` → `baseRefName` (also capture `<pr>`)
   - `main`
   If arg given AND PR exists with different base → warn in one line, use arg.
4. `git fetch origin --prune`. Missing `origin/<base>` → stop.
5. Own remote ahead? If `origin/<head>` exists and not ancestor of HEAD:
   - HEAD is ancestor of it → `git merge --ff-only origin/<head>`
   - diverged → stop, report (someone else pushed; don't guess).
6. `git merge-base --is-ancestor origin/<base> HEAD` → already up to date: skip to Phase 3 (still watch CI if PR).

## Phase 1: Merge

Merge, never rebase (keeps pushed history; no force-push).

```
git -c merge.conflictStyle=zdiff3 merge --no-ff --no-edit origin/<base>
```

Clean merge → Phase 2.

Conflicts → for each file in `git diff --name-only --diff-filter=U`:
1. Learn intent of both sides before editing:
   ```
   git log --oneline $(git merge-base HEAD origin/<base>)..origin/<base> -- <file>
   git log --oneline $(git merge-base HEAD origin/<base>)..HEAD -- <file>
   ```
   Read relevant commits (`git show <sha> -- <file>`) when hunk intent unclear.
2. Resolve semantically: keep both intents. Base renamed/moved symbol → apply branch's change to new shape. Never blanket `--ours`/`--theirs` on source files.
3. Special files:
   - `*.pbxproj`: union entries; check no duplicate IDs; keep both file refs/build phases.
   - `Package.resolved`, lockfiles: take base version, then re-resolve only if branch added deps.
   - Submodule gitlinks: pick newer commit containing both sides (`git merge-base --is-ancestor`); not linear → ask user. After merge run `git submodule update --init --recursive` (merge moves gitlink, not checkout).
   - DB migrations / ADR numbers / enum raw values: both sides may claim same number → renumber branch's one, report it.
   - Generated fixtures: regenerate via project tooling if it exists, else take base + note.
4. No conflict markers left: `git diff --check` and `grep -rn '^<<<<<<<\|^>>>>>>>' <files>`.
5. Genuinely ambiguous (both sides change same behavior differently, product decision) → AskUserQuestion with both options, before committing.

`git add` resolved files. Don't commit yet.

## Phase 2: Verify

Textually clean ≠ semantically clean. Always verify, conflicts or not.

1. Build. Use project build instructions from CLAUDE.md (e.g. wrapper script, simulator claim skill). Never bypass project-mandated wrappers.
2. Tests: run suites covering conflicted files + files base changed that branch also touches (`comm -12` of both sides' `--name-only` lists). Full suite only if cheap / project says so.
3. Failures caused by merge → fix, re-verify. Failures also on `origin/<base>` alone → pre-existing, note, don't fix.
4. Commit (if merge in progress): keep git default subject `Merge branch '<base>' into <head>` (or `remote-tracking branch 'origin/<base>'` as git writes it). Body: one line per non-trivial resolution / semantic fix. Add session attribution trailers. Extra semantic fixes after build → separate commit after merge commit, project commit style.

Merge broke beyond repair / user wants out → `git merge --abort` (only before commit), report.

## Phase 3: Push

`git push origin <head>` (set upstream if missing). Never force. Rejected → back to Phase 0 step 4 once; second rejection → stop.

## Phase 4: Watch CI

Skip if `--no-watch` or no `<pr>`.

Note: PR CI usually tests merge ref (PR merged into base). Base moved during watch → red may come from base, not branch.

1. Checks register late after push. Wait until `gh pr checks <pr>` lists checks for new head SHA (Monitor until-loop, ~10s interval, 3 min cap). None ever → report "no CI configured", done.
2. Watch in background, wait for exit notification (no polling):
   ```
   gh pr checks <pr> --watch --fail-fast --interval 30
   ```
   (Bash `run_in_background: true`.)
3. Green → Phase 5.
4. Red → for each failed run:
   ```
   gh run view <run-id> --log-failed | tail -200
   ```
   Classify:
   - **merge-caused** (code from either side interacting): fix, commit, push, re-watch.
   - **flaky** (timeout, infra, known-flaky test, passes locally): `gh run rerun <run-id> --failed` once, re-watch.
   - **pre-existing on base** (`gh run list --branch <base> --limit 3` also red, same failure): don't fix, report.
   - **branch's own bug unrelated to merge**: report, don't fix (out of scope) unless trivial and obvious.
   Cap: 2 fix/rerun cycles, then stop + report.

## Phase 5: Report

- branch ← base, merge commit SHA
- conflicts: files + one-line resolution each (or "none")
- extra semantic fixes, renumberings
- verify: build/tests result
- CI: green / red (job + cause class) / skipped; PR link

## Rules

- Never force-push, rebase pushed history, stash, or merge the PR.
- Never resolve by discarding a side's intent silently.
- Never skip verify because merge was clean.
- Stop rather than guess when remote branch diverged or intent ambiguous.
