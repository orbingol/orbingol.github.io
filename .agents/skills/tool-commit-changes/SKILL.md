---
name: tool-commit-changes
description: >-
  Creates git commits for the current work, split by intent and ordered so each commit stands alone.
  Use when the user asks to commit, to create commits, or to commit the latest changes.
  Do not commit unless the user asks. Pushing and pull requests are out of scope.
---

# Commit changes

From the repository root. Commit only when the user asks. Do not push. Do not open a pull request.

## Branch

Work on a branch. Do not commit on the default branch.

Compare `git rev-parse --abbrev-ref HEAD` with `git symbolic-ref --short refs/remotes/origin/HEAD` (the name after `origin/`).
If `origin/HEAD` is missing, ask which branch is the default.
If the checkout is the default branch, stop and ask whether the agent should create the branch or the user will.
After a branch is created, verify it with `git rev-parse --abbrev-ref HEAD` and `git status -sb`.

## Inspect

Run these in parallel:

```bash
git status
git diff
git diff --cached
git log -8 --format='%h %s'
```

If there is nothing to commit, stop. Do not create an empty commit.

## Split

One intent per commit. Do not put unrelated changes in one commit.
Order the commits so each one leaves a coherent tree.

When one file holds several intents, save the final file, write each intermediate version, and commit that version before writing the next.
The last commit must match the saved final file (`diff -q`).

Do not use `git add -i`, `git rebase -i`, or other interactive git commands.

Leave secrets out (`.env`, credentials, keys). Warn the user if they asked to commit those files.
Leave `dist/`, `.venv/`, and `.python-version` untracked.
A formatting-only pass from pre-commit (newlines, trailing whitespace, CRLF, tabs, markdownlint, Prettier) is its own commit.

## Message

Match recent subjects in `git log`. One sentence, imperative, ending with a period. Say why the change exists.

```text
Add guardrails for how agents change this repository.
```

```text
Refer to the default branch instead of master.
```

Pass the message with a heredoc:

```bash
git commit -m "$(cat <<'EOF'
Commit message here.

EOF
)"
```

## Commit

For each commit, in order:

1. `git add` only the paths that belong to that commit.
2. Commit with the heredoc above.
3. If a hook rejects the commit, fix the problem and make a new commit. Do not amend a rejected commit.
4. Run `git status` after the last commit.

## Safety

- Do not update git config.
- Do not skip hooks (`--no-verify`, `--no-gpg-sign`) unless the user explicitly asks.
- Do not run destructive git commands (`push --force`, `reset --hard`) unless the user explicitly asks.
- Do not force-push the default branch. If the user asks, warn them first.
- Amend only when every condition holds:
  - The user asked to amend, or a successful commit's hook modified files that must be included.
  - `git log -1 --format='%an %ae'` shows this conversation created `HEAD`.
  - `git status` shows the branch is ahead of the remote, so the commit is unpushed.
- If `HEAD` is already on the remote, do not amend unless the user explicitly asks. Amending then requires a force push.

## Report

List each commit as hash and subject. Say when the branch is ahead of its remote. Do not push.
