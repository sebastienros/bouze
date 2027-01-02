---
title: markdown
description: Converts Markdown files to HTML with GFM extensions, asides, tabs, diagrams, charts, MathML, and relative link rewriting.
liquid: false
---

`uses: markdown` converts `.md` files to `.html` using Blood's native `md` CommonMark/GFM parser plus Bouze's built-in preprocessing extensions (`markdown/render.blood`), configured by the top-level [`markdown:` section](../configuration.md#markdown) of `bouze.yml`.

| | |
| --- | --- |
| Shape | map (parallel) |
| Default `match` | `**/*.md` |
| Default workflow | yes, as `markdown` (after `render`, before `layout`) |

## What it does

For each matching non-binary file:

1. **Per-page opt-out** — if `markdown` resolves to `false` (front matter, folder data, or site data), the file remains untouched and keeps its `.md` path.
2. **Preprocessing & extensions** — handles:
   - CommonMark + GFM tables, task lists, strikethrough, and autolinks. HTML in the text stays as it is, also `<script>`, `<style>`, and `<iframe>`.
   - Footnotes (`[^id]` and `[^id]: ...`), numbered in the order of their first references and collected into a `<div class="footnotes">` block at the end of the page. The text in `{% markdown %}`, in `{% slot %}`, and in the body of a shortcode has its own block.
   - Custom containers (`:::note[Title]`, `:::tip`, `:::caution`, `:::danger`) and GitHub alert blockquotes (`> [!NOTE]`, `[!TIP]`, `[!IMPORTANT]`, `[!WARNING]`, `[!CAUTION]`).
   - Synced tabs (`::::tabs[Group]` / `:::tab[Label]`), injecting `tabs.css` and `tabs.js` once per page that uses tabs.
   - Inline SVG rendering for `mermaid` (`mermaid: true`), `dot`/`graphviz` (`graphviz: true`), and YAML `chart` (`charts: true`) fences.
   - Build-time LaTeX-to-MathML conversion for `$...$`, `$$...$$`, and `math` fences when `markdown.math` is enabled, injecting the math stylesheet once per page that uses math.
   - Code fence metadata preservation: info strings after the language (such as `title="bouze.yml" {1,3-5}`) are stored in `data-meta="..."` on `<code>` for downstream [check-code](check-code.md) and [highlight](highlight.md) steps.
3. **Relative link rewriting** — when an upstream [collect](collect.md) step published `collections:sources`, relative `href`, `src`, and `poster` attributes pointing to source `.md` pages or co-located assets are rewritten to their resolved output URLs (preserving `?query` and `#fragment` suffixes).
4. **Extension rename** — changes the virtual file path from `.md` to `.html` so downstream HTML steps (`headings`, `check-code`, `highlight`, `layout`, `links`) match it.
5. **Conditional asset emission** — if at least one page used tabs and `markdown.tabs.output` is set, emits `tabs.css` and `tabs.js`; if at least one page used math and `markdown.math.output` is set, emits `math.0257f140.css`, `stix-two-math.03f1adf3.woff2`, and `stix-two-math.LICENSE.txt`.

A Markdown page whose `permalink` produced a non-`.md` path (such as `/feed.xml`) is not matched by `**/*.md` and skips conversion automatically.

## Options

The `markdown` step takes no `with:` options of its own — all rendering settings live under the top-level [`markdown:`](../configuration.md#markdown) section of `bouze.yml`.

## Example

```yaml title="bouze.yml"
markdown:
  extensions: [pipetables, footnotes, tasklists, autolinks, alerts, customcontainers]
  aside:
    kinds: [note, tip, caution, danger]
  tabs:
    output: assets/tabs
  math:
    output: assets/math
  mermaid: true
  graphviz: true
  charts: true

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
  render:
    needs: [permalink, collections]
    uses: liquid
  markdown:
    needs: render
    uses: markdown
  layout:
    needs: markdown
    uses: layout
  write:
    needs: layout
    uses: write
```

## Related

- [Markdown guide](../../guide/markdown.md)
- [Diagrams and math guide](../../guide/diagrams-and-math.md)
- [Configuration: `markdown`](../configuration.md#markdown)
- [check-markdown](check-markdown.md), [headings](headings.md), [highlight](highlight.md)
