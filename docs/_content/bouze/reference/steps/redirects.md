---
title: redirects
description: Generates HTML redirect stub pages (including prefix and fragment redirects) and an optional JSON manifest from a YAML redirects file.
liquid: false
---

`uses: redirects` reads redirect rules from a YAML file (`with.data`), generates lightweight HTML redirect stub pages at every old address (preserving query strings and `#fragment` hashes), registers those old routes with [check-links](check-links.md), and optionally emits a JSON manifest (`with.manifest`) for web servers or CDNs.

The step emits only its generated stub pages and manifest, so [write](write.md) must depend on both your main page branch and `redirects` (for example `needs: [links, redirects]`).

| | |
| --- | --- |
| Shape | reduce (read-only) |
| Default `match` | every file |
| Default workflow | no |

## Redirects data file

`with.data` points to a YAML list of redirect entries relative to the source directory:

```yaml title="_data/redirects.yml"
- from: /old-guide/
  to: /guide/
- from: /setup.html
  to: /guide/getting-started/
  status: 302
- from: /v1/*
  to: /v2/*
- from: /reference/steps.html
  to: /reference/steps/
  fragments:
    data: /reference/steps/data/
    markdown: /reference/steps/markdown/
```

| Field | Required | Default | Meaning |
| --- | --- | --- | --- |
| `from` | yes | — | Old path from the root of the site. A path that ends with `/` or has no extension is a folder, and the step writes `index.html` in it. Other paths write that exact file. |
| `to` | yes | — | Destination path (from site root) or external URL (`https://...`). |
| `status` | no | `301` | HTTP status code recorded in the JSON manifest. |
| `fragments` | no | none | Map of heading `id` (without `#`) → destination URL (optionally including `#hash`). Allows splitting a single page into multiple pages while preserving deep anchor links. |

### Prefix redirects (`/*`)

When both `from` and `to` end with `/*` (for example `/v1/*` → `/v2/*`), `redirects` scans incoming `.html` files under `to` and generates an HTML redirect stub at the matching path under `from` for every existing destination page. In the JSON manifest, the rule is emitted as a single entry with `"prefix": true` and the trailing `*` removed.

### Generated stub page

Each stub page:

- Uses a relative link (`../new/`) so redirects work whether hosted at `/` or under a sub-path.
- Marks `<meta name="robots" content="noindex">` and sets `<link rel="canonical">` using `site.url` when configured.
- Runs a tiny inline script that merges `location.search` and `location.hash` (applying `fragments` overrides when matched) and calls `location.replace(...)` so the browser Back button does not loop.
- Falls back to `<noscript><meta http-equiv="refresh" content="0; url=..."></noscript>` and an explicit `<a>` link when JavaScript is disabled.

### JSON manifest (`with.manifest`)

Entries are sorted ascending by `from`:

```json title="redirects.json"
[
{"from":"/old-guide/","to":"/guide/","status":301,"prefix":false},
{"from":"/v1/","to":"/v2/","status":301,"prefix":true}
]
```

## Options

| Option | Type | Default | Meaning |
| --- | --- | --- | --- |
| `data` | path | none | Path to the YAML redirects file, relative to the source directory (for example `_data/redirects.yml`). |
| `manifest` | path | none | Output path for the JSON manifest (for example `redirects.json` or `bouze/redirects.json`). |

## Example

```yaml title="bouze.yml"
steps:
  layout:
    needs: markdown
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

## Related

- [Redirects recipe](../../recipes/redirects.md)
- [check-links](check-links.md)
- [permalink](permalink.md)
- [write](write.md)
