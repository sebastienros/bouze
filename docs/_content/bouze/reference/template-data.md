---
title: Template data
description: Every variable available in Bouze Liquid templates, which step sets it, and how layered scopes resolve names.
liquid: false
---

Templates read metadata values such as `title`, `url`, `page.updated`, `collections.post`, and `site.url`. A page's data combines its front matter, step-generated metadata, folder data, site data, `bouze.yml` settings, and layout front matter.

## Scope resolution order

When a template (or a step option such as `layout` or `permalink`) resolves a variable name, Bouze checks layered scopes in order from highest to lowest precedence (`scope.blood`):

1. **Page's own metadata** — front matter keys, step-generated keys (`page`, `url`, `pagination`, `headings`, `toc`, `links`, `anchors`), and variables captured with `{% capture %}` during [liquid](steps/liquid.md).
2. **Folder data** — published by `uses: data` with `scope: folder`, walking from the page's own directory up through each parent directory to `/`.
3. **Site data** — published by `uses: data` with `scope: site`, plus site-level scopes from steps such as [collect](steps/collect.md) (`collections`). When a step lists multiple `needs: [a, b]`, earlier entries take precedence over later ones.
4. **Settings scope** — `site.url` from `bouze.yml`. When folder or site data defines a `site` mapping (for example `_data/site.yml`), Bouze overlays it onto the settings `site` object so `site.url` from `bouze.yml` remains available alongside `site.title` unless overridden.
5. **Layout fallback** — inside `uses: layout`, front matter from the layout chain, with inner layouts taking precedence over outer layouts.
6. **Default scope** — lowest-precedence fallback scope, if any step supplies one.

