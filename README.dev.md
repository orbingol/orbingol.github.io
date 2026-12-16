# Local development

Astro + Tailwind. **Use Docker Compose** for the site. Leave Node and pre-commit off the host. [uv](https://docs.astral.sh/uv/) is a host tool for Python project commands. Images use **Node.js 24 LTS**; Astro telemetry is off (`ASTRO_TELEMETRY_DISABLED=1`).

## Start the dev server

```bash
docker compose up proxy
```

`proxy` depends on `web`, so both start. After Astro is reachable, the logs print `Dev server: http://localhost:8080`
(`WEB_PROXY_PORT` overrides the port). Stop with `Ctrl+C`.

`web` has no published ports. Caddy (`proxy`) is the only host ingress and reverse-proxies to `web:4321`, including Vite HMR.
See [`docker/Caddyfile`](docker/Caddyfile). The repo is bind-mounted, so edits hot-reload.

Direct Astro access on port 4321 (`WEB_ASTRO_PORT` overrides it):

```bash
COMPOSE_PROFILES=access docker compose up proxy
```

After `package.json` or lockfile changes:

```bash
docker compose build web && docker compose up proxy
```

## Build, favicons, lint

```bash
docker compose run --rm build
docker compose run --rm favicons
docker compose run --rm lint
docker compose run --rm web npm run format
docker compose run --rm web npm run format:check
```

`./dist` is gitignored. CI builds with `docker build -f docker/Dockerfile --target export`.
Lint in CI is [`.github/workflows/pre-commit.yml`](.github/workflows/pre-commit.yml).

Pushes to `master` run [`.github/workflows/deploy.yml`](.github/workflows/deploy.yml).
See [README.md](README.md) for privacy policy and license notes.
