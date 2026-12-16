---
name: app-generate-favicons
description: >-
  Regenerates PNG and ICO favicons from the SVG sources inside the favicons container.
  Use after editing public/favicon.svg or public/og-default.svg, or when asked to regenerate favicons.
---

# Favicons

After editing `public/favicon.svg` or `public/og-default.svg`, from the repository root.
If `.venv` is missing, run `uv python pin 3.14` and `uv sync` first. Leave `.python-version` untracked.

```bash
uv run poe favicons
```

Writes `public/favicon-16.png`, `public/favicon-32.png`, `public/favicon.ico`, `public/apple-touch-icon.png`,
and `public/og-default.png` when the OG SVG is present. Those rasters are committed. `dist/` is not.

Browsers cache favicons. Hard-refresh after regenerating.
