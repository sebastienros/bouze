---
title: paginate
description: Expands pages with pagination front matter into numbered or taxonomy-grouped output pages.
liquid: false
---

`uses: paginate` expands any page whose `pagination` metadata specifies `data` and either `size` or `by` into one output page per slice (or per group slice), assigning each generated page its own `pagination` metadata, output path, and `url`.

Run `paginate` after [permalink](permalink.md) and [collect](collect.md) so pages can paginate collections. Files without `pagination` pass through unchanged.

| | |
| --- | --- |
| Shape | map |
| Default `match` | `**/*.html`, `**/*.md`, `**/*.json`, `**/*.liquid`, `**/*.xml`, `**/*.txt`, and [template files](liquid.md#template-files) such as `rows.csv.liquid` |
| Default workflow | yes, as `paginate` (needs `[permalink, collections]`) |

## Front matter configuration

```yaml
---
title: "Posts — Page {{ pagination.pageNumber | plus: 1 }}"
pagination:
  data: collections.post
  size: 10
  reverse: true
  alias: posts
---
```

| Key | Type | Meaning |
| --- | --- | --- |
| `data` | string | Dotted path resolving to a list or object (for example `collections.post`, `products`, `site.items`). An object paginates its keys by default, or its values with `resolve: values`. If the name does not resolve, the file passes through unchanged. |
| `size` | positive integer | Maximum items per page. Optional when `by` is set (defaults to all items of the group on one page). |
| `alias` | string | Binds the page's items to this top-level variable name (the single item itself when `size: 1`, or the list of items otherwise). |
| `resolve` | `values` | When `data` points to an object, paginates its values instead of its keys. |
| `reverse` | boolean | Reverses the item list before slicing or grouping (useful for newest-first blog indexes). |
| `by` | string | Groups items by a key (such as `tags` or `date`) and paginates each group independently. |
| `format` | string | With `by`, groups date values using this `strftime` format string (defaults to `"%Y"` when `by: date`). |

## Variables set on each page

| Variable | Value |
| --- | --- |
| `pagination.items` | Slice of items for this page. |
| `pagination.pageNumber` | Zero-based page index (`0`, `1`, `2`, ...). |
| `pagination.group` | Present when `by` is used: `{ name, slug, label, key, size, ... }` merged with any `taxonomies.<key>.<name>` entry. |
| `pagination.hrefs` | List of URLs for all pages in the pagination (or current group). |
| `pagination.pages` | List of `{ pageNumber, href }` objects for all pages. |
| `pagination.page.next` | `{ pageNumber, href }` of the next page, or `nil` on the last page. |
| `pagination.page.previous` | `{ pageNumber, href }` of the previous page, or `nil` on the first page. |
| `pagination.page.first` | `{ pageNumber, href }` of the first page. |
| `pagination.page.last` | `{ pageNumber, href }` of the last page. |

Front matter `title` and `description` strings containing `{{` are automatically rendered with Liquid for each generated page before permalink resolution.

## Output paths

- If `permalink` is omitted (or resolves to the exact same path for every page), multi-page output automatically receives numbered paths: `/blog/index.html`, `/blog/1/index.html`, `/blog/2/index.html` (preserving `.md` until `markdown` runs).
- With `by` and no explicit `permalink`, each group is placed under its slug: `tags.html` becomes `/tags/<slug>/index.html` (and `/tags/<slug>/1/index.html` when a group spans multiple pages).
- A custom `permalink` template is evaluated per page with `pagination` and any `alias` in scope (for example `permalink: "/tags/{{ pagination.group.slug }}/"`). If a page's `permalink` resolves to `false`, that page is dropped.
- An empty source list emits zero pages.

## Options

| Option | Type | Default | Meaning |
| --- | --- | --- | --- |
| `root` | folder | `site.content` (default `_content`) | Fallback root prefix stripped when no upstream `permalink` step recorded one. |

## Errors

```text
error: 'pagination.size' must be a positive integer
error: 'pagination.data' must name a list or an object, 'title' is neither
error: 'C#' and 'C++' of 'tags' would share the url of 'c'
```

## Example

Generate one archive page per tag with 10 posts per page:

```markdown
---
title: "Tagged: {{ pagination.group.label }}"
layout: base.html
pagination:
  data: collections.post
  by: tags
  size: 10
  reverse: true
permalink: "/tags/{{ pagination.group.slug }}/"
---

<h1>{{ title }}</h1>
<ul>
  {% for post in pagination.items %}
  <li><a href="{{ post.url | replace: 'index.html', '' }}">{{ post.data.title }}</a></li>
  {% endfor %}
</ul>
```

## Related

- [Pagination guide](../../guide/pagination.md)
- [Blog guide](../../guide/blog.md)
- [collect](collect.md)
- [permalink](permalink.md)
- [Template data: `pagination`](../template-data.md#pagination)
