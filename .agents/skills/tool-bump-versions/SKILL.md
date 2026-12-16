---
name: tool-bump-versions
description: >-
  Bumps pinned versions in GitHub Actions workflows, .pre-commit-config.yaml, and docker-compose.yml.
  Use when updating action SHAs, pre-commit hook revisions, Compose image tags, or those dependency pins.
  npm package bumps belong to app-bump-versions.
---

# Bump tool versions

Update only the surfaces the user named. When they ask to bump versions and do not name one, update all three. Do not commit unless they ask.

Leave `runs-on` runner labels and `node:24` image tags unchanged unless the request names them. Do not add image digests.

## GitHub workflows

Files: [`.github/workflows/deploy.yml`](../../../.github/workflows/deploy.yml), [`.github/workflows/pre-commit.yml`](../../../.github/workflows/pre-commit.yml).

Each action is pinned as `uses: owner/repo@<40-hex-sha> # vX.Y.Z`. Update the SHA and the version comment together. Keep the SHA pin.

For each `uses` line:

1. Read the latest release tag: `gh api repos/<owner>/<repo>/releases/latest --jq .tag_name`
2. Resolve that tag to a commit: `gh api repos/<owner>/<repo>/git/ref/tags/<tag> --jq .object.sha`
3. If the object type is `tag` (annotated), follow it once: `gh api repos/<owner>/<repo>/git/tags/<sha> --jq .object.sha`
4. Replace the SHA and set the comment to that tag.

## Pre-commit

File: [`.pre-commit-config.yaml`](../../../.pre-commit-config.yaml).

Update hook `rev` values with the dev-group pre-commit. If `.venv` is missing, run `uv python pin 3.14` and `uv sync` first.

```bash
uv run pre-commit autoupdate
```

Leave `additional_dependencies` (`prettier`, `prettier-plugin-astro`) for `app-bump-versions`, which owns `package.json`.
If this run already changed those versions, copy the exact versions into `.pre-commit-config.yaml` with no caret.

## Compose images

File: [`docker-compose.yml`](../../../docker-compose.yml).

Bump only pulled `image:` tags (`busybox`, `caddy`). Leave `build:` services alone.

Keep the current tag shape: BusyBox minor (`1.38`), Caddy minor with Alpine (`2.11-alpine`). Confirm the tag exists on Docker Hub before writing it.

## Report

List each pin as old version to new version, grouped by file.
