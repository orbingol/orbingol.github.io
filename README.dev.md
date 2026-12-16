# Local development

Astro + Tailwind. Images use **Node.js 24 LTS**. Astro telemetry is off (`ASTRO_TELEMETRY_DISABLED=1`).

## Requirements

Leave Node off the host. It runs in the images. `uv sync` installs pre-commit into `.venv`.

Install [Docker](https://docs.docker.com/get-docker/). On a Mac, Apple `container` with [opossum](https://suruseas.github.io/opossum/) is an alternative.

Use [uv](https://docs.astral.sh/uv/) from the repo root. If `.venv` is missing, pin Python 3.14 and sync.
`.python-version` stays gitignored.

```bash
uv python pin 3.14
uv sync
```

## Run

[Poe the Poet](https://poethepoet.natn.io/) defines the tasks in [`.poe_tasks.toml`](.poe_tasks.toml). Run them with `uv run poe`.

```bash
uv run poe up
uv run poe logs --follow
uv run poe down
```

`uv run poe up` returns after the containers start. The proxy logs print `Dev server: http://localhost:8080`
(`WEB_PROXY_PORT` overrides the port). `--build` rebuilds images first. `--foreground` stays attached.
`--access` also publishes Astro on port 4321 (`WEB_ASTRO_PORT`). That flag is for Docker. opossum does not share `network_mode: service:web`.

`web` has no published ports. Caddy (`proxy`) is the only host ingress and reverse-proxies to `web:4321`, including Vite HMR.
See [`docker/Caddyfile`](docker/Caddyfile). The repo is bind-mounted, so edits hot-reload.

## Commands

| Command                   | What it does                                                              |
| ------------------------- | ------------------------------------------------------------------------- |
| `uv run poe up`           | Start the site (detached). Optional `--build`, `--foreground`, `--access` |
| `uv run poe logs`         | Service logs. Optional service name. `--follow` streams                   |
| `uv run poe down`         | Stop the site. `--volumes` drops named volumes                            |
| `uv run poe lint`         | Pre-commit on all files                                                   |
| `uv run poe format`       | Prettier write in the web container                                       |
| `uv run poe format-check` | Prettier check in the web container                                       |
| `uv run poe favicons`     | Regenerate favicons from the SVG sources                                  |
| `uv run poe site`         | Production static export into `./dist`                                    |

`./dist` is gitignored. CI builds with `docker build -f docker/Dockerfile --target export`.
Lint in CI is [`.github/workflows/pre-commit.yml`](.github/workflows/pre-commit.yml).

Pushes to `master` run [`.github/workflows/deploy.yml`](.github/workflows/deploy.yml).
See [README.md](README.md) for privacy policy and license notes.

## Container script

The tasks call [`scripts/container.sh`](scripts/container.sh).
`WEB_COMPOSE_RUNTIME=docker` or `WEB_COMPOSE_RUNTIME=opossum` selects the runtime.
When unset, the script uses `docker compose` if it runs, otherwise opossum.
