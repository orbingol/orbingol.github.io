---
name: app-bump-versions
description: >-
  Bumps npm dependencies in package.json and package-lock.json, including Astro, Tailwind, sitemap, marked, and Prettier.
  Use when updating Node packages, Astro, or other dependencies in package.json.
  GitHub Actions, pre-commit hook revisions, and Compose image tags belong to tool-bump-versions.
---

# Bump Node packages

From the repository root. Use the `web` container. Leave `npm` off the host. Do not commit unless asked.
Do not change `engines.node` or the `node:24` image unless the request names the Node runtime.

Packages are `dependencies` and `devDependencies` in [`package.json`](../../../package.json).

## Update

```bash
scripts/container.sh run --rm web sh -c 'npm ci && npm outdated || true'
```

`npm outdated` exits non-zero when something is behind. For each package whose registry `latest` is newer
than the version in `package.json`, install that latest and keep the existing range prefix (`^` stays `^`):

```bash
scripts/container.sh run --rm web sh -c 'npm install <pkg>@latest'
```

One `npm install` can list every package. That rewrites `package.json` and `package-lock.json`.

If a package's latest major changes a peer dependency (Astro and `@astrojs/sitemap` move together), install those together and read the install error before retrying.

## Prettier pins

When `prettier` or `prettier-plugin-astro` changes, set the same exact versions (no caret) on
`additional_dependencies` in [`.pre-commit-config.yaml`](../../../.pre-commit-config.yaml).

## After

Report each package as old version to new version. A lockfile change needs `uv run poe up --build` before the next dev session.
If `.venv` is missing, run `uv python pin 3.14` and `uv sync` first. Leave `.python-version` untracked.
Do not start the server unless asked.
