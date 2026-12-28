---
title: Add a sitemap and robots.txt
description: Automatically generate sitemap.xml with lastmod timestamps and a matching robots.txt file.
liquid: false
---

The [`sitemap`](../reference/steps/sitemap.md) step writes `sitemap.xml` and `/robots.txt` automatically when `site.url` is configured.

## Default workflow (zero custom steps)

If your `bouze.yml` does not define `steps:`, setting `site.url` automatically enables the `sitemap` step:

```yaml title="bouze.yml"
site:
  url: https://example.com
```

Set `site.sitemap: false` if you want `site.url` without generating a sitemap.

## Custom workflow

Add a `sitemap` step after `layout` (or `links`) and add it to `write.needs`:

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

For a project site hosted under a subpath (such as `_content/my-docs/`), set `output: my-docs/sitemap.xml` and `robots: false`.

## Excluding pages

Exclude individual pages or folders via front matter or folder data:

```yaml
---
title: Internal preview
sitemap: false
---
```

Pages with `noindex: true`, `robots: noindex`, `redirect:`, or named `404.html` / `404/index.html` are excluded automatically.

## Accurate `<lastmod>` dates

`sitemap` picks the first available date from `lastmod`, `updated`, `page.updated` (from [`uses: git`](../reference/steps/git.md)), or `date`. Adding `uses: git` gives every page an accurate commit timestamp in `sitemap.xml` without touching front matter.

## Related

- [`sitemap` step reference](../reference/steps/sitemap.md)
- [`git` step reference](../reference/steps/git.md)
- [GitHub Pages guide](../guide/github-pages.md)
