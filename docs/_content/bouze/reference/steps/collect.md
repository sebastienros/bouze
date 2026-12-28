---
title: collect
description: Groups pages into collections.all, collections.<name>, and collections.urls, and records source URLs for relative Markdown link rewriting.
liquid: false
---

`uses: collect` gathers pages into site-scoped collections (`collections.all`, `collections.<name>`, and `collections.urls`) and builds the source-to-URL index used by [markdown](markdown.md) to rewrite relative links.

The step is read-only and emits no files. Any downstream step that needs both pages and collections must list both in `needs` (for example `needs: [permalink, collections]`).

| | |
| --- | --- |
| Shape | reduce (read-only) |
| Default `match` | `**/*.html`, `**/*.md` |
| Default workflow | yes, as `collections` |

## What it does

For every matched file, `collect` creates a collection item:

| Member | Value |
| --- | --- |
| `data` | Page's own metadata overlaid onto its inherited folder data at the point `collect` runs (`item.data.title`, `item.data.url`). |
| `date` | Sort date: front matter `date`, else `page.date` (absent if neither is a date). |
| `url` | Page's `url` (including `index.html`), when set. |
| `inputPath` | Source path of the page (`/_content/posts/hello.md`), or its virtual path if generated. |
| `content` | File text at the point `collect` runs, included only when `with.content: true` (for non-binary files). |

Items are sorted in ascending order by `(date, path, input index)` (items without a date sort first). The step then publishes a site scope under `collections` (or `with.name`):

| Variable | Contents |
| --- | --- |
| `collections.all` | All matched items in sorted order. |
| `collections.<name>` | Items whose `collection` or `tags` (string or list, from front matter, folder data, or site data) contain `<name>`. |
| `collections.urls` | Mapping from normalized URL (trailing `index.html` stripped, e.g. `"/guide/intro/"`) to the first matching item. |

When `with.name` is `"collections"` (the default), the step also records the source-path-to-URL map (`collections:sources`) for all incoming files so [markdown](markdown.md) can rewrite relative `.md` links and relative asset paths cleanly.

Bouze's engine automatically indexes each published collection list by URL on `BuildContext` so [`previous_item` and `next_item`](../liquid.md#previous_item-and-next_item) run in O(1) time.

## Options

| Option | Type | Default | Meaning |
| --- | --- | --- | --- |
| `name` | string | `collections` | Top-level site scope key under which collections are published. Use a distinct name when defining multiple `collect` steps. |
| `content` | boolean | `false` | When `true`, attaches each non-binary file's current text as `item.content`. |

## Example

Collect Markdown pages for blog listings and navigation, plus a second collection after Markdown rendering that includes rendered HTML content:

```yaml title="bouze.yml"
steps:
  pages:
    inputs: "_content/**"
    uses: frontmatter
  permalink:
    needs: pages
    uses: permalink
    with:
      root: _content
  collections:
    needs: permalink
    uses: collect
  markdown:
    needs: [permalink, collections]
    uses: markdown
  docs-html:
    needs: markdown
    uses: collect
    match: "docs/**/*.html"
    with:
      name: docs
      content: true
  render:
    needs: [markdown, docs-html]
    uses: liquid
  write:
    needs: render
    uses: write
```

## Related

- [Collections guide](../../guide/collections.md)
- [paginate](paginate.md)
- [Liquid filters: `previous_item`, `next_item`, `group_by`, `feed`](../liquid.md)
- [Template data: `collections`](../template-data.md#collections)
