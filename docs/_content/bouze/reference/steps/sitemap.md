---
title: sitemap
description: Generates sitemap.xml with absolute URLs and optional lastmod timestamps, plus an optional robots.txt file.
liquid: false
---

`uses: sitemap` writes a standards-compliant XML sitemap (`sitemap.xml` by default) listing every public HTML page of the site, and optionally writes `/robots.txt` pointing to it.

The step emits only its generated files, so [write](write.md) must depend on both your main page branch and `sitemap` (for example `needs: [layout, sitemap]`).

| | |
| --- | --- |
| Shape | reduce (read-only) |
| Default `match` | `**/*.html` (under the output sitemap's directory) |
| Default workflow | yes, when `site.url` is set in `bouze.yml` and `site.sitemap` is not `false` |

## What it does

- Requires `site.url` in `bouze.yml` (or `url` in `_data/site.yml`) so all `<loc>` entries are absolute URLs.
- Only lists `.html` files located under the directory of `with.output` (for example `output: docs/sitemap.xml` lists only pages under `/docs/`).
- Strips trailing `index.html` from page URLs and sorts `<url>` entries lexicographically by `<loc>`.
- Excludes:
  - 404 pages (`*/404.html` and `<output-dir>/404/index.html`)
  - Pages where `sitemap: false` resolves through metadata scopes
  - Pages where `noindex: true` resolves through metadata scopes
  - Pages whose `robots` metadata contains `noindex` or `none` (case-insensitive)
  - Pages with a non-empty `redirect` key in their own metadata
- Preserves any existing `sitemap.xml` (at `with.output`) or `/robots.txt` already present in the incoming files rather than overwriting them.
- When `with.robots` is not `false`, a sitemap exists, and no `/robots.txt` already exists, emits `/robots.txt`:

```text
User-agent: *
Allow: /

Sitemap: https://example.com/sitemap.xml
```

### `<lastmod>` resolution

For each page, `<lastmod>` is populated from the first valid date found in the page's own metadata:

1. `lastmod`
2. `updated`
3. `page.updated` (set by [git](git.md))
4. `date`

`page.date` (filesystem modification time) is intentionally ignored so CI checkouts do not mark every page as modified on every build. Pure UTC dates at `00:00:00` emit `YYYY-MM-DD`; full timestamps emit RFC 3339 UTC (`YYYY-MM-DDTHH:MM:SSZ`).

## Options

| Option | Type | Default | Meaning |
| --- | --- | --- | --- |
| `output` | path | `sitemap.xml` | Output path of the generated XML sitemap. |
| `robots` | boolean | `true` | Set to `false` to skip generating `/robots.txt`. |

## Errors

```text
error: step 'sitemap' needs 'site.url' to write absolute sitemap URLs
```

## Example

```yaml title="bouze.yml"
site:
  url: https://example.com

steps:
  pages:
    inputs: "_content/**"
    uses: frontmatter
  git:
    needs: pages
    uses: git
  permalink:
    needs: git
    uses: permalink
    with:
      root: _content
  markdown:
    needs: permalink
    uses: markdown
  layout:
    needs: markdown
    uses: layout
  sitemap:
    needs: layout
    uses: sitemap
    with:
      output: sitemap.xml
      robots: true
  write:
    needs: [layout, sitemap]
    uses: write
```

## Related

- [Add a sitemap recipe](../../recipes/sitemap.md)
- [git](git.md)
- [Configuration: `site.url` and `site.sitemap`](../configuration.md#site)
- [write](write.md)
