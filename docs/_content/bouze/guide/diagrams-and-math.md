---
title: Diagrams & math
description: Render Mermaid diagrams, Graphviz DOT graphs, declarative YAML charts, and LaTeX-to-MathML equations at build time with zero JavaScript.
---

Bouze renders diagrams, charts, and mathematical formulas directly into semantic inline SVG and standard HTML MathML during the build — no headless browser, no Node.js, and no client-side rendering scripts required.

## Configuration

Enable the features you need under `markdown:` in `bouze.yml`:

```yaml title="bouze.yml"
markdown:
  mermaid: true
  graphviz: true
  charts: true
  math:
    output: assets/math
```

All four features are opt-in and default to `false`.

## Mermaid diagrams

With `mermaid: true`, any `mermaid` fenced code block renders at build time via Blood's pure-Blood `mermaid` package into a `<figure class="diagram">` containing inline SVG, an optional `<figcaption>` (when `title="..."` is on the fence), and the original source inside `<pre class="mermaid" hidden>` (which [`minisearch`](../reference/steps/minisearch.md) indexes as searchable code):

```mermaid title="Build pipeline"
flowchart LR
    A[Markdown & Data] --> B[frontmatter]
    B --> C[liquid]
    C --> D[markdown]
    D --> E[highlight]
    E --> F[layout]
    F --> G[write]
```

## Graphviz DOT diagrams

With `graphviz: true`, `dot` and `graphviz` code fences are laid out and rendered to inline SVG directly in pure Blood (`markdown/graphviz.blood`):

```dot title="DAG dependencies"
digraph workflow {
    rankdir=LR;
    pages -> permalink;
    permalink -> collections;
    permalink -> render;
    collections -> render;
    render -> markdown;
    markdown -> layout;
    layout -> write;
}
```

## Declarative YAML charts

With `charts: true`, `chart` fences accept a declarative YAML specification supporting `bar`, `line`, and `area` chart types (`markdown/charts.blood`):

```yaml nocheck
type: bar
title: Build time for 16,000 docs pages (seconds, lower is better)
labels: [Bouze, Douze C#, Hugo]
series:
  - name: Seconds
    values: [32.21, 15.24, 35.61]
```

Rendered live:

```chart
type: bar
title: Build time for 16,000 docs pages (seconds, lower is better)
labels: [Bouze, Douze C#, Hugo]
series:
  - name: Seconds
    values: [32.21, 15.24, 35.61]
```

Supported chart YAML keys:

| Key | Meaning |
| --- | --- |
| `type` | `bar` (default), `line`, or `area`. |
| `title` | Accessible `aria-label` title (overridden by `title="..."` on the fence). |
| `labels` (or `x`) | Category labels along the X axis. |
| `series` | List of `{ name, values }` (or `{ name, data }`) series; for a single series you may also pass a top-level `data:` list directly. |

## LaTeX math to MathML

With `math:` enabled, Bouze compiles LaTeX formulas to standard HTML MathML via Blood's `math.tex` package in three forms:

1. **Inline math** — `$E = mc^2$` and `$O(N \log N)$` render inline inside prose: $E = mc^2$ and $O(N \log N)$.
2. **Display blocks** — `$$ ... $$` on its own lines (or single-line `$$ ... $$`):

$$
T_{\text{parallel}}(N, p) \approx \frac{T_{\text{serial}}(N)}{p} + T_{\text{reduce}}
$$

3. **`math` code fences** — fenced blocks with language `math`:

```math
\sum_{k=1}^{n} k = \frac{n(n+1)}{2}
```

### Prices

The `$` that opens a formula has no space after it. The `$` that closes it has no space before it and no digit after it. Thus `$5 and $10` stays text. Write `\$` for a dollar sign that must stay text, as in `from \$5 to 10\$`.

### Math assets

When at least one page contains a formula:

- Bouze injects `<link rel="stylesheet" href="<math.output>/math.0257f140.css">` once before the first formula on that page.
- If `markdown.math.output` is configured (for example `assets/math`), Bouze automatically emits `math.0257f140.css`, the bundled `stix-two-math.03f1adf3.woff2` font, and `stix-two-math.LICENSE.txt` into that folder.
- Sites without any formulas emit none of these files.

## Related

- [Markdown guide](markdown.md)
- [`markdown` step reference](../reference/steps/markdown.md)
- [Configuration: `markdown`](../reference/configuration.md#markdown)
