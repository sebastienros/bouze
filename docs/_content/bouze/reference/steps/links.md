---
title: links
description: Extracts HTML links and anchors for link checking and optionally prepends the base path from site.url.
liquid: false
---

`uses: links` scans rendered HTML pages to record every outgoing link (`href` and `src`) and every element `id` anchor into file metadata for [check-links](check-links.md). When `base-path: true` is set, it also prepends the path prefix of `site.url` to root-relative `href="/..."` and `src="/..."` attributes.

Place `links` after [layout](layout.md) so links inside layouts and navigation bars are scanned too.

| | |
| --- | --- |
| Shape | map (parallel) |
| Default `match` | `**/*.html` |
| Default workflow | no |

## What it does

- Scans opening HTML tags while skipping HTML comments (`<!-- ... -->`), closing tags, and `<style>` blocks (for `<script src="...">`, only the `src` attribute on the opening tag is read).
- Skips `<link rel="canonical">` when extracting links or rewriting base paths.
- Records metadata on each matched file:

| Key | Value |
| --- | --- |
| `links` | Deduplicated list of `{ url }` objects extracted from `href` and `src` attributes. |
| `anchors` | Deduplicated list of `id` attribute values found in the page. |

### `base-path` rewriting

When hosting a site under a sub-path such as `https://user.github.io/my-docs`, set `site.url: https://user.github.io/my-docs` and `with: { base-path: true }`. `links` extracts the path prefix (`/my-docs`) from `site.url` and rewrites root-relative attributes:

- `href="/guide/"` → `href="/my-docs/guide/"`
- `src="/assets/site.css"` → `src="/my-docs/assets/site.css"`

External URLs (`https://...`), relative URLs, `#fragment` links, and `<link rel="canonical">` are left untouched. When `site.url` has no path prefix, `base-path: true` does nothing.

## Options

| Option | Type | Default | Meaning |
| --- | --- | --- | --- |
| `base-path` | boolean | `false` | Prepends the path component of `site.url` to root-relative `href="/..."` and `src="/..."` attributes in HTML pages. |

## Example

```yaml title="bouze.yml"
site:
  url: https://example.com/docs

steps:
  pages:
    inputs: "_content/**"
    uses: frontmatter
  permalink:
    needs: pages
    uses: permalink
    with:
      root: _content
  markdown:
    needs: permalink
    uses: markdown
  headings:
    needs: markdown
    uses: headings
  layout:
    needs: headings
    uses: layout
  links:
    needs: layout
    uses: links
    with:
      base-path: true
  check-links:
    needs: links
    uses: check-links
  write:
    needs: links
    uses: write
```

## Related

- [check-links](check-links.md)
- [headings](headings.md)
- [Routing guide](../../guide/routing.md)
- [GitHub Pages guide](../../guide/github-pages.md)
