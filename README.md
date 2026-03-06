# best-platform-to-sell-bitcoin-in-nigeria.com

Independent editorial ranking of the 10 best platforms to sell Bitcoin in Nigeria and receive Naira (2026).

## Build

```bash
bash build.sh
```

Assembles all pages from `components/`, `content/`, `css/`, and `js/` into built HTML files.

## Deploy

Push to GitHub and enable GitHub Pages (Source: `main` branch, `/(root)`).

Requires `.nojekyll` at repo root (included) to disable Jekyll and enable direct file serving.

## Architecture

- `components/` — shared header and footer (no full HTML boilerplate)
- `content/` — page body content files
- `css/` — global.css (reset, layout, header, footer) + ranking.css (page-specific)
- `js/nav.js` — mobile nav toggle only
- `build.sh` — assembles all four pages with correct relative paths for GitHub Pages
