---
title: Liquid filters and tags
description: Complete reference of Liquid tags, standard filters, built-in site filters, and output encoding in Bouze.
liquid: false
---

Bouze embeds its own pure-Blood Liquid engine ([`pkg/liquid`](https://github.com/sebastienros/bouze/tree/main/pkg/liquid)) together with site-specific tags, shortcodes, and filters for navigation, taxonomies, collections, tables of contents, excerpts, reading time, and feeds (`liquid/tags.blood`, `liquid/filters.blood`).

Templates are evaluated by [liquid](steps/liquid.md) (for pages and text outputs) and [layout](steps/layout.md) (for `_includes/` layout chains). All files in `_includes/` and `_includes/shortcodes/` are pre-parsed once at build startup and shared across worker threads.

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
| Bouze site tags | [`error`](#error-and-warn), [`warn`](#error-and-warn), [`markdown` / `endmarkdown`](#markdown), [`slot` / `endslot`](#slot), [`include_markdown`](#include_markdown), and [shortcodes](#shortcodes) |

Whitespace trimming delimiters `{%-`, `-%}`, `{{-`, and `-}}` are supported on all tags and outputs. `include` and `render` resolve files relative to `site.includes` (default `_includes/`).

Variables created with `{% capture name %}...{% endcapture %}` inside a page during `uses: liquid` are stored back into the page's own metadata so layouts can read `{{ name }}`.

## Site tags

Added by Bouze on top of standard Liquid (`liquid/tags.blood`):

### `error` and `warn`

```liquid
{% unless title %}
  {% error "missing page title" %}
{% endunless %}

{% if draft %}
  {% warn "draft page: " | append: page.url %}
{% endif %}
```

Both take any Liquid expression (including filters):
- `error` fails the build with the template path, 1-based `(line,column)`, and evaluated message.
- `warn` logs a `warn:` message to `stderr` with the page/template path and `(line,column)` (suppressed by `--quiet`) and continues rendering.

### `markdown`

```liquid
{% markdown %}
Hello **{{ author }}**!
{% endmarkdown %}
```

Renders its block body through Bouze's Markdown pipeline into HTML. Inside a Markdown page, the resulting HTML is encoded as a raw region so the outer Markdown pass preserves it untouched (even with blank lines or inside list items and block quotes).

### `slot`

```liquid
{% slot "header" %}
**Heads up** — read this first.
{% endslot %}
```

Takes a single positional slot name and wraps its body in `<div data-slot="...">...</div>` (HTML-encoding the name). Inside a Markdown page, the body is rendered as Markdown and emitted as a raw region; in HTML pages, the rendered Liquid body is wrapped directly.

### `include_markdown`

```liquid
{% include_markdown "snippets/note.md", version: "2.0" %}
{% include_markdown "./shared.md" %}
```

Includes a Markdown file and renders it as a Liquid template with the calling page's context:
- Paths starting with `./` or `../` resolve relative to the including file; all other paths resolve relative to `site.content` (default `_content/`). Paths escaping the source root are rejected.
- Front matter keys from the included file act as defaults beneath the caller's scope; named arguments override both.
- In a Markdown page, the rendered Markdown is indented to match the tag's container prefix (list item or block quote). In an HTML page or layout, it is rendered directly to HTML.
- Nested includes are bounded to a maximum depth of 16.

### Shortcodes

Every `.liquid` or `.html` file placed directly inside `site.shortcodes` (default `<includes>/shortcodes/`, e.g. `_includes/shortcodes/`) becomes a custom Liquid tag named after its file stem (`callout.liquid` → `{% callout %}`).

Optional YAML front matter configures how the shortcode behaves:

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `block` | boolean | `false` | When `true`, registers a paired block tag (`{% name ... %}...{% endname %}`). |
| `display` | `"block"` or `"inline"` | `"block"` if `block: true`, else `"inline"` | In Markdown pages, `"block"` output is emitted as a raw region; `"inline"` block bodies unwrap a single `<p>...</p>`. |
| `args` | list of names | `[]` | Names assigned to positional arguments in order. |
| `params` | list of names | `[]` | Optional named arguments initialized to `nil` when omitted (preventing page variables of the same name from leaking in). |

Inside a shortcode template:
- Positional arguments are available by their `args` names and as the `args` array; named arguments override positional arguments of the same name.
- Paired shortcodes also receive `body` (HTML-rendered Markdown in Markdown pages, raw text otherwise) and `source` (the raw Liquid-rendered body), both marked raw so HTML is not double-escaped.
- Other variables fall back to the calling page's scope (`site`, `page`, `collections`, etc.). Shortcodes may call other shortcodes (up to nesting depth 16) and cannot shadow built-in tags.

```liquid title="_includes/shortcodes/callout.liquid"
---
block: true
args: [kind]
params: [title]
---
<aside class="callout callout--{{ kind | default: 'note' }}">
  {% if title %}<strong>{{ title }}</strong>{% endif %}
  {{ body }}
</aside>
```

```liquid title="_content/guide/example.md" nocheck
{% callout "tip", title: "Shortcut" %}
Use **shortcodes** for reusable components.
{% endcallout %}
```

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
| [`term`](#term) | Taxonomies | Resolves a single term object `{ name, slug, label, ... }` from `taxonomies`. |
| [`terms`](#terms) | Taxonomies | Resolves a list of term names into `{ name, slug, label, ... }` objects. |
| [`related`](#related) | Collections | Finds pages sharing the most tags with the current page via a prebuilt inverted index. |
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

The result is `hello-world-2`: lowercase, with one hyphen for each run of characters that are not letters, numbers, `_`, or `~`. Latin letters lose their accents. The letters of other scripts stay, with their marks:

| Text | Slug |
| --- | --- |
| `Café au lait` | `cafe-au-lait` |
| `Привет, мир!` | `привет-мир` |
| `日本語` | `日本語` |

The filter removes apostrophes, and it removes hyphens and `_` at the start and at the end.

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

When any template or layout uses `excerpt`, Bouze precomputes excerpts once in parallel and caches them by source path so index pages, tag archives, and feeds never re-render the same Markdown body.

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

### `terms`

```liquid
{% assign page_tags = tags | terms: "tags" %}
{% for topic in page_tags %}
  <a href="/tags/{{ topic.slug }}/">{{ topic.label }}</a>
{% endfor %}
```

Converts a list of term names (or a single scalar name) into an array of distinct `{ name, slug, label, ... }` term objects using `taxonomies.<key>.<name>` from `_data/taxonomies.yml`. The taxonomy key argument (for example `"tags"`) is required.

### `related`

```liquid
{% assign related_posts = collections | related: 3 %}
{% for post in related_posts %}
  <a href="{{ post.url | replace: 'index.html', '' }}">{{ post.data.title }}</a>
{% endfor %}
```

Finds up to `limit` pages (default `5`) from `collections` that share the most tags with the current page (excluding the current page itself). Candidates are ranked by shared tag count descending, then newest `date` descending, then `url` ascending.

Bouze builds an inverted tag index (`RelatedIndex`) once during `uses: collect`, so `collections | related` runs in $O(\sum |\text{tag}|)$ time per page without cloning or converting the `collections` map.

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

All navigation filters operate on a sidebar list (typically loaded from `_data/sidebar.yml`), compare URLs with trailing `index.html` stripped, and resolve bare URL strings (such as `- /guide/intro/`) into `{ label, link }` using a pre-indexed URL-to-title map built from `collections.urls`.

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
