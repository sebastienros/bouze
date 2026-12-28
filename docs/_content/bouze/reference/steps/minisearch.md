---
title: minisearch
description: Indexes HTML pages by heading section and emits a self-contained client-side MiniSearch index, runtime, and search UI.
liquid: false
---

`uses: minisearch` scans rendered HTML pages in parallel, splits each page into heading-delimited prose and code sections, writes `index.json`, and bundles the self-contained client runtime (`minisearch.js`, `search.js`, and `search.css`) into `with.output` — with zero Node.js or external binaries.

Because `minisearch` emits only its four search files, [write](write.md) must depend on both the main page branch and the search step (for example `needs: [links, search]`).

| | |
| --- | --- |
| Shape | reduce (read-only, parallel extraction) |
| Default `match` | `**/*.html` |
| Default workflow | no |

## What it does

- **Deterministic ordering** — sorts matching pages by virtual path before extracting sections so `index.json` document IDs are identical regardless of `-p` parallelism.
- **Scoped extraction** — indexes the content inside `data-search-body` (up to `</article>` or `</main>`) when present; otherwise `<main>`, otherwise `<body>`, otherwise the full HTML fragment.
- **Heading sections** — creates one document for the page intro and one per `<h2>`, `<h3>`, and `<h4>` heading with breadcrumb hierarchy (`Parent › Child`) and direct `#<id>` anchor URLs (using IDs added by [headings](headings.md)).
- **Prose vs. code separation** — extracts `<pre>` code blocks into a separate `code` field weighted lower (`0.3`) than `title` (`6`), `heading` (`4`), `keywords` (`4`), and prose `text` (`1.5`), with `fuzzy: 0.2`.
- **Skipped elements** — ignores HTML comments, `<script>`, `<style>`, `<noscript>`, `<template>`, `<svg>`, `<canvas>`, `<iframe>`, `<button>`, `<select>`, `<textarea>`, `<h1>`, and elements with `data-search-ignore`, `aria-hidden="true"`, `hidden` (except hidden diagram `<pre hidden>` source blocks, which are indexed as code), `sr-only`, or `heading-anchor`.
- **Metadata keywords** — populates the intro document's `keywords` field from `description`, `keywords`, and `tags` (front matter, folder data, or site data).
- **Page exclusions** — skips pages with `search: false` in metadata or paths matched by `with.skip`.
- **Emitted files** — writes four files under `with.output` (default `/search/`): `index.json`, `minisearch.js`, `search.js`, and `search.css`.

## Options

| Option | Type | Default | Meaning |
| --- | --- | --- | --- |
| `output` | folder | `search` | Output directory where `index.json`, `minisearch.js`, `search.js`, and `search.css` are written. |
| `skip` | glob or list of globs | none | Output paths excluded from indexing (for example `["index.html", "404.html"]`). |

## HTML attributes and front matter

| Attribute or key | Effect |
| --- | --- |
| `search: false` | Front matter or folder data: excludes the entire page from the search index. |
| `title`, `description`, `keywords`, `tags` | Front matter or folder data: sets the document `title` and `keywords`. |
| `data-search-body` | Restricts indexing on that page to the marked container element. |
| `data-search-ignore` | Excludes an element and its children from indexing. |

## Client UI and API

Load `search.css` and `search.js` (or lazy-load them when a search dialog opens):

```html
<link rel="stylesheet" href="/search/search.css">
<div id="search"></div>
<script src="/search/search.js"></script>
<script>
  new DouzeSearchUI({
    element: "#search",
    base: "/search/",
    placeholder: "Search",
    showSubResults: true
  });
</script>
```

Or use the headless JavaScript API directly:

```js
const search = await DouzeSearch.load("/search/");
const grouped = search.search("permalink");
const raw = search.searchRaw("permalink");
const suggestions = search.autoSuggest("perm");
```

See [Add site search recipe](../../recipes/search.md) for theming variables, keyboard shortcuts, and lazy-loading inside a `<dialog>`.

## Example

```yaml title="bouze.yml"
steps:
  layout:
    needs: headings
    uses: layout
  links:
    needs: layout
    uses: links
  search:
    needs: links
    uses: minisearch
    with:
      output: search
      skip: ["index.html", "404.html"]
  write:
    needs: [links, search]
    uses: write
```

## Related

- [Add site search recipe](../../recipes/search.md)
- [headings](headings.md)
- [layout](layout.md)
- [write](write.md)
