---
title: Workflows
description: How douze.yml connects steps, data scopes, and virtual files into a build graph.
---

Every Bouze build executes a directed acyclic graph (DAG) of **steps**. Each step receives virtual files from disk (`inputs`) or upstream steps (`needs`), transforms those files or publishes metadata scopes, and hands its outputs to downstream steps.

## Default workflow vs. `douze.yml`

If a site has no `douze.yml` file (or defines `site:` and `markdown:` without a `steps:` mapping), Bouze generates the standard Douze workflow automatically:

1. `site-data` reads `_data/**/*.{yml,yaml,json,toml,csv,tsv}` into site scope.
2. `folder-data` reads `_content/**/*.{yml,yaml,json,toml}` into folder-scoped defaults.
3. `pages` reads `_content/**` (excluding data files) and parses YAML/TOML front matter.
4. `permalink` assigns clean URLs (`/about.md` → `/about/index.html`) and drops drafts/future posts unless `--drafts` is set.
5. `collections` groups pages into `collections.<name>` and builds the default `sidebar`.
6. `paginate` expands paginated list pages.
7. `render` evaluates Liquid templates.
8. `markdown` converts `.md` files to `.html`.
9. `headings` assigns heading IDs and populates `toc`.
10. `layout` wraps HTML files in their `_includes/` layout chain.
11. `links` extracts internal links and anchors (and applies `base-path` when configured).
12. `sitemap` generates `sitemap.xml` when `site.url` is set (unless `site.sitemap: false`).
13. `write` writes all resulting files to the output directory.

Run `./bouze --print-workflow` to inspect the resolved YAML graph at any time.

## Anatomy of `douze.yml`

A `douze.yml` file has three top-level sections: `site`, `markdown`, and `steps` (an optional `vars` section is also accepted):

```yaml
site:
  url: https://example.com
  content: _content
  data: _data
  includes: _includes
  output: _site

markdown:
  extensions: [pipetables, footnotes, tasklists, autolinks, alerts, customcontainers]
  mermaid: true
  graphviz: true
  charts: true

steps:
  site-data:
    inputs: "_data/**/*.{yml,yaml,json}"
    uses: data
    with:
      scope: site
  pages:
    inputs: ["_content/**", "!_content/**/*.{yml,yaml,json}"]
    needs: site-data
    uses: frontmatter
    with:
      require: [title]
  permalink:
    needs: pages
    uses: permalink
    with:
      root: _content
  render:
    needs: permalink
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

## Step fields

Every entry under `steps:` supports:

| Field | Type | Description |
| --- | --- | --- |
| `uses` | string | Built-in step ID (for example `frontmatter`, `markdown`, `write`). |
| `inputs` | string or list | Glob patterns (with `!` exclusions) read directly from the source directory. |
| `needs` | string or list | Upstream step names whose files and scopes feed into this step. |
| `match` | string or list | Restricts which incoming virtual files the step transforms; unmatched files pass through unchanged. |
| `with` | mapping | Step-specific configuration options. |
| `enabled` | boolean | Set to `false` to skip a step without deleting its definition. |

Step names must match `[a-z][a-z0-9-]*` (up to 64 characters). Bouze topologically sorts all enabled steps and fails early if a cycle or unknown dependency is detected.

## Data scopes and precedence

Metadata attached to a file is resolved across layered scopes from highest to lowest precedence:

1. **Page front matter** (YAML `---` or TOML `+++` at the top of a file, plus step-generated fields such as `url`, `toc`, and `page`).
2. **Folder data** (`uses: data` with `scope: folder`), walking from the page's own directory up toward the root.
3. **Site data** (`uses: data` with `scope: site`, plus `collections` published by `collect`).
4. **Settings scope** (`site.url` from `douze.yml`).
5. **Default scope** (auto-generated `sidebar` from `collect` when the site does not supply its own `sidebar.yml`).

When a step lists multiple entries in `needs: [a, b]`, earlier entries take precedence over later ones when merging scopes.

## Read-only branches and zero-copy handoff

Steps such as `collect`, `minisearch`, `redirects`, `sitemap`, and `check-links` inspect upstream files without mutating them. In Bouze's engine (`steps/engine.blood`):

- Single-upstream read-only steps borrow the upstream `Vec<VirtualFile>` directly with zero cloning.
- Every step's downstream consumer count is computed ahead of time; when the last consumer of a step runs, Bouze moves its file buffer directly and immediately releases upstream memory.

See the [Steps reference](../reference/steps.md) for all 19 implemented steps and their options.
