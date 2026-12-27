---
title: Markdown
description: CommonMark, GFM, diagrams, charts, MathML, alerts, custom asides, and synced tabs — all rendered live by Bouze.
---

Bouze renders Markdown through Blood's native `md` package combined with Douze's preprocessing extensions (`markdown/render.blood`). Every example on this page is rendered live during the build of this site.

## Configuration

Configure extensions under the top-level `markdown:` key in `douze.yml`:

```yaml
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

## Alerts and custom asides

Bouze supports both GitHub-style alert blockquotes (`> [!NOTE]`, `[!TIP]`, `[!IMPORTANT]`, `[!WARNING]`, `[!CAUTION]`) and fenced custom containers (`:::note[Title]`):

> [!NOTE]
> GitHub-style alert blockquotes map cleanly to semantic `<aside class="aside aside--note">` elements without extra JavaScript.

:::tip[Custom title]
Use `:::tip[Title]`, `:::note`, `:::caution`, or `:::danger` when you want custom headings or multiple blocks inside a callout.
:::

## Synced tabs

Wrap tab panels in `::::tabs[GroupName]` and `:::tab[Label]`. Bouze emits `tabs.css` and `tabs.js` only when at least one page actually uses tabs:

::::tabs[Package]
:::tab[douze.yml]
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

## Mermaid diagrams

Enable `mermaid: true` to render `mermaid` code fences directly to inline SVG at build time using Blood's pure-Blood `mermaid` package — no headless browser or Node.js required:

```mermaid
flowchart LR
    A[Markdown & Data] --> B[frontmatter]
    B --> C[liquid]
    C --> D[markdown]
    D --> E[highlight]
    E --> F[layout]
    F --> G[write]
```

## Graphviz diagrams

Enable `graphviz: true` to lay out `dot` or `graphviz` fences as inline SVG directly in Blood (`markdown/graphviz.blood`):

```dot
digraph workflow {
    rankdir=LR;
    pages -> permalink;
    permalink -> render;
    render -> markdown;
    markdown -> layout;
    layout -> write;
}
```

## Declarative YAML charts

Enable `charts: true` to render declarative YAML `chart` fences (`bar`, `line`, or `area`) to crisp inline SVG (`markdown/charts.blood`):

```chart
type: bar
title: Build time for 16,000 docs pages (seconds, lower is better)
labels: [Bouze, Douze C#, Hugo]
series:
  - name: Seconds
    values: [2.22, 6.95, 25.77]
```

## LaTeX math to MathML

Enable `math:` to compile inline `$...$` and display `$$...$$` formulas to standard HTML MathML at build time via Blood's `math.tex` package — zero client-side JavaScript needed.

Inline math such as $E = mc^2$ and $O(N \log N)$ renders alongside prose, and display equations sit on their own centered block:

$$
T_{\text{parallel}}(N, p) \approx \frac{T_{\text{serial}}(N)}{p} + T_{\text{reduce}}
$$

When a site uses math, Bouze automatically emits `math.0257f140.css` and the bundled STIX Two Math font into `math.output`.

## Tables, task lists, and footnotes

Standard GitHub Flavored Markdown features work out of the box:

- [x] CommonMark + GFM pipe tables and autolinks
- [x] Task lists and footnotes[^1]
- [x] Automatic heading IDs and `toc` metadata via `uses: headings`
- [x] Dual light/dark syntax highlighting via `uses: highlight`

[^1]: Footnote definitions are collected cleanly at the bottom of the rendered article.

## Code validation with `check-code`

Add `uses: check-markdown` before `markdown` and `uses: check-code` after `headings` to verify every unclosed code fence and parse every `json`, `yaml`, `toml`, and `douze.yml` fence on every build. Add `nocheck` to a fence's info string if a snippet is intentionally incomplete.
