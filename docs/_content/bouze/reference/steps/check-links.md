---
title: check-links
description: Verifies every internal link and #fragment anchor across the site and fails the build on broken links.
liquid: false
---

`uses: check-links` checks every internal link extracted by [links](links.md) against all files produced by the build (plus any redirect routes registered by [redirects](redirects.md)) and fails the build if any page, asset, or `#fragment` anchor is missing.

`check-links` is a read-only validation step that emits no files. Wire it as a side branch (`needs: [links, redirects]`) so [write](write.md) does not need to depend on it.

| | |
| --- | --- |
| Shape | reduce (read-only) |
| Default `match` | every file |
| Default workflow | no |

## What it checks

1. **Known targets** — builds a set of every incoming file's exact path, its normalized directory URL (trailing `index.html` stripped, with and without trailing `/`), and all `from` paths and prefixes registered by [redirects](redirects.md).
2. **Known anchors** — maps each page path to the set of element `id` attributes collected by [links](links.md) (including heading IDs added by [headings](headings.md)).
3. **Internal link verification** — for each link collected on each page:
   - Skips external and special schemes: `http://`, `https://`, `//`, `mailto:`, `tel:`, `javascript:`, `data:`.
   - Strips `?query` strings and splits `#fragment` anchors.
   - Resolves root-relative (`/guide/intro/`), relative (`../setup/`), and same-page (`#options`) links against the page's directory.
   - Verifies that the target exists (or matches a redirect) and, when a `#fragment` is present on a page with recorded anchors, verifies that the anchor exists on the target page.
4. **Failure reporting** — if any links or anchors are broken, fails the build with exit code `1` and lists up to the first 10 broken links (plus the count of any additional errors).

Make sure every step that emits linkable assets (such as [redirects](redirects.md), [minisearch](minisearch.md), or [sitemap](sitemap.md)) is reachable through `check-links`'s `needs` if pages link to those generated files.

## Options

None.

## Errors

```text
error: check-links: 2 broken link(s):
/guide/intro/index.html: broken link '/guide/missing/' (resolved to '/guide/missing/')
/guide/intro/index.html: broken anchor '#bad-id' on '/guide/workflows/'
```

## Example

```yaml title="bouze.yml"
steps:
  layout:
    needs: highlight
    uses: layout
  links:
    needs: layout
    uses: links
  redirects:
    needs: layout
    uses: redirects
    with:
      data: _data/redirects.yml
  check-links:
    needs: [links, redirects]
    uses: check-links
  write:
    needs: [links, redirects]
    uses: write
```

## Related

- [links](links.md)
- [headings](headings.md)
- [redirects](redirects.md)
- [check-markdown](check-markdown.md), [check-code](check-code.md)
