---
name: tool-create-pull-request
description: >-
  Creates a draft GitHub pull request for the current branch after pre-commit passes.
  Use when the user asks to create a pull request, open a PR, or open a draft PR.
  When one already exists, push every local commit and update the description only if the new work is more than minor.
  Do not open a pull request unless the user asks. Do not merge.
---

# Create a pull request

From the repository root. Open a pull request only when the user asks. Use `gh` for GitHub. Leave the merge to the user. Never merge a pull request.

## Branch

Work on a branch. Do not push to the default branch.

Compare `git rev-parse --abbrev-ref HEAD` with `git symbolic-ref --short refs/remotes/origin/HEAD` (the name after `origin/`).
If `origin/HEAD` is missing, ask which branch is the default.
If the checkout is the default branch, stop and ask whether the agent should create the branch or the user will.
After a branch is created, verify it with `git rev-parse --abbrev-ref HEAD` and `git status -sb`.

If `gh pr view` already shows a pull request for this branch, follow **Existing pull request** after the checks below. Do not open a second one.

## Inspect

Run these in parallel:

```bash
git status
git diff
git diff --cached
git log --format='%h %s' origin/HEAD..HEAD
git rev-parse --abbrev-ref --symbolic-full-name @{u}
```

Read every commit that will be in the pull request, not only the latest.
Do not open a pull request that includes uncommitted work the user did not ask to include.
Warn and stop if the branch has no commits ahead of the default branch.

## Pre-commit

Run pre-commit before opening a pull request, and before pushing commits onto one that already exists. It must pass. Do not open or push if it does not.

From the repository root. Leave Node, npm, and pre-commit off the host.
If `.venv` is missing, run `uv python pin 3.14` and `uv sync` first. Leave `.python-version` untracked.

```bash
uv run poe lint
```

Hooks may modify the working tree and then exit non-zero. When the tree changed:

1. Show the user the diff.
2. Ask whether to commit those changes. Wait for the answer.
3. If the user says yes, commit them with `tool-commit-changes`, then run pre-commit again.
4. If the user says no, stop. Do not open the pull request or push.

A later run must exit zero on a clean tree. If pre-commit fails and the tree did not change, tell the user the failure. Do not fix it. Do not open the pull request or push.

If a new commit was created, read `git log --format='%h %s' origin/HEAD..HEAD` again before writing the pull request body.

This repository has no automated test suite. Pre-commit is the check before opening or pushing.

## Body

Always create a draft PR.
Start with 1-2 short sentences describing the purpose of the PR.
Then add a summary section. In the summary section list the changes briefly.
If the reviewer needs to check something specific, optionally mention these in the Reviewer Notes section.
Reviewer Notes section is always optional.

```markdown
One or two short sentences on why this pull request exists.

## Summary

- Brief change.
- Brief change.

## Reviewer Notes

- Only when the reviewer needs to check something specific.
```

Omit `## Reviewer Notes` when there is nothing specific to check.

## Existing pull request

When `gh pr view` already shows a pull request for this branch, do not create another one.

Push every local commit so the remote matches this checkout:

```bash
git push -u origin HEAD
```

Do not push the default branch. Do not commit work the user did not ask to include. If the branch is already up to date, leave it.

Then decide whether the description should change. Read the current body and the commits on the pull request:

```bash
gh pr view --json url,body,commits
```

Compare those commits with the current Summary and Reviewer Notes.
Update the description when they change the purpose, add or remove a change a reviewer should see, or add something specific to check.
Leave the description when the commits are very minor: formatting, line wraps, whitespace, typos, or wording that does not change what the summary already says.
If a rewritten summary would tell the reviewer nothing new, do not update it.

When an update is warranted, keep the same shape as **Body** and edit the pull request:

```bash
gh pr edit --body "$(cat <<'EOF'
Purpose sentences here.

## Summary

- Change here.

EOF
)"
```

Describe the whole pull request, not only the newest commits. Leave the title unless it no longer matches the purpose. Do not mark the pull request ready. Return the URL.

## Create

When no pull request exists for this branch, open the draft only after pre-commit has passed.

Push the feature branch, then open the draft:

```bash
git push -u origin HEAD

gh pr create --draft --title "the pr title" --body "$(cat <<'EOF'
Purpose sentences here.

## Summary

- Change here.

EOF
)"
```

The title is one short imperative sentence.

## Report

Return the pull request URL. Do not merge.
