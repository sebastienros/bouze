---
title: Add client-side search
description: "Add fast, zero-dependency full-text search with uses: minisearch, section anchors, and a themed search UI."
liquid: false
---

[`uses: minisearch`](../reference/steps/minisearch.md) builds a heading-delimited search index (`index.json`) and emits a self-contained browser search runtime (`minisearch.js`, `search.js`, `search.css`) directly during the Bouze build.

## 1. Add `headings` and `minisearch` to `bouze.yml`

Run [`headings`](../reference/steps/headings.md) before `layout` so every `<h2>`–`<h4>` gets an `id`, then wire `minisearch` after `layout` (or `links`) and add it to `write.needs`:

```yaml title="bouze.yml"
steps:
  markdown:
    needs: render
    uses: markdown
  headings:
    needs: markdown
    uses: headings
    with:
      anchors: true
  layout:
    needs: headings
    uses: layout
  search:
    needs: layout
    uses: minisearch
    with:
      output: search
      skip: ["index.html", "404.html"]
  write:
    needs: [layout, search]
    uses: write
```

## 2. Mark searchable content in your layout

Add `data-search-body` to your main `<article>` element and `data-search-ignore` to chrome like breadcrumbs or footers so only real documentation prose and code are indexed:

```html title="_includes/doc.html"
<article data-search-body>
  <p class="eyebrow" data-search-ignore>Guide</p>
  <h1>{{ title }}</h1>
  {{ content | raw }}
</article>
```

Exclude individual pages (like a landing page or 404 page) with `search: false` in front matter.

## 3. Mount the search UI

Include `search.css` and `search.js` and initialize `DouzeSearchUI`:

```html
<link rel="stylesheet" href="/search/search.css">
<div id="search"></div>
<script src="/search/search.js"></script>
<script>
  new DouzeSearchUI({
    element: "#search",
    base: "/search/",
    placeholder: "Search documentation...",
    showSubResults: true
  });
</script>
```

## 4. Theme with CSS custom properties

Override any of these variables in your site stylesheet to match your palette (light and dark):

```css
:root {
  --douze-search-primary: #c92a2a;
  --douze-search-text: #1c1917;
  --douze-search-muted: #57534e;
  --douze-search-background: #ffffff;
  --douze-search-surface: #f5f5f4;
  --douze-search-border: #e7e5e4;
  --douze-search-highlight: #fef08a;
  --douze-search-radius: 8px;
}
```

## Related

- [`minisearch` step reference](../reference/steps/minisearch.md)
- [`headings` step reference](../reference/steps/headings.md)
- [Navigation & sidebars guide](../guide/navigation.md)
