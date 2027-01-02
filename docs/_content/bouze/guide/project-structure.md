---
title: Project structure
description: How Bouze organizes content, data files, layouts, static assets, and output folders.
liquid: false
---

A Bouze site is a plain folder of Markdown, HTML, data files, and layouts. No configuration file is required when you follow the default directory conventions.

## Default layout

```text
my-site/
├── bouze.yml            # Optional workflow and Markdown configuration
├── _content/            # Pages, folder data, and static assets
│   ├── index.md         # -> _site/index.html
│   ├── about.md         # -> _site/about/index.html
│   ├── blog/
│   │   ├── blog.yml     # Folder data applied to every file in blog/
│   │   └── hello.md     # -> _site/blog/hello/index.html
│   └── assets/
│       └── site.css     # Copied as-is -> _site/assets/site.css
├── _data/               # Site-wide data files (YAML, JSON, TOML, CSV, TSV, XML)
│   ├── site.yml         # Exposed as `site.*`
│   ├── sidebar.yml      # Exposed as `sidebar`
│   └── taxonomies.yml   # Exposed as `taxonomies`
├── _includes/           # Layouts and Liquid partials (`{% include %}` / `{% render %}`)
│   ├── base.html
│   └── post.html
└── _site/               # Generated output directory (created on build)
```

## Directory roles

| Directory | Config key | Default | Purpose |
| --- | --- | --- | --- |
| `_content/` | `site.content` | `_content` | Source pages (`.md`, `.html`, `.liquid`), folder-scoped data files, and static assets (images, CSS, JS, fonts). |
| `_data/` | `site.data` | `_data` | Site-wide structured data files parsed by [`uses: data`](../reference/steps/data.md) with `scope: site`. |
| `_includes/` | `site.includes` | `_includes` | Layout templates referenced by `layout:` and partial templates loaded by `{% include %}` and `{% render %}`. Pre-parsed once at build startup. |
| `_site/` | `site.output` | `_site` | Build output folder written by [`uses: write`](../reference/steps/write.md). Automatically skipped during source scanning when inside the source directory. Overridden by `-o`. |

## Static assets

Files inside `_content/` that no transformation step matches — images (`.png`, `.jpg`, `.svg`, `.webp`), stylesheets (`.css`), scripts (`.js`), fonts (`.woff2`), PDFs — pass untouched through the workflow and are copied straight to `_site/` at the same relative path:

- `_content/assets/site.css` → `_site/assets/site.css`
- `_content/guide/diagram.svg` → `_site/guide/diagram.svg`

To use site data in a text file such as CSS or JavaScript, add `.liquid` to its name. Bouze renders `_content/assets/site.css.liquid` as a [Liquid template](liquid.md) and writes `_site/assets/site.css`.

## Customizing directory names

Override any default directory in `bouze.yml`:

```yaml title="bouze.yml"
site:
  content: pages
  data: data
  includes: templates
  output: dist
  url: https://example.com
```

When you omit `steps:`, the inferred default workflow automatically uses your configured `site.content` and `site.data` folders.

## Related

- [Getting started](getting-started.md)
- [Workflows](workflows.md)
- [Configuration (`bouze.yml`)](../reference/configuration.md)
