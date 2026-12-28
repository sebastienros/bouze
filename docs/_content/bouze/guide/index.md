---
title: Introduction
description: What Bouze is, how its workflow engine works, and what ships inside the single native binary.
---

Bouze is a workflow-driven static site generator written in pure [Blood](https://github.com/anomalyco/blood).

It compiles to a single **4.5 MiB** stripped native executable with zero C, FFI, Node.js, or runtime dependencies — turning Markdown, Liquid templates, and YAML/JSON/TOML/CSV/XML data into static sites across every CPU core.

## Why Bouze

- **Explicit workflow DAGs.** Every build is a directed acyclic graph of composable steps (`data`, `frontmatter`, `git`, `permalink`, `collect`, `paginate`, `liquid`, `markdown`, `headings`, `highlight`, `layout`, `links`, `redirects`, `minisearch`, `sitemap`, `write`, and validation steps). A site without `bouze.yml` runs the inferred default workflow automatically.
- **Tiny standalone binary.** Compiling with Blood produces a single native executable with zero external runtime dependencies — 13× smaller than Hugo and 19× smaller than C# Native AOT.
- **Parallel on every core.** Bouze schedules disk reads, front matter parsing, permalinks, Liquid rendering, Markdown conversion, heading extraction, TextMate syntax highlighting, layout wrapping, link scanning, search indexing, and file writes across Blood's `std.tasks.PoolTasks` work-stealing thread pool.
- **Batteries included.** TextMate syntax highlighting (`tm-grammars`, `tm-themes`, and Blood's `source.blood`), Mermaid and Graphviz diagrams, declarative YAML charts, LaTeX-to-MathML, synced tabs, alerts and custom asides, MiniSearch full-text search, redirects, sitemaps, Git history metadata, and link/code validation are all built into the single binary.

## How this site is built

Every page you are reading is built by Bouze itself from the `docs/` directory of the [bouze repository](https://github.com/sebastienros/bouze/tree/main/docs) using [docs/bouze.yml](https://github.com/sebastienros/bouze/blob/main/docs/bouze.yml).

On every push to `main`, GitHub Actions installs Blood `0.0.24`, runs `blood check` and `blood test`, builds the `bouze` binary, builds `docs/` (including `check-markdown`, `check-code`, and `check-links`), and deploys the result to GitHub Pages.

## Where to go next

- [Getting started](getting-started.md) — install the prebuilt binary and build your first site in under a minute.
- [Project structure](project-structure.md) — organize `_content/`, `_data/`, `_includes/`, and `bouze.yml`.
- [Workflows](workflows.md) — understand `bouze.yml`, step dependencies, scopes, and the default workflow.
- [Markdown](markdown.md), [Diagrams & math](diagrams-and-math.md), and [Syntax highlighting](syntax-highlighting.md) — author rich technical documentation.
- [Liquid templates](liquid.md) — layouts, includes, variables, and built-in navigation, taxonomy, and feed filters.
- [Built-in steps reference](../reference/steps/index.md) — detailed documentation for all 19 workflow steps.
- [Benchmarks](benchmarks.md) — measured build times, memory usage, and binary size.
