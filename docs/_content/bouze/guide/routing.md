---
title: Routing & permalinks
description: Clean directory URLs, README index pages, custom Liquid permalink templates, double-extension templates, base paths, and redirects.
liquid: false
---

The [`permalink`](../reference/steps/permalink.md) step maps source files in `_content/` to clean output paths and sets each page's `url` variable.

## Clean URLs by default

Every Markdown and HTML page automatically receives a folder URL so links need no `.html` suffix:

| Source file | Output file | Clean URL |
| --- | --- | --- |
| `_content/index.md` | `_site/index.html` | `/` |
| `_content/about.md` | `_site/about/index.html` | `/about/` |
| `_content/guide/README.md` | `_site/guide/index.html` | `/guide/` |
| `_content/blog/hello.html` | `_site/blog/hello/index.html` | `/blog/hello/` |
| `_content/feed.xml.liquid` | `_site/feed.xml` | `/feed.xml` |
| `_content/assets/logo.svg` | `_site/assets/logo.svg` | `/assets/logo.svg` |

Both `index.md` and `README.md` (in any letter case) map to `index.html` in their directory, making repository documentation work seamlessly both on GitHub and as a built site.

In templates, `url` contains the full output path (such as `/about/index.html`). Strip `index.html` for canonical directory URLs:

```liquid
<a href="{{ url | replace: 'index.html', '' }}">{{ title }}</a>
```

## Custom `permalink` templates

Override a page's output path in front matter (or across a whole directory via folder data) using a static path or a Liquid template:

```yaml
---
title: Hello World
date: 2026-05-01
permalink: "/blog/{{ date | date: '%Y/%m' }}/{{ title | slug }}/"
---
```

That writes `_site/blog/2026/05/hello-world/index.html`.

- Paths that end with `/` (like `/about/` or `/docs/v1.2/`) and paths without an extension (like `/about`) become `<path>/index.html`.
- Paths with an explicit file extension (like `/404.html` or `/feed.xml`) are written to that exact filename.
- Setting `permalink: false` drops the file from the build completely.

## Non-HTML template outputs

Give a template a double extension ending in `.liquid` — such as `feed.xml.liquid`, `atom.xml.liquid`, or `search.json.liquid` — and `permalink` strips `.liquid` automatically:

- `_content/feed.xml.liquid` → `_site/feed.xml` (evaluated with XML output encoding by [`uses: liquid`](../reference/steps/liquid.md), skipped by `markdown` and `layout`).
- `_content/feed.json.liquid` → `_site/feed.json` (evaluated with JSON string escaping).
- `_content/assets/main.css.liquid` → `_site/assets/main.css` (evaluated without encoding). This works for all text files.

## Serving under a subpath (`base-path`)

When hosting a site under a subpath such as `https://example.com/docs`, you have two options:

1. **Nested content folder** (used by this site): set `site.url: https://sebastienros.github.io`, place pages under `_content/bouze/`, and deploy `_site/bouze/`. Every URL and relative link naturally starts with `/bouze/`.
2. **Automatic `base-path` rewriting**: set `site.url: https://example.com/docs` and enable `base-path: true` on [`uses: links`](../reference/steps/links.md). Bouze prepends `/docs` to root-relative `href="/..."` and `src="/..."` attributes across all HTML pages.

## Keeping old URLs working

When you move or rename a page, add a rule in `_data/redirects.yml` and wire [`uses: redirects`](../reference/steps/redirects.md) into `bouze.yml`. Bouze emits HTML redirect stub pages (with query/fragment preservation) and an optional `redirects.json` manifest, and [`check-links`](../reference/steps/check-links.md) recognizes redirected routes automatically. See the [Redirects recipe](../recipes/redirects.md).

## Related

- [`permalink` step reference](../reference/steps/permalink.md)
- [`links` step reference](../reference/steps/links.md)
- [`redirects` step reference](../reference/steps/redirects.md)
- [Customize output paths recipe](../recipes/output-paths.md)
