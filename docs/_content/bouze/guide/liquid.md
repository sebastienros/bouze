---
title: Liquid templates
description: Pure-Blood Liquid engine with pre-parsed templates, context-aware output encoding, and built-in navigation, taxonomy, and feed filters.
---

Bouze embeds its own pure-Blood Liquid parser and evaluator ([`pkg/liquid`](https://github.com/sebastienros/bouze/tree/main/pkg/liquid), `caps: []`, zero dependencies) wired to site metadata and filters (`liquid/eval.blood`, `liquid/filters.blood`). Templates run in two places:

- **[`uses: liquid`](../reference/steps/liquid.md)** renders page files (`.md`, `.html`, `.xml`, `.json`, `.txt`, `.liquid`) and templates for other files, such as `main.css.liquid`, before Markdown conversion.
- **[`uses: layout`](../reference/steps/layout.md)** wraps rendered HTML pages in one or more layouts from `_includes/`.

## Markdown fence protection

By default, `uses: liquid` skips Liquid delimiters inside Markdown fenced code blocks (` ``` ` and `~~~`) so documentation can show Liquid syntax verbatim without wrapping every block in `raw`. Set `with: { protect: none }` if you want Liquid evaluated inside fences, or set `liquid: false` in a page's front matter to disable template evaluation for that page entirely.

For inline Liquid mentions inside prose (outside code fences), wrap the snippet in `raw`/`endraw` or set `liquid: false` in the page's front matter.

## Auto-encoding and `raw`

Bouze chooses an output encoder automatically from the file's content type (or `with.encode: html | xml | json | none`):

- HTML templates HTML-escape interpolated strings by default.
- Pass trusted HTML (such as layout body content or rendered tables of contents) through `| raw`:

```liquid
<main class="prose">
  {{ content | raw }}
</main>
```

## Supported tags

| Category | Tags |
| --- | --- |
| Variables | `assign`, `capture`, `increment`, `decrement`, `echo` |
| Control flow | `if` / `elsif` / `else` / `endif`, `unless` / `endunless`, `case` / `when` / `else` / `endcase` |
| Loops | `for` (with `limit`, `offset`, `reversed`, `else`, `forloop`), `tablerow` (`tablerowloop`), `ifchanged`, `break`, `continue`, `cycle` |
| Templates & comments | `include`, `render`, `raw` / `endraw`, `comment` / `endcomment`, `doc` / `enddoc`, `liquid`, `#` inline comments |

Variables created with `capture` inside a page during `uses: liquid` are merged back into the page's metadata so outer layouts can read them.

## Layouts and includes

Layouts live in `_includes/` and can chain by setting `layout:` in their own front matter. For example, this documentation site chains `doc.html` → `base.html`:

```html
---
layout: base.html
---
<article>
  <h1>{{ title }}</h1>
  {{ content | raw }}
</article>
```

Bouze parses every file in `_includes/` once at build startup and pre-resolves each unique layout chain before parallel rendering begins, so worker threads borrow parsed ASTs without reparsing or cloning templates per page. See the [Layouts guide](layouts.md) for patterns and details.

## Built-in site filters

In addition to standard Liquid string, array, math, and date filters, Bouze provides high-level site filters (`liquid/filters.blood`):

| Filter | Purpose |
| --- | --- |
| `nav_active` | Marks the active page and open ancestor sections in `sidebar`. |
| `nav_prev_next` | Returns `{ prev, next }` neighbor links in sidebar order. |
| `nav_breadcrumbs` | Returns the breadcrumb trail to the current URL. |
| `nav_flatten`, `nav_section`, `nav_label`, `nav_link` | Query and traverse navigation trees. |
| `toc` | Renders the `toc` heading list produced by `uses: headings` as a nested `<ul>`. |
| `group_by`, `term` | Group pages by taxonomy terms (tags, categories, authors, dates) with slugs and labels. |
| `excerpt`, `reading_time` | Extract Markdown excerpts and estimated reading times on demand from source files. |
| `previous_item`, `next_item` | $O(1)$ adjacent item lookup in collected lists via precomputed URL index maps. |
| `feed` | Generate RSS 2.0, Atom 1.0, and JSON Feed 1.1 documents directly from a collection. |

```liquid
{% assign nav = sidebar | nav_active: url %}
{% assign pn = sidebar | nav_prev_next: url %}
{% if toc.size > 0 %}
  {{ toc | toc: class: "outline__list", max-depth: 3 | raw }}
{% endif %}
```

See the [Liquid filters and tags reference](../reference/liquid.md) for every filter signature, named argument, and output shape, and [Template data](../reference/template-data.md) for every available variable.
