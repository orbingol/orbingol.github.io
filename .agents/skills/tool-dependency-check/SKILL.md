---
name: tool-dependency-check
description: >-
  Checks that the host has git, the GitHub CLI, uv, and a container runtime (docker compose or opossum) for the skills in this repo.
  Use when checking host dependencies, before running skills, or when a skill fails because a command is missing.
  Does not install software. Suggests how to install what is missing.
---

# Check host dependencies

From the repository root. Do not install missing host tools. Report each tool as present or missing, and give an install suggestion only for what is missing.

Node and npm stay off the host. The site tasks run those inside containers. Do not suggest installing them.
pre-commit is a dev dependency. `uv sync` installs it into `.venv`.
uv is a host tool. If `.venv` is missing, create it with Python 3.14 (`uv python pin 3.14`, then `uv sync`).
`.python-version` is gitignored. Do not commit it. Do not suggest installing a system Python.

## Check

```bash
command -v git
command -v gh
gh auth status
command -v uv
command -v docker && docker compose version
command -v opossum
```

A missing `command -v` or a failing `docker compose version` means that tool is absent. `gh auth status` fails when the CLI is installed but not logged in.

`WEB_COMPOSE_RUNTIME`, when set, names the runtime the skills will use. When unset, `scripts/container.sh` uses `docker compose` if it runs, otherwise opossum.

## Required

- `git` — `tool-commit-changes`. Install from [git-scm.com/downloads](https://git-scm.com/downloads). On macOS, Xcode Command Line Tools (`xcode-select --install`).
- `gh` — `tool-bump-versions` and `tool-create-pull-request`. Install from [cli.github.com](https://cli.github.com/). On macOS, `brew install gh`, then `gh auth login`.
- `uv` — `uv run poe`. If `.venv` is missing, `uv python pin 3.14` and `uv sync`.
  Install uv from [docs.astral.sh/uv](https://docs.astral.sh/uv/getting-started/installation/). On macOS, `brew install uv`.
- `docker compose` or `opossum` — the `app-*` skills and `tool-bump-versions`. One of the two is enough.
  Docker: [docs.docker.com/get-docker](https://docs.docker.com/get-docker/). opossum: [suruseas.github.io/opossum](https://suruseas.github.io/opossum/).

`gh` without `gh auth status` succeeding cannot call `gh api`. Suggest `gh auth login`. Do not run it.

If `WEB_COMPOSE_RUNTIME` is set and that runtime is missing, say so even when the other runtime is present.

opossum alone is enough for the skills that call `scripts/container.sh`. `app-build-site` can export a scratch image with `docker build --output` only when `docker` is present.

## Report

List present tools, then missing tools with the suggestion above. Say which skills cannot run until the missing tool is installed.
