---
title: Redirect old URLs
description: "Keep legacy links, renamed directories, and split-page heading anchors working with _data/redirects.yml and uses: redirects."
liquid: false
---

When pages move or split, use [`uses: redirects`](../reference/steps/redirects.md) to keep old links working on any static host (including GitHub Pages and `bouze serve`) and optionally export a `redirects.json` manifest for edge servers.

## 1. Define rules in `_data/redirects.yml`

```yaml title="_data/redirects.yml"
# Exact page redirect (301 by default)
- from: /install/
  to: /guide/getting-started/

# Temporary redirect
- from: /beta/
  to: /guide/
  status: 302

# Whole directory prefix redirect (generates a stub for every page under /v2/)
- from: /v1/*
  to: /v2/*

# Split page with per-heading fragment targets
- from: /reference/steps.html
  to: /reference/steps/
  fragments:
    data: /reference/steps/data/
    highlight: /reference/steps/highlight/
```

## 2. Wire `redirects` into `bouze.yml`

Connect `redirects` after `layout`, include it in `check-links.needs` (so links pointing to old paths validate cleanly), and include it in `write.needs`:

```yaml title="bouze.yml"
steps:
  layout:
    needs: highlight
    uses: layout
  links:
    needs: layout
    uses: links
  redirects:
    needs: layout
    uses: redirects
    with:
      data: _data/redirects.yml
      manifest: redirects.json
  check-links:
    needs: [links, redirects]
    uses: check-links
  write:
    needs: [links, redirects]
    uses: write
```

## 3. How fragments and queries work

Each generated stub page uses a small inline script with `location.replace(...)` so:

- Query strings (`?tab=npm`) are preserved on the target URL.
- `#fragment` hashes are preserved — or rerouted when matched in `fragments:`.
- Browsers without JavaScript still redirect via `<noscript><meta http-equiv="refresh" ...></noscript>` and a clickable fallback link.

## Related

- [`redirects` step reference](../reference/steps/redirects.md)
- [`check-links` step reference](../reference/steps/check-links.md)
- [Routing & permalinks guide](../guide/routing.md)
