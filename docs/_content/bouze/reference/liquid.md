---
title: Liquid filters and tags
description: Complete reference of Liquid tags, standard filters, built-in site filters, and output encoding in Bouze.
liquid: false
---

Bouze embeds its own pure-Blood Liquid engine ([`pkg/liquid`](https://github.com/sebastienros/bouze/tree/main/pkg/liquid)) together with site-specific filters for navigation, taxonomies, collections, tables of contents, excerpts, reading time, and feeds (`liquid/filters.blood`).

Templates are evaluated by [liquid](steps/liquid.md) (for pages and text outputs) and [layout](steps/layout.md) (for `_includes/` layout chains). All files in `_includes/` are pre-parsed once at build startup and shared across worker threads.

## Output encoding and `raw`

Output tags (`{{ ... }}`) are encoded according to the file's content type (or `with.encode` on the `liquid` step):

| Content type / extensions | Encoder | Behavior |
| --- | --- | --- |
| `.html`, `.md`, `.liquid` | `html` | HTML-escapes `&`, `<`, `>`, `"`, `'`. |
| `.xml`, `.svg`, `.rss`, `.atom` | `xml` | XML-escapes `&`, `<`, `>`, `"`, `'`. |
| `.json` | `json` | Escapes JSON string characters (`"`, `\`, control characters). |
| `.txt`, `.css`, `.js`, and others | `none` | No escaping. |

Use `| raw` to bypass output encoding for trusted markup (such as layout `content` or `toc`):

```liquid
<main>{{ content | raw }}</main>
```

Filters that already produce markup or encoded text (`newline_to_br`, `xml_escape`, `toc`, `excerpt`, `feed`) return raw strings automatically.

## Tags

| Category | Tags |
| --- | --- |
| Variables | `assign`, `capture` / `endcapture`, `increment`, `decrement`, `echo` |
| Control flow | `if` / `elsif` / `else` / `endif`, `unless` / `endunless`, `case` / `when` / `else` / `endcase` |
| Loops | `for` / `endfor` (supports `limit`, `offset`, `reversed`, `else`, and `forloop`), `tablerow` / `endtablerow` (`tablerowloop`), `break`, `continue`, `cycle` |
| Templates & comments | `include`, `render`, `raw` / `endraw`, `comment` / `endcomment`, `liquid`, `#` inline comments |

Whitespace trimming delimiters `{%-`, `-%}`, `{{-`, and `-}}` are supported on all tags and outputs. `include` and `render` resolve files relative to `site.includes` (default `_includes/`).

Variables created with `{% capture name %}...{% endcapture %}` inside a page during `uses: liquid` are stored back into the page's own metadata so layouts can read `{{ name }}`.

## Standard filters

Provided by `pkg/liquid`:

| Category | Filters |
| --- | --- |
| Strings | `append`, `prepend`, `capitalize`, `downcase`, `upcase`, `strip`, `lstrip`, `rstrip`, `strip_newlines`, `strip_html`, `squish`, `newline_to_br`, `replace`, `replace_first`, `replace_last`, `remove`, `remove_first`, `remove_last`, `split`, `slice`, `truncate`, `truncatewords`, `handleize`, `escape`, `escape_once`, `url_encode`, `url_decode`, `base64_encode`, `base64_decode`, `base64_url_safe_encode`, `base64_url_safe_decode` |
| Arrays | `size`, `first`, `last`, `join`, `reverse`, `sort`, `sort_natural`, `map`, `where`, `reject`, `find`, `find_index`, `has`, `uniq`, `compact`, `concat`, `sum` |
| Math | `abs`, `plus`, `minus`, `times`, `divided_by`, `modulo`, `ceil`, `floor`, `round`, `at_least`, `at_most` |
| Dates & utilities | `date`, `time_zone`, `default`, `json`, `raw` |

## Site filters

Added by Bouze on top of the standard library (`liquid/filters.blood`):

| Filter | Group | Result |
| --- | --- | --- |
| [`slug`](#slug) | Text | URL-safe lowercase slug. |
| [`json`, `jsonify`](#json-and-jsonify) | Data | Serializes any value as JSON. |
| [`xml_escape`](#xml_escape) | Output | Escapes `&`, `<`, `>`, `"`, `'` as XML entities. |
| [`cgi_escape`, `uri_escape`](#cgi_escape-and-uri_escape) | Output | Percent-encodes a string for URLs. |
| [`relative_url`](#relative_url) | URLs | Ensures a leading `/` on relative paths; preserves absolute URLs. |
| [`absolute_url`](#absolute_url) | URLs | Prepends `site.url` and normalizes trailing `index.html`. |
| [`date_to_xmlschema`](#date_to_xmlschema) | Dates | Formats a date as ISO 8601 (`2026-04-15T00:00:00+00:00`). |
| [`date_to_rfc822`](#date_to_rfc822) | Dates | Formats a date as RFC 822 (`Wed, 15 Apr 2026 00:00:00 +0000`). |
| [`toc`](#toc) | Headings | Renders `toc` heading tree as nested `<ul>` HTML. |
| [`excerpt`](#excerpt) | Content | Returns page description, text before `<!-- more -->`, or first paragraph as HTML. |
| [`reading_time`](#reading_time) | Content | Estimates reading time in minutes (200 words/min, minimum 1). |
| [`previous_item`, `next_item`](#previous_item-and-next_item) | Collections | Adjacent item in a collection (O(1) indexed lookup). |
| [`group_by`](#group_by) | Taxonomies | Groups collection items by key or date format. |
| [`term`](#term) | Taxonomies | Resolves a term object `{ name, slug, label, ... }` from `taxonomies`. |
| [`feed`](#feed) | Feeds | Generates an RSS 2.0, Atom 1.0, or JSON Feed 1.1 document. |
| [`nav_active`](#nav_active) | Navigation | Marks the active page and open ancestor sections in a sidebar. |
| [`nav_prev_next`](#nav_prev_next) | Navigation | Returns `{ prev, next }` neighbor links in sidebar order. |
| [`nav_breadcrumbs`](#nav_breadcrumbs) | Navigation | Returns the ancestor trail from the top of the sidebar to the current URL. |
| [`nav_flatten`](#nav_flatten) | Navigation | Flattens all leaf sidebar entries in order. |
| [`nav_section`](#nav_section) | Navigation | Returns the top-level sidebar section containing the current URL. |
| [`nav_label`](#nav_label) | Navigation | Extracts the label of a sidebar item. |
| [`nav_link`](#nav_link) | Navigation | Returns the normalized link of a sidebar item. |

### `slug`

```liquid
{{ "Hello, World! 2" | slug }}
```

Produces a lowercase URL-safe slug (`hello-world-2`), collapsing non-alphanumeric runs into hyphens and trimming leading/trailing separators.

### `json` and `jsonify`

```liquid
<script type="application/json">{{ sidebar | json | raw }}</script>
```

Serializes objects, arrays, strings, numbers, booleans, dates, and `nil` to JSON. `jsonify` is an alias for `json`.

### `xml_escape`

```liquid
{{ title | xml_escape }}
```

Escapes XML special characters (`&`, `<`, `>`, `"`, `'`) and returns a raw string so it is not double-encoded.

### `cgi_escape` and `uri_escape`

```liquid
{{ "hello world/a+b" | uri_escape }}
```

Percent-encodes all characters outside unreserved RFC 3986 characters (`A-Z`, `a-z`, `0-9`, `-`, `_`, `.`, `~`).

### `relative_url`

```liquid
{{ "guide/intro/" | relative_url }}
```

Leaves URLs containing `://` unchanged; otherwise guarantees a leading `/` (`/guide/intro/`).

### `absolute_url`

```liquid
{{ url | replace: 'index.html', '' | absolute_url }}
```

Joins `site.url` (from `bouze.yml` or `_data/site.yml`) with the normalized path (stripping trailing `index.html`). URLs already containing `://` are normalized and returned as-is.

### `date_to_xmlschema`

```liquid
{{ page.updated | date_to_xmlschema }}
```

Formats a date (or `"now"` / `"today"`, using the build clock) in ISO 8601 format (`2026-04-15T12:30:00+00:00`). Non-date values are returned unchanged.

### `date_to_rfc822`

```liquid
{{ page.date | date_to_rfc822 }}
```

Formats a date in RFC 822 format (`Wed, 15 Apr 2026 12:30:00 +0000`) for RSS feeds. Non-date values are returned unchanged.

### `toc`

```liquid
{{ toc | toc: class: "outline__list", max-depth: 3 | raw }}
```

Renders the heading tree produced by [headings](steps/headings.md) as nested `<ul><li><a href="#id">text</a>...</li></ul>` HTML.

| Named argument | Default | Meaning |
| --- | --- | --- |
| `class` | none | `class` attribute applied to the outer `<ul>`. |
| `max-depth` | `6` | Maximum heading depth (`1`–`6`) to include. |

Returns an empty string when `toc` is empty or not a list.

### `excerpt`

```liquid
{{ post | excerpt }}
```

For a collection item, returns HTML from the first available source:

1. `post.data.description`, wrapped in `<p>...</p>`.
2. The Markdown body before `<!-- more -->` (or `<!--more-->`), rendered to HTML.
3. The first `<p>...</p>` paragraph of the rendered Markdown body.

### `reading_time`

```liquid
{{ post | reading_time }} min read
{{ content | reading_time }} min read
```

Counts words in a string or in the source file of a collection item (stripping HTML tags) and returns the estimated reading time at 200 words per minute, rounded up, with a minimum of `1`.

### `previous_item` and `next_item`

```liquid
{% assign prev = collections.post | previous_item %}
{% assign next = collections.post | next_item %}
{% if prev %}<a href="{{ prev.url | replace: 'index.html', '' }}">{{ prev.data.title }}</a>{% endif %}
```

Returns the item immediately before or after the current page in a collection (matching normalized URLs). Pass an optional URL argument to look up a specific item instead of the current page's `url`.

Bouze pre-indexes every collection built by `uses: collect` once on `BuildContext`, making lookups O(1) even on sites with thousands of posts. Returns `nil` at collection boundaries or if the URL is not found.

### `group_by`

```liquid
{% assign tags = collections.post | group_by: "tags" %}
{% for tag in tags %}
  <a href="/tags/{{ tag.slug }}/">{{ tag.label }} ({{ tag.size }})</a>
{% endfor %}

{% assign years = collections.post | group_by: "date", format: "%Y" %}
```

Groups a list of collection items by the value of a key (read from `item.data.<key>`, folder data, or `item.<key>`). List values (such as `tags`) place an item in every matching group.

Each returned group object contains:

| Field | Value |
| --- | --- |
| `name` | Raw value as written in page data (or formatted date). |
| `slug` | URL-safe slug (or custom `slug` from `taxonomies.<key>.<name>`). |
| `label` | Display label (from `taxonomies.<key>.<name>`, else `name`). |
| `key` | The grouping key name. |
| `size` | Number of items in the group. |
| `items` | List of items in the group. |

- For non-date keys, groups are sorted case-insensitively by `label` (then `name`), and slug collisions fail the build with an error.
- When `key` is `"date"` (default `format: "%Y"`) or a named `format:` strftime string is passed, items are grouped by formatted date and preserve input order.

### `term`

```liquid
{% assign topic = "rust" | term: "tags" %}
<a href="/tags/{{ topic.slug }}/">{{ topic.label }}</a>
```

Looks up a single term in `taxonomies.<key>.<name>` (default key `"tags"`) from `_data/taxonomies.yml` and returns `{ name, slug, label, ... }`, merging any extra fields defined on the taxonomy entry.

### `feed`

```liquid
{{ collections.post | feed: "rss" }}
{{ collections.post | feed: "atom", title: "My Blog", limit: 25 }}
{{ collections.post | feed: "json", content: "none" }}
```

Generates a complete feed document from a collection, sorted newest-first by `date`. The first positional argument selects the format: `"rss"` (RSS 2.0), `"atom"` (Atom 1.0), or `"json"` (JSON Feed 1.1).

| Named argument | Default | Meaning |
| --- | --- | --- |
| `limit` | `20` | Maximum number of entries. |
| `content` | `"excerpt"` | `"excerpt"` includes item excerpts; `"none"` omits body/summary content. |
| `title` | `site.title` | Feed title. |
| `description` | `site.description` | Feed description / subtitle. |
| `language` | `site.language` | Feed language code (for example `en`). |
| `author` | `site.author` (else `title`) | Feed author name. |
| `url` | `"/"` | Home page path relative to `site.url`. |

Requires `site.url` in `bouze.yml` or `url` in `_data/site.yml`. Each entry reads `title`, `date`, `updated`, `guid`, `tags`, and `description` from the page's data.

## Navigation filters

All navigation filters operate on a sidebar list (typically loaded from `_data/sidebar.yml`), compare URLs with trailing `index.html` stripped, and resolve bare URL strings (such as `- /guide/intro/`) into `{ label, link }` using page titles from `collections.urls`.

### `nav_active`

```liquid
{% assign nav = sidebar | nav_active: url %}
```

Returns a copy of `sidebar` with `active: true` on the first item matching `url` and `open: true` on all ancestor groups containing it. Bare URL strings are expanded into `{ label, link }` objects.

### `nav_prev_next`

```liquid
{% assign pn = sidebar | nav_prev_next: url %}
{% if pn.prev %}<a href="{{ pn.prev.link }}">{{ pn.prev.label }}</a>{% endif %}
{% if pn.next %}<a href="{{ pn.next.link }}">{{ pn.next.label }}</a>{% endif %}
```

Returns `{ prev, next }` for the leaf items adjacent to `url` within the same group (`prev` or `next` is `nil` at group boundaries). Pass `across: true` (`sidebar | nav_prev_next: url, across: true`) to step across groups and include groups that have their own `link`. Returns `nil` if `url` is not in the sidebar.

### `nav_breadcrumbs`

```liquid
{% assign crumbs = sidebar | nav_breadcrumbs: url %}
```

Returns the list of sidebar items from the top-level section down to the item matching `url`, or an empty list if not found.

### `nav_flatten`

```liquid
{% assign all_links = sidebar | nav_flatten %}
```

Returns all leaf sidebar items in traversal order.

### `nav_section`

```liquid
{% assign section = sidebar | nav_section: url %}
```

Returns the top-level sidebar entry containing `url`, or `nil` if not found.

### `nav_label`

```liquid
{{ item | nav_label }}
```

Returns the string `label` of a sidebar item object (or the string itself if the input is a string).

### `nav_link`

```liquid
{{ item | nav_link }}
```

Returns the normalized `link` URL of a sidebar item object (or the normalized string itself).
