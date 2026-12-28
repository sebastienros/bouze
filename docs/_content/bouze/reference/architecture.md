---
title: Architecture & packages
description: Pure-Blood module layout, package.blood dependencies, and execution pipeline internals.
---

Bouze is a standalone Blood package (`package.blood`) organized as a flat `bouze` namespace with zero C bindings or external runtime libraries.

## Package dependencies

Bouze depends exclusively on 10 official Blood ecosystem packages declared in [`package.blood`](https://github.com/sebastienros/bouze/blob/main/package.blood):

| Package | Role in Bouze |
| --- | --- |
| `yaml` | Parses `douze.yml`, YAML front matter, site/folder data, chart specs, and `check-code` validation. |
| `toml` | Parses `+++` TOML front matter, `.toml` data files, and `check-code` validation. |
| `csv` | Parses `.csv` and `.tsv` site data tables into arrays of row objects. |
| `md` | CommonMark + GFM Markdown rendering engine. |
| `html` | HTML utilities and entity handling. |
| `xml` | XML utilities and validation support. |
| `regex` | Pure-Blood PCRE engine powering TextMate grammar tokenization and inline fence markers. |
| `zip` | Lazily decompresses bundled TextMate grammars (`tm-grammars` + `source.blood`) and VS Code themes (`tm-themes`). |
| `mermaid` | Pure-Blood Mermaid flowchart/diagram-to-SVG rendering. |
| `math.tex` | Pure-Blood LaTeX math-to-MathML compiler. |
| `liquid` (`pkg/liquid`) | Reusable zero-dependency, zero-capability (`caps: []`) Liquid template engine (Golden Liquid + Fluid parity). |

All standard I/O, filesystem access, TCP sockets (`serve`), process spawning (`git`), atomics, mutexes, and the `PoolTasks` work-stealing thread pool come from Blood's `std` library.

## Source layout

```text
bouze/
├── main.blood              # CLI argument parser, PoolTasks + Host entry point
├── workflow.blood          # douze.yml loader, SiteOptions, MarkdownOptions, DefaultWorkflow, topo sort
├── parallel.blood          # Worker sizing, chunk scheduling, compact helpers
├── vfile.blood             # VirtualFile, Metadata, DiskFile discovery
├── node.blood              # Dynamic JSON/YAML/TOML/CSV Node value model & JSON encoder
├── scope.blood             # Layered ScopeSet (page -> folder -> site -> settings -> default)
├── data_parse.blood        # YAML, JSON, TOML, CSV/TSV parsers into Node
├── datetime.blood          # ISO-8601 parsing, strftime formatting, RFC 822 / XML Schema dates
├── glob.blood              # GlobSet matcher with **, *, ?, {a,b}, and ! exclusions
├── sidebar.blood           # Auto sidebar builder and nav_* tree resolution
├── taxonomy.blood          # Taxonomy grouping, slugging, and term lookups
├── feeds.blood             # RSS 2.0 and Atom feed generators
├── serve.blood             # Built-in HTTP static file server over std.sys.Net
├── embedded_assets.blood   # Embedded MiniSearch, tabs, and MathML CSS/JS/font assets
├── highlighting/
│   ├── color.blood         # RGBA / CIE LCH color parsing and WCAG contrast adjustment
│   ├── theme.blood         # VS Code / TextMate JSON(C) theme loader, scope trie, code.css emitter
│   ├── tm_grammar.blood    # TextMate bundle loader, Oniguruma-to-PCRE normalizer, grammar AST
│   ├── tm_tokenizer.blood  # Lazy state-stack TextMate tokenizer with capture & injection support
│   ├── code_block.blood    # Fence meta parser, line/inline markers, diff syntax, collapsed sections
│   └── textmate_data.blood # Bundled textmate.zip (tm-grammars, tm-themes, Blood source.blood)
├── pkg/liquid/             # Standalone pure-Blood Liquid engine (`caps: []`, zero deps)
│   ├── README.md           # Package documentation, options reference, Host services, benchmarks
│   └── src/                # Parser, AST, Value/DateTime, standard filters, evaluator, Golden/Fluid tests
├── liquid/
│   ├── eval.blood          # Douze composable Host layers (ScopeSet resolver, _includes cache, clock)
│   └── filters.blood       # Douze navigation, taxonomy, TOC, excerpt, and feed filters
├── markdown/
│   ├── render.blood        # Douze Markdown preprocessor (alerts, asides, tabs, math, fences)
│   ├── graphviz.blood      # Pure-Blood DOT layout & SVG emitter
│   ├── charts.blood        # Declarative YAML bar/line/area chart SVG emitter
│   └── mathml.blood        # LaTeX-to-MathML wrapper
└── steps/
    ├── engine.blood        # DAG executor, consumer-counted buffer ownership, parallel disk reads
    └── *.blood             # 19 built-in step implementations
```

## Build execution flow

```mermaid
flowchart TD
    A[CLI & douze.yml] --> B[Topo-sort DAG & consumer counts]
    B --> C[Walk source dir & pre-parse _includes]
    C --> D[Parallel disk reads for inputs]
    D --> E[Run step: borrow read-only or par_for_chunks_mut]
    E --> F[Move/release upstream buffers when consumers reach 0]
    F --> G[Parallel write to output directory]
```

## Effect-typed architecture

Blood's algebraic effect system keeps side effects explicit across the codebase:

- Pure modules (`pkg/liquid`, `node.blood`, `glob.blood`, `markdown/charts.blood`, `markdown/graphviz.blood`) have zero I/O effects (`pkg/liquid` enforces `caps: []` in its manifest).
- Parallel compute steps declare `needs { std.tasks.Tasks }`.
- Only `engine.blood`, `steps/write.blood`, `steps/git.blood`, and `serve.blood` request `std.sys.Fs`, `std.sys.Process`, `std.sys.Clock`, or `std.sys.Net`.
- `main.blood` wires `provide { std.sys.Host, std.tasks.PoolTasks }` once at the process boundary.