Undefined names resolve to `nil`. Front matter keys are open-ended: Bouze only interprets the keys listed in [Keys steps read](#keys-steps-read).

## `page`

| Variable | Set by | Value |
| --- | --- | --- |
| `page.date` | [frontmatter](steps/frontmatter.md) (or [git](steps/git.md) with `date:`) | Modification time of the source file (UTC), or the Git commit date when `git` sets `date: created` / `updated`. |
| `page.updated` | [git](steps/git.md) | Author date of the file's most recent commit (UTC), or the file's modification time if uncommitted. |
| `page.created` | [git](steps/git.md) | Author date of the file's earliest commit (UTC), or the file's modification time if uncommitted. |
| `page.commit` | [git](steps/git.md) | Full 40-character SHA of the file's most recent commit (absent if never committed). |
| `page.uncommitted` | [git](steps/git.md) | `true` if the file has uncommitted changes or is untracked; `false` otherwise. |
| `page.authors` | [git](steps/git.md) | List of `{ name, commits }` sorted by `commits` descending, then `name` ascending (excluding `ignore-authors`). |
| `page.heading` | [headings](steps/headings.md) | Plain text of the page's first `<h1>`, when present. |

```liquid
<time datetime="{{ page.updated | date_to_xmlschema }}">
  {{ page.updated | date: "%B %-d, %Y" }}
</time>
```

## `url`

Set by [permalink](steps/permalink.md) (and updated per expanded page by [paginate](steps/paginate.md)): the page's output path from the output root, such as `/guide/intro/index.html`. Markdown pages receive their `.html` URL during `permalink` even though their virtual file path stays `.md` until `markdown` runs.

Strip `index.html` to produce clean directory links:

```liquid
<a href="{{ url | replace: 'index.html', '' }}">{{ title }}</a>
```

## `content`

Available inside layouts rendered by [layout](steps/layout.md): holds the rendered HTML of the page (or of the inner layout in a layout chain). It is marked raw so `{{ content }}` or `{{ content | raw }}` outputs HTML without double-escaping.

When `collect` runs with `content: true`, each collection item also carries its own `item.content` string.

## `collections`

Published into site scope by [collect](steps/collect.md) (under `collections` by default, or `with.name`):

| Variable | Value |
| --- | --- |
| `collections.all` | Every matched page, sorted by date ascending, then virtual path, then input order. |
| `collections.<name>` | Pages whose `collection` or `tags` include `<name>`, in the same sorted order. |
| `collections.urls` | Map from normalized URL (trailing `index.html` stripped, for example `"/guide/intro/"`) to collection item. |

Each collection item is an object with:

| Field | Value |
| --- | --- |
| `data` | Merged own + folder metadata for the page at the point `collect` runs (`item.data.title`, `item.data.url`). |
| `date` | Sort date (`date` front matter, else `page.date`); omitted when neither is a date. |
| `url` | Page's `url` (including `index.html`), when set. |
| `inputPath` | Source path of the page (for example `/_content/posts/hello.md`). |
| `content` | Raw text content at the point `collect` runs, included only when `with.content: true`. |

```liquid
{% for post in collections.post reversed %}
  <a href="{{ post.url | replace: 'index.html', '' }}">{{ post.data.title }}</a>
{% endfor %}
```

## `pagination`

Set on each generated page by [paginate](steps/paginate.md):

| Variable | Value |
| --- | --- |
| `pagination.items` | Slice of items assigned to this page. |
| `pagination.pageNumber` | Zero-based index of this page (`0`, `1`, `2`, ...). |
| `pagination.group` | Present when `pagination.by` is set: `{ name, slug, label, key, size, ... }` for the current group (merged with any `taxonomies.<key>.<name>` fields). |
| `pagination.hrefs` | List of URLs for all pages in the pagination (or group). |
| `pagination.pages` | List of `{ pageNumber, href }` summary objects for all pages. |
| `pagination.page.next` | `{ pageNumber, href }` of the next page, or `nil` on the last page. |
| `pagination.page.previous` | `{ pageNumber, href }` of the previous page, or `nil` on the first page. |
| `pagination.page.first` | `{ pageNumber, href }` of the first page. |
| `pagination.page.last` | `{ pageNumber, href }` of the last page. |
| `<alias>` | When `pagination.alias` is set: the single item itself when `size: 1`, or the page's list of items otherwise. |

## `headings` and `toc`

Set on HTML pages by [headings](steps/headings.md):

| Variable | Value |
| --- | --- |
| `headings` | Flat list of every `<h1>`–`<h6>` heading in document order: `{ depth, text, id }`. |
| `toc` | Nested tree of headings matching `with.levels` (default `[2, 3]`): each node has `{ depth, text, id, children }`. |

Render `toc` as nested `<ul>` markup using the [`toc` filter](liquid.md#toc):

```liquid
{% if toc.size > 0 %}
  {{ toc | toc: class: "toc", max-depth: 3 | raw }}
{% endif %}
```

## `links` and `anchors`

Set on HTML pages by [links](steps/links.md):

| Variable | Value |
| --- | --- |
| `links` | List of `{ url }` objects extracted from `href` and `src` attributes (excluding `<link rel="canonical">`). |
| `anchors` | List of `id` attribute strings present in the page. |

## `site`, `sidebar`, and `taxonomies`

- **`site`** — `site.url` from `bouze.yml`, merged with any `_data/site.{yml,yaml,json,toml}` file (`site.title`, `site.description`, `site.language`, `site.author`, etc.).
- **`sidebar`** — navigation list loaded from `_data/sidebar.yml` (or folder data) and queried with the [`nav_*` filters](liquid.md#navigation-filters).
- **`taxonomies`** — optional `_data/taxonomies.yml` mapping `taxonomies.<key>.<name>` to display labels, custom slugs, and extra fields used by [`group_by`](liquid.md#group_by), [`term`](liquid.md#term), [`feed`](liquid.md#feed), and `pagination.by`.
- **Any other `_data/` file** — exposed at the top level by its path relative to `_data/` without extension (for example `_data/meta.yml` → `meta`, `_data/people.yml` → `people`).

## Keys steps read

| Key | Read by | Effect |
| --- | --- | --- |
| `draft` | [frontmatter](steps/frontmatter.md) | `true` drops the page unless `--drafts` is active (or during `bouze serve`). |
| `future` | [frontmatter](steps/frontmatter.md) | `true` publishes a page whose `date` is after the build clock. |
| `date` | [frontmatter](steps/frontmatter.md), [collect](steps/collect.md), [sitemap](steps/sitemap.md) | Publication date (future check, collection sort order, and sitemap `<lastmod>`). |
| `permalink` | [permalink](steps/permalink.md), [paginate](steps/paginate.md) | Output path template; `false` drops the file. |
| `collection`, `tags` | [collect](steps/collect.md), [minisearch](steps/minisearch.md) | Collection membership and search keywords. |
| `pagination` | [permalink](steps/permalink.md), [paginate](steps/paginate.md) | Configures pagination and defers permalink evaluation until `paginate`. |
| `liquid` | [liquid](steps/liquid.md) | `false` skips Liquid evaluation for the file. |
| `markdown` | [markdown](steps/markdown.md) | `false` skips Markdown conversion for the file. |
| `layout` | [layout](steps/layout.md) | Layout filename inside `_includes/`. |
| `search` | [minisearch](steps/minisearch.md) | `false` excludes the page from the search index. |
| `sitemap`, `noindex`, `robots`, `redirect` | [sitemap](steps/sitemap.md) | Excludes the page from `sitemap.xml` when `sitemap: false`, `noindex: true`, `robots` contains `noindex`/`none`, or `redirect` is non-empty. |
| `lastmod`, `updated` | [sitemap](steps/sitemap.md), [`feed`](liquid.md#feed) | Last modification timestamp. |
| `title`, `description`, `keywords`, `guid` | [minisearch](steps/minisearch.md), [`feed`](liquid.md#feed), [`excerpt`](liquid.md#excerpt) | Page title, summary/excerpt fallback, search keywords, and feed entry ID. |

Because these keys resolve through layered scopes, setting `layout: post.html` or `tags: [post]` in a folder data file applies to every page in that folder unless overridden in front matter.
