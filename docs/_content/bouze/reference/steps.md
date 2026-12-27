---
title: Steps reference
description: All 19 built-in workflow steps implemented in Bouze, their inputs, options, and outputs.
---

Bouze implements 19 core Douze workflow steps in `steps/`. Any step accepts standard fields (`inputs`, `needs`, `match`, `with`, `enabled`), and workflow validation also recognizes the full set of Douze step IDs so shared `douze.yml` files and `check-code` samples validate cleanly.

## Data and content ingestion

| Step (`uses:`) | Parallel | Summary & key `with:` options |
| --- | --- | --- |
| `data` | — | Parses YAML (`.yml`, `.yaml`), JSON (`.json`), TOML (`.toml`), CSV (`.csv`), and TSV (`.tsv`) files into metadata scopes. `scope: site \| folder`, `root: _content` (for folder scope). |
| `frontmatter` | Yes | Splits YAML (`---`) or TOML (`+++`) front matter from file bodies. `require: [title, ...]` fails the build if required keys are missing. |
| `git` | — | Runs `git status` and `git log` to populate `page.updated`, `page.uncommitted`, and `page.authors`. Supports `ignore-authors: ["*[bot]"]`. |

## Routing, collections, and pagination

| Step (`uses:`) | Parallel | Summary & key `with:` options |
| --- | --- | --- |
| `permalink` | Yes | Strips `with.root` (default `_content`), resolves clean URLs and custom `permalink:` templates, and drops `draft: true` / future-dated pages (unless `--drafts`) or `permalink: false`. |
| `collect` | Read-only | Groups pages into `collections.<name>` (by folder or `tags`), builds pre-indexed lookup tables for `previous_item` / `next_item`, and generates the default `sidebar` scope. |
| `paginate` | — | Splits pages defining `pagination:` front matter (by collection or taxonomy term) into multiple numbered pages with `pagination.items`, `page_number`, `total_pages`, and `previous`/`next` URLs. |

## Rendering and presentation

| Step (`uses:`) | Parallel | Summary & key `with:` options |
| --- | --- | --- |
| `liquid` | Yes | Evaluates Liquid templates across `.html`, `.md`, `.json`, `.liquid`, `.xml`, `.txt`. `encode: auto \| html \| xml \| json \| none`; `protect: none` disables Markdown fence protection. |
| `markdown` | Yes | Converts `.md` files to `.html` with CommonMark/GFM, alerts, custom asides, synced tabs, Mermaid, Graphviz, YAML charts, and LaTeX-to-MathML. Emits tabs/math assets only when used. |
| `headings` | Yes | Assigns deterministic unique `id` attributes to headings (`levels: [2, 3]`), optionally inserts anchor links (`anchors: true`), and populates `toc`. |
| `highlight` | Yes | Highlights `<pre><code class="language-...">` blocks using TextMate grammars (`tm-grammars` + Blood `source.blood`) and VS Code themes (`tm-themes`) with multi-theme CSS variables (`--0` / `--1`) and WCAG contrast adjustment. Supports `themes`, `min-contrast`, `grammars`, `aliases`, `markers`, `title-from-comment`, `copy-terminal-comments`, `line-numbers`, `tab-width`, `stylesheet`, line/inline markers, diff syntax, and collapsed sections. |
| `layout` | Yes | Pre-resolves `_includes/` layout chains once and wraps matching `.html` files from inner to outer layout. |

## Validation, links, and site outputs

| Step (`uses:`) | Parallel | Summary & key `with:` options |
| --- | --- | --- |
| `check-markdown` | Yes | Scans `.md` files before Markdown conversion and fails on any unclosed fenced code block with line numbers. |
| `check-code` | Yes | Validates `json`, `yaml`/`yml`, `toml`, and `douze.yml` code blocks in rendered HTML. Options: `skip: nocheck`, `errors: warn`, `ignore: [...]`. |
| `links` | Yes | Extracts outgoing internal links and heading/element anchors from HTML pages; prepends `base-path` to root-relative URLs when configured. |
| `redirects` | Read-only | Reads redirect rules from `with.data` (`_data/redirects.yml`), writes HTML meta-refresh redirect stubs, and optionally emits `with.manifest` (`redirects.json`). |
| `check-links` | Read-only | Verifies every internal link and `#fragment` anchor against all site pages and redirect routes, failing the build on broken links. |
| `minisearch` | Yes | Extracts heading-delimited sections in parallel and writes `index.json`, `minisearch.js`, `search.js`, and `search.css` into `with.output`. Supports `skip: [...]`. |
| `sitemap` | Read-only | Generates XML sitemap (`with.output`, default `sitemap.xml`) from page URLs and timestamps when `site.url` is configured; optional `robots: false`. |
| `write` | Yes | Creates output directories in sorted order and writes all virtual files to disk in parallel. |
