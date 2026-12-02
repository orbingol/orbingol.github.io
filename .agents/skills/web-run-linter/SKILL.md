---
name: web-run-linter
description: Runs pre-commit and Prettier inside containers. Use when linting, formatting, checking format, or preparing a commit.
---

# Lint and format

From the repository root. Leave `uv`, `uvx`, `pre-commit`, and `npm` off the host.

## Pre-commit

Same hooks as [`.github/workflows/pre-commit.yml`](../../../.github/workflows/pre-commit.yml):

```bash
scripts/container.sh run --rm lint
```

The `lint` image has Node.js 24, git, and uv. Hooks may modify files in the working tree (whitespace, Prettier).

## Prettier

```bash
scripts/container.sh run --rm web npm run format
scripts/container.sh run --rm web npm run format:check
```

`format` writes. `format:check` reports only. The `web` service's `node_modules` volume must already contain
dependencies (a prior `up` or `npm ci` in that service). If `npm` reports a missing package, run:

```bash
scripts/container.sh run --rm web sh -c "npm ci && npm run format"
```

Use `format:check` in that command when a check was requested.
