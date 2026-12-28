---
title: layout
description: Wraps HTML pages in pre-parsed Liquid layout chains from _includes/.
liquid: false
---

`uses: layout` wraps HTML pages in the layout named by `layout`, following chained layouts from innermost to outermost (up to 32 levels deep).

| | |
| --- | --- |
| Shape | map (parallel) |
| Default `match` | `**/*.html` |
| Default workflow | yes, as `layout` (after `markdown`, before `write`) |

## What it does

1. **Resolves `layout`** — looks up `layout` through layered scopes (page front matter → folder data → site data). A page with no `layout` (or an empty string) passes through unchanged.
2. **Pre-resolves layout chains** — loads each unique layout chain once from `site.includes` (default `_includes/`) before parallel rendering starts. Each layout file can define its own YAML/TOML front matter with a parent `layout:` and default variables.
3. **Wraps inner to outer** — renders each layout layer in parallel with HTML output encoding and `content` bound as a raw string holding the page's HTML (or the inner layout's output).
4. **Fallback scope** — front matter defined in layouts acts as a fallback scope below page, folder, site, and settings scopes (with inner layout front matter overriding outer layout front matter).

Only HTML content is modified; paths and file metadata stay unchanged. Non-HTML files (feeds, JSON, CSS, images) are untouched by the default `**/*.html` match.

## Options

None. Layouts are loaded from `site.includes` (default `_includes/`) configured in `bouze.yml`.

## Errors

```text
error: layout 'post.html' not found in '/_includes/' (used by '/blog/hello/index.html')
error: layout chain exceeded max depth of 32 starting from 'doc.html' (used by '/guide/index.html')
error: layout 'base.html' for '/index.html': ...
```

## Example

`_includes/base.html`:

```html
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>{{ title }}</title>
</head>
<body>
  {{ content | raw }}
</body>
</html>
```

`_includes/doc.html`:

```html
---
layout: base.html
body_class: doc
---
<article>
  <h1>{{ title }}</h1>
  {{ content | raw }}
</article>
```

Set a site-wide default layout in `_data/layout.yml`:

```yaml title="_data/layout.yml"
doc.html
```

Or assign a section layout in a folder data file such as `_content/blog/blog.yml`:

```yaml title="_content/blog/blog.yml"
layout: post.html
```

## Related

- [Layouts guide](../../guide/layouts.md)
- [Liquid templates guide](../../guide/liquid.md)
- [Template data](../template-data.md)
- [markdown](markdown.md), [headings](headings.md), [highlight](highlight.md)
