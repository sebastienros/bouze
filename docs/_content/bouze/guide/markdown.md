---
title: Markdown
description: CommonMark, GFM tables, alerts, custom asides, synced tabs, footnotes, relative link rewriting, and live examples rendered by Bouze.
---

Bouze renders Markdown through Blood's native `md` package combined with built-in preprocessing extensions (`markdown/render.blood`). Every example on this page is rendered live during the build of this site.

## Configuration

Configure extensions under the top-level `markdown:` key in `bouze.yml`:

```yaml title="bouze.yml"
markdown:
  extensions: [pipetables, footnotes, tasklists, definitionlists, attributes, autolinks, alerts, customcontainers]
  aside:
    kinds: [note, tip, caution, danger]
  tabs:
    output: assets/tabs
  mermaid: true
  graphviz: true
  charts: true
  math:
    output: assets/math
```

See [Configuration: `markdown`](../reference/configuration.md#markdown) and the [`markdown` step reference](../reference/steps/markdown.md) for all options.

## Alerts and custom asides

Bouze supports both GitHub-style alert blockquotes (`> [!NOTE]`, `[!TIP]`, `[!IMPORTANT]`, `[!WARNING]`, `[!CAUTION]`) and fenced custom containers (`:::note[Title]`):

> [!NOTE]
> GitHub-style alert blockquotes map cleanly to semantic `<aside class="aside aside--note">` elements without extra JavaScript.

:::tip[Custom title]
Use `:::tip[Title]`, `:::note`, `:::caution`, or `:::danger` when you want custom headings or multiple blocks inside a callout.
:::

Customize the HTML element (`tag`), base CSS class (`class`), allowed `kinds`, and default `titles` under `markdown.aside` in `bouze.yml`.

## Synced tabs

Wrap tab panels in `::::tabs[GroupName]` and `:::tab[Label]` (use more colons on the outer `::::tabs` container than on the inner `:::tab` panels). Bouze emits `tabs.css` and `tabs.js` into `markdown.tabs.output` only when at least one page actually uses tabs:

::::tabs[Package]
:::tab[bouze.yml]
```yaml
site:
  url: https://sebastienros.github.io
  output: _site
```
:::
:::tab[Front matter (YAML)]
```yaml
title: Hello Bouze
tags: [blood, ssg]
```
:::
:::tab[Front matter (TOML)]
```toml
title = "Hello Bouze"
tags = ["blood", "ssg"]
```
:::
::::

Tabs with the same group name stay synchronized across pages in `localStorage`.

## Relative links to pages and assets

When an upstream [`collect`](../reference/steps/collect.md) step runs after [`permalink`](../reference/steps/permalink.md), you can link directly to sibling `.md` files and co-located assets using relative paths:

```markdown
Read the [Workflows guide](workflows.md#step-fields) or inspect [built-in steps](../reference/steps/index.md).
```

Bouze rewrites relative `href`, `src`, and `poster` URLs to their resolved output URLs (preserving `?query` and `#fragment` suffixes) so links work both in source viewers like GitHub and on the built website.

## Diagrams, charts, and math

Bouze renders Mermaid diagrams, Graphviz DOT graphs, declarative YAML charts, and LaTeX-to-MathML equations directly at build time with zero Node.js or client-side JavaScript. See [Diagrams & math](diagrams-and-math.md) for live rendered examples and configuration.

## Code fences and syntax highlighting

Fenced code blocks preserve info-string metadata (`title="..."`, line ranges `{1,3-5}`, `ins={2}`, `del={3}`, `collapse={4-8}`, `showLineNumbers`) for the TextMate [`highlight`](../reference/steps/highlight.md) step. See [Syntax highlighting](syntax-highlighting.md) for examples.

## Tables, task lists, and footnotes

Standard GitHub Flavored Markdown features work out of the box:

- [x] CommonMark + GFM pipe tables and autolinks
- [x] Task lists and footnotes[^1]
- [x] Automatic heading IDs and `toc` metadata via [`uses: headings`](../reference/steps/headings.md)
- [x] Dual light/dark TextMate syntax highlighting via [`uses: highlight`](../reference/steps/highlight.md)

[^1]: Footnote definitions are collected cleanly at the bottom of the rendered article.

## HTML

HTML in a page stays as it is, also `<script>`, `<style>`, and `<iframe>`:

```markdown
The video: <iframe src="https://example.com/embed/1" title="Video"></iframe>
```

Bouze does not remove HTML. Use only pages from persons that you trust.

## Validation with `check-markdown` and `check-code`

Add [`uses: check-markdown`](../reference/steps/check-markdown.md) before `markdown` to catch unclosed fenced code blocks, and [`uses: check-code`](../reference/steps/check-code.md) after `markdown` (before `highlight`) to validate every `json`, `yaml`/`yml`, and `toml` fence on every build. Add `nocheck` to a fence's info string if a snippet is intentionally incomplete.
