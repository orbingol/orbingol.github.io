---
name: app-build-site
description: >-
  Builds the production static site into ./dist with uv run poe site.
  Use when the user asks for a production build, a local dist directory, or a CI-equivalent export.
---

# Production build

From the repository root. If `.venv` is missing, run `uv python pin 3.14` and `uv sync` first.
Leave `.python-version` untracked.

```bash
uv run poe site
```

Output is `./dist`. It is gitignored. Leave it untracked.

`public/` is copied into `dist/` on build. `@astrojs/sitemap` writes the sitemap. `npm run build` copies repo-root `CNAME` into `dist/`.

With `WEB_COMPOSE_RUNTIME=docker`, the CI export (scratch image, `dist` only) is:

```bash
docker build -f docker/Dockerfile --target export --output type=local,dest=dist .
```

opossum has no matching `docker build --output` export. Use `uv run poe site` there.
