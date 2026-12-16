---
name: app-run-linter
description: Runs pre-commit and Prettier with uv run poe. Use when linting, formatting, checking format, or preparing a commit.
---

# Lint and format

From the repository root. Run `uv run poe lint`, `uv run poe format`, and `uv run poe format-check`.
If `.venv` is missing, run `uv python pin 3.14` and `uv sync` first. Leave `.python-version` untracked.

## Pre-commit

Same hooks as [`.github/workflows/pre-commit.yml`](../../../.github/workflows/pre-commit.yml):

```bash
uv run poe lint
```

The `lint` image has Node.js 24, git, and uv. Hooks may modify files in the working tree (whitespace, Prettier).

## Prettier

```bash
uv run poe format
uv run poe format-check
```

`format` writes. `format:check` reports only. The `web` service's `node_modules` volume must already contain
dependencies (a prior `up` or `npm ci` in that service). If `npm` reports a missing package, run:

```bash
scripts/container.sh run --rm web sh -c "npm ci && npm run format"
```

Use `format:check` in that command when a check was requested.
