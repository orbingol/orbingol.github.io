# Agent instructions

## Context

This repository builds a static website. Edit the source here and preview through the container proxy. GitHub Actions publishes the site from the default branch.

## Guardrails

- Do not assume. Ask when a choice is open. If these instructions conflict with the user prompt, say so and offer options.
- Do not commit unless the user asks. Do not open a pull request on `origin` unless the user asks.
  When asked, open a draft and leave the merge to the user. Never merge a pull request.
- Always use a branch. Do not push to the default branch.
  If the checkout is the default branch, ask whether the agent should create the branch or the user will.
  Verify that the branch exists.
- Do not install software on the host. Use a sandbox or a container. Prefer a container.
  uv is a host tool. If it is missing, ask the user to install it. Do not install it.
- When something fails, report it and suggest how to fix it.
- Keep the final report brief, and include the important details.

## Stack

Astro + Tailwind. Images use Node.js 24 LTS. Astro telemetry is off (`ASTRO_TELEMETRY_DISABLED=1`).

## Execution

Agents run dev, build, lint, format, and favicon commands with [`scripts/container.sh`](scripts/container.sh).
People working from source use `uv run poe` after `uv sync`. Tasks are in [`.poe_tasks.toml`](.poe_tasks.toml).
Leave Node, npm, and pre-commit uninstalled on the host.
uv is a host tool for Python project commands. If `uv` is missing, ask the user to install it from [the uv docs](https://docs.astral.sh/uv/). Do not install it.
The other host tools are Docker Compose or Apple `container` with [opossum](https://suruseas.github.io/opossum/).

`uv run poe up` starts the proxy (`--build`, `--foreground`, `--access`).
`uv run poe logs` shows logs (`--follow`, optional service). `uv run poe down` stops the stack (`--volumes`).
`uv run poe lint`, `uv run poe format`, `uv run poe favicons`, and `uv run poe site` match the container one-offs.

`WEB_COMPOSE_RUNTIME=docker` or `WEB_COMPOSE_RUNTIME=opossum` selects the runtime. When unset, the script uses `docker compose` if it runs, otherwise opossum.

## Preview

Open the site at `http://localhost:${WEB_PROXY_PORT:-8080}` (Caddy `proxy`). `COMPOSE_PROFILES=access` (`uv run poe up --access`) publishes Astro on port 4321 under Docker only.
opossum does not share `network_mode: service:web`, so skip that profile there.

Docker Compose quick start: [README.dev.md](README.dev.md).

## Surfaces

- `src/pages/` — routes (`/`, `/cv`, `/contact`, `/projects`, …)
- `src/components/` — nav, footer, cards
- `src/layouts/Layout.astro` — shared shell, SEO head, GA, fonts
- `src/lib/site.ts` — site name, default OG, `sameAs`, title helpers
- `src/lib/project-categories.ts` — category id to label
- `src/content/projects/*.md` — project pages
- `src/styles/global.css` — design tokens / global CSS
- `public/` — static files, OG image, favicons
- `CNAME` — custom domain, copied into `dist/` on build

## Content

Copy an existing file under `src/content/projects/`. Schema: [`src/content.config.ts`](src/content.config.ts).

- `enabled: false` keeps a draft out of nav, listings, routes, and the sitemap.
- `category` is a numeric id from `src/lib/project-categories.ts`.
- Quote year-only video dates (`"2023"`).
- Leave the `miscellaneous` project at `order: 999`.

## Verification

- Code: `scripts/container.sh run --rm lint`
- Formatting: `scripts/container.sh run --rm web npm run format`
- UI: open the proxy URL above
- Leave `dist/` untracked
- Publishing is GitHub Actions on push to the default branch ([`.github/workflows/deploy.yml`](.github/workflows/deploy.yml))

## Skills

- `app-start-dev-server` — start, logs, stop, rebuild after lockfile changes
- `app-build-site` — production build into `./dist`
- `app-generate-favicons` — rasterize `public/favicon.svg` and `public/og-default.svg`
- `app-run-linter` — pre-commit and Prettier in containers
- `app-bump-versions` — npm packages in `package.json` and the lockfile
- `tool-bump-versions` — GitHub Actions SHAs, pre-commit revisions, Compose image tags
- `tool-commit-changes` — split work into ordered commits on a branch
- `tool-create-pull-request` — open a draft pull request after pre-commit passes, push follow-up commits when one exists, and leave the merge to the user
- `tool-dependency-check` — host git, GitHub CLI, uv, and a container runtime
