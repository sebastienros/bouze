---
title: Introduction
description: What Bouze is, how it relates to Douze, and what makes it different.
---

Bouze is a pure-[Blood](https://github.com/anomalyco/blood) implementation of [Douze](https://github.com/sebastienros/douze), a workflow-driven static site generator.

It reads the same `douze.yml` workflow files, front matter, data scopes, Liquid templates, and Markdown extensions, and compiles to a single **4.54 MiB** stripped native executable with zero C or FFI dependencies.

## Why Bouze

- **Same workflow model as Douze.** Every build is a directed acyclic graph of steps (`frontmatter`, `permalink`, `collect`, `liquid`, `markdown`, `headings`, `highlight`, `layout`, `links`, `minisearch`, `sitemap`, `write`, and more). A site without `douze.yml` runs the inferred default workflow automatically.
- **Tiny standalone binary.** Compiling with Blood produces a `4.54 MiB` native Linux x86-64 binary — 13× smaller than Hugo (`59.68 MiB`) and 19× smaller than Douze C# Native AOT (`87.51 MiB`) — with zero runtime dependencies.
- **Parallel on every core.** Bouze uses Blood's `std.tasks.PoolTasks` work-stealing thread pool across disk reads, front matter parsing, permalinks, Liquid rendering, Markdown conversion, heading extraction, syntax highlighting, layout wrapping, link scanning, search indexing, and file writes.
- **Built-in site authoring and validation.** Diagrams (Mermaid and Graphviz), YAML charts, LaTeX-to-MathML, synced tabs, alerts and custom asides, syntax highlighting, MiniSearch full-text indexing, redirects, sitemaps, Git history metadata, and link/code checks are all built into the single binary.

## How this site is built

Every page you are reading is built by Bouze itself from the `docs/` directory of the [bouze repository](https://github.com/sebastienros/bouze/tree/main/docs) using [docs/douze.yml](https://github.com/sebastienros/bouze/blob/main/docs/douze.yml).

On every push to `main`, GitHub Actions installs Blood `0.0.24`, runs `blood check` and `blood test`, builds the `bouze` binary, builds `docs/` (including `check-markdown`, `check-code`, and `check-links`), and deploys the result to GitHub Pages.

## Where to go next

- [Getting started](getting-started.md) — install the prebuilt `v0.1.0` binary and build your first site in under a minute.
- [Workflows](workflows.md) — understand `douze.yml`, step dependencies, scopes, and the default workflow.
- [Markdown](markdown.md) — live examples of diagrams, charts, MathML, alerts, asides, and tabs rendered by Bouze.
- [Liquid templates](liquid.md) — layouts, includes, variables, and Douze's navigation, taxonomy, and feed filters.
- [Parallelism & performance](performance.md) — how Bouze schedules work across cores and minimizes allocations.
- [Benchmarks](benchmarks.md) — head-to-head measurements against Douze (C# Native AOT) and Hugo.
