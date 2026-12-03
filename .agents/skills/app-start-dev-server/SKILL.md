---
name: app-start-dev-server
description: >-
  Starts, stops, and rebuilds the Astro dev server with scripts/container.sh (Docker Compose or opossum).
  Use when starting the site, stopping it, reading dev-server logs, or rebuilding after package.json or lockfile changes.
---

# Dev server

Run from the repository root. Use `scripts/container.sh` only. Leave `npm` and `astro` off the host.

## Start

```bash
scripts/container.sh up proxy
```

`proxy` starts `web`. The server is detached. Read logs:

```bash
scripts/container.sh logs proxy
```

When Astro is up, the proxy logs print `Dev server: http://localhost:8080` (`WEB_PROXY_PORT` overrides the host port).

## Rebuild

After `package.json` or `package-lock.json` changes:

```bash
scripts/container.sh up --build proxy
```

## Stop

```bash
scripts/container.sh down
```

## Direct Astro port

Docker only. opossum does not share the `web-access` network namespace (`network_mode: service:web`).

```bash
COMPOSE_PROFILES=access scripts/container.sh up proxy
```

That also publishes `http://localhost:4321` (`WEB_ASTRO_PORT` overrides it). On opossum, use the proxy URL only.
