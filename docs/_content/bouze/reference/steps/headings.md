---
title: headings
description: Assigns unique GitHub-style IDs to HTML headings, appends optional anchor links, and populates headings, toc, and page.heading.
liquid: false
---

`uses: headings` scans `<h1>` through `<h6>` elements in HTML pages, assigns deterministic unique `id` attributes, optionally appends anchor links, and publishes `headings`, `toc`, and `page.heading` for layouts.

Place `headings` after [markdown](markdown.md) and before [layout](layout.md).

| | |
| --- | --- |
| Shape | map (parallel) |
| Default `match` | `**/*.html` |
| Default workflow | no |

## What it does

- Scans `<h1>`–`<h6>` tags in a single forward pass, skipping HTML comments (`<!-- ... -->`) and `<pre>...</pre>` blocks.
- Preserves any existing `id="..."` attribute on a heading and reserves those IDs first so generated IDs never collide with them.
- Generates GitHub-style slugs for headings without an `id`: ASCII letters lowercased, spaces converted to `-`, non-alphanumeric punctuation stripped, non-ASCII UTF-8 characters preserved, and duplicates suffixed `-1`, `-2`, etc. (empty headings fall back to `heading`).
- When `anchors: true`, appends an anchor link inside each heading before its closing `</hN>` tag:

```html
<h2 id="setup">Setup<a class="heading-anchor" href="#setup"><span aria-hidden="true">#</span><span class="sr-only">Link to this heading</span></a></h2>
```

- Sets metadata on the file:

| Key | Value |
| --- | --- |
| `headings` | Flat list of every heading in order: `{ depth, text, id }`. |
| `toc` | Nested tree of headings matching `with.levels` (default `[2, 3]`): `{ depth, text, id, children }`. |
| `page.heading` | Plain text of the first `<h1>` element, when present. |

Pages with no headings pass through unchanged.

## Options

| Option | Type | Default | Meaning |
| --- | --- | --- | --- |
| `anchors` | boolean | `false` | Appends an anchor link (`<a ...>`) inside every heading. |
| `anchor-class` | string | `heading-anchor` | `class` attribute of the generated anchor link. |
| `anchor-label` | string | `Link to this heading` | Screen-reader text inside `<span class="sr-only">`. `{text}` is replaced with the heading's plain text. |
| `anchor-html` | string | `#` | Visible HTML placed inside `<span aria-hidden="true">` (for example an inline SVG icon). |
| `levels` | integer or list of integers | `[2, 3]` | Heading depths (`1`–`6`) included in the nested `toc` tree. |

## Example

```yaml title="bouze.yml"
steps:
  pages:
    inputs: "_content/**"
    uses: frontmatter
  markdown:
    needs: pages
    uses: markdown
  headings:
    needs: markdown
    uses: headings
    match: ["**/*.html", "!index.html"]
    with:
      anchors: true
      anchor-label: "Link to {text}"
      levels: [2, 3]
  layout:
    needs: headings
    uses: layout
  write:
    needs: layout
    uses: write
```

In a layout, render the table of contents with the [`toc` filter](../liquid.md#toc):

```liquid
{% if toc.size > 0 %}
  <nav aria-label="On this page">
    {{ toc | toc: class: "toc", max-depth: 3 | raw }}
  </nav>
{% endif %}
```

## Related

- [Navigation guide](../../guide/navigation.md)
- [Liquid filters: `toc`](../liquid.md#toc)
- [Template data: `headings` and `toc`](../template-data.md#headings-and-toc)
- [markdown](markdown.md), [layout](layout.md)
