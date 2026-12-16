---
name: app-start-dev-server
description: >-
  Starts, stops, and rebuilds the Astro dev server with uv run poe (Docker Compose or opossum).
  Use when starting the site, stopping it, reading dev-server logs, or rebuilding after package.json or lockfile changes.
---

# Dev server

Run from the repository root with `uv run poe`. Leave `npm` and `astro` off the host.
If `.venv` is missing, pin Python 3.14 and sync. Leave `.python-version` untracked.

```bash
uv python pin 3.14
uv sync
```

## Start

```bash
uv run poe up
```

`proxy` starts `web`. The server is detached. Read logs:

```bash
uv run poe logs proxy
```

When Astro is up, the proxy logs print `Dev server: http://localhost:8080` (`WEB_PROXY_PORT` overrides the host port).

## Rebuild

After `package.json` or `package-lock.json` changes:

```bash
uv run poe up --build
```

## Stop

```bash
uv run poe down
```

## Direct Astro port

Docker only. opossum does not share the `web-access` network namespace (`network_mode: service:web`).

```bash
uv run poe up --access
```

That also publishes `http://localhost:4321` (`WEB_ASTRO_PORT` overrides it). On opossum, use the proxy URL only.
