---
name: web-build-site
description: >-
  Builds the production static site into ./dist with the container toolchain.
  Use when the user asks for a production build, a local dist directory, or a CI-equivalent export.
---

# Production build

From the repository root:

```bash
scripts/container.sh run --rm build
```

Output is `./dist`. It is gitignored. Leave it untracked.

`public/` is copied into `dist/` on build. `@astrojs/sitemap` writes the sitemap. `npm run build` copies repo-root `CNAME` into `dist/`.

With `WEB_COMPOSE_RUNTIME=docker`, the CI export (scratch image, `dist` only) is:

```bash
docker build -f docker/Dockerfile --target export --output type=local,dest=dist .
```

opossum has no matching `docker build --output` export. Use `scripts/container.sh run --rm build` there.
