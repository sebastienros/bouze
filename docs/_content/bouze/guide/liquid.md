---
title: Liquid templates
description: Pure-Blood Liquid engine with pre-parsed templates, context-aware encoding, and Douze's navigation and feed filters.
---

Bouze's core Liquid parser, AST, evaluator, and standard filters live in the standalone pure-Blood package [`pkg/liquid`](https://github.com/sebastienros/bouze/tree/main/pkg/liquid) (`caps: []`, zero dependencies), while Douze's host integration (`ScopeSet` resolver, pre-parsed `_includes/` loader, fence protection, and Douze-specific filters) lives in `liquid/eval.blood` and `liquid/filters.blood`. Templates run in two places:

- **`uses: liquid`** renders page files (`.md`, `.html`, `.xml`, `.json`, `.txt`, `.liquid`) before Markdown conversion.
- **`uses: layout`** wraps rendered HTML pages in one or more layouts from `_includes/`.

## Markdown fence protection

By default, `uses: liquid` skips Liquid delimiters inside Markdown fenced code blocks (` ``` ` and `~~~`) so documentation can show Liquid syntax verbatim without wrapping every block in `raw`. Set `with: { protect: none }` if you want Liquid evaluated inside fences, or set `liquid: false` in a page's front matter to disable template evaluation for that page entirely.

For inline Liquid mentions inside prose (outside code fences), wrap the snippet in `raw`/`endraw`.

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
| Loops | `for` (with `limit`, `offset`, `reversed`, `else`, `forloop`), `tablerow` / `tablerowloop`, `ifchanged`, `break`, `continue`, `cycle` |
| Templates | `include`, `render`, `liquid`, `raw` / `endraw`, `comment`, `doc`, `#` inline comments |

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

Bouze parses every file in `_includes/` once at build startup and pre-resolves each unique layout chain before parallel rendering begins, so worker threads borrow parsed ASTs without reparsing or cloning templates per page.

## Standard and Douze filters

### Strings, arrays, math, and dates

- **Strings:** `downcase`, `upcase`, `capitalize`, `strip`, `lstrip`, `rstrip`, `strip_newlines`, `newline_to_br`, `strip_html`, `append`, `prepend`, `replace`, `replace_first`, `replace_last`, `remove`, `remove_first`, `remove_last`, `split`, `slice`, `truncate`, `truncatewords`, `escape`, `xml_escape`, `escape_once`, `url_encode`, `cgi_escape`, `uri_escape`, `slug`, `json` / `jsonify`, `default`, `raw`.
- **Arrays:** `size`, `first`, `last`, `reverse`, `join`, `sort`, `sort_natural`, `map`, `where`, `reject`, `uniq`, `compact`, `concat`.
- **Math:** `plus`, `minus`, `times`, `divided_by`, `modulo`, `abs`, `at_least`, `at_most`, `floor`, `ceil`, `round`.
- **Dates & URLs:** `date`, `date_to_xmlschema`, `date_to_rfc822`, `relative_url`, `absolute_url`.

### Navigation, collections, and feeds

Douze's high-level site filters are built right into `liquid/filters.blood`:

| Filter | Purpose |
| --- | --- |
| `nav_active` | Marks the active page and open ancestor sections in `sidebar`. |
| `nav_prev_next` | Returns `{ prev, next }` neighbor links in sidebar order. |
| `nav_breadcrumbs` | Returns the breadcrumb trail to the current URL. |
| `nav_flatten`, `nav_section`, `nav_label`, `nav_link` | Query and traverse navigation trees. |
| `toc` | Renders the `toc` heading list produced by `uses: headings` as a nested `<ol>` / `<ul>`. |
| `group_by`, `term` | Group pages by taxonomy terms (tags, categories, authors, dates) with slugs and labels. |
| `excerpt`, `reading_time` | Extract Markdown excerpts and estimated reading times on demand from source files. |
| `previous_item`, `next_item` | $O(1)$ adjacent item lookup in collected lists via precomputed URL index maps. |
| `feed`, `rss`, `atom` | Generate RSS 2.0 and Atom feeds directly from a collection. |

```liquid
{% assign nav = sidebar | nav_active: url %}
{% assign pn = sidebar | nav_prev_next: url %}
{% if toc.size > 0 %}
  {{ toc | toc: class: "outline__list", max-depth: 3 | raw }}
{% endif %}
```
