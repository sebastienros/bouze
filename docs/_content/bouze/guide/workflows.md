---
title: Workflows
description: How bouze.yml connects steps, data scopes, and virtual files into a build graph.
---

Every Bouze build executes a directed acyclic graph (DAG) of **steps**. Each step receives virtual files from disk (`inputs`) or upstream steps (`needs`), transforms matching files or publishes metadata scopes, and passes its outputs to downstream steps.

## Default workflow vs. `bouze.yml`

If a site has no `bouze.yml` file (or defines `site:` and `markdown:` without a `steps:` mapping), Bouze infers the default workflow automatically:

1. `site-data` reads `_data/**/*.{yml,yaml,json,xml,toml,csv,tsv}` into site scope (omitted when `site.data` is `/`).
2. `folder-data` reads `_content/**/*.{yml,yaml,json,xml,toml}` into folder-scoped defaults.
3. `pages` reads `_content/**` (excluding data files), parses YAML/TOML front matter, and drops drafts/future posts unless `--drafts` is set.
4. `permalink` assigns clean URLs (`/about.md` → `/about/index.html`) and drops files with `permalink: false`.
5. `collections` groups pages into `collections.all`, `collections.<name>`, and `collections.urls`, and builds the source map for relative Markdown links.
6. `paginate` expands pages with `pagination:` front matter.
7. `render` evaluates Liquid templates.
8. `markdown` converts `.md` files to `.html`.
9. `layout` wraps HTML files in their `_includes/` layout chain.
10. `sitemap` generates `sitemap.xml` and `robots.txt` when `site.url` is set (unless `site.sitemap: false`).
11. `write` writes all resulting files to the output directory.

Run `bouze --print-workflow` to inspect the resolved YAML graph at any time, and save its output as `bouze.yml` whenever you want to add steps like `git`, `headings`, `highlight`, `check-markdown`, `check-code`, `links`, `check-links`, `redirects`, or `minisearch`.

## Anatomy of `bouze.yml`

A `bouze.yml` file has optional top-level sections `site`, `markdown`, `steps`, and `vars`:

```yaml title="bouze.yml"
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

## Step fields

Every entry under `steps:` supports:

| Field | Type | Description |
| --- | --- | --- |
| `uses` | string | Built-in step ID (for example `frontmatter`, `markdown`, `write`). |
| `inputs` | string or list | Glob patterns (with `!` exclusions) read directly from the source directory. |
| `needs` | string or list | Upstream step names whose files and scopes feed into this step. |
| `match` | string or list | Restricts which incoming virtual files the step transforms; unmatched files pass through unchanged. |
| `with` | mapping | Step-specific configuration options. |
| `enabled` | boolean | Set to `false` to remove the step from the build. A step that needs a removed step gets the `needs` of that step. |

Step names must match `[a-z][a-z0-9-]*` (up to 64 characters). Bouze removes the disabled steps, topologically sorts the other steps, and fails early if it finds a cycle, an unknown dependency, or a step without `needs` and `inputs`.

## Branches and merging

Some steps emit no files — they either publish scopes (`data`, `collect`) or validate the site (`check-links`). Others emit only their own generated artifacts (`redirects`, `minisearch`, `sitemap`).

- When a step needs both pages and published scopes, list both upstream steps: `needs: [permalink, collections]`.
- When `write` should write both your rendered pages and generated side-branch files, list every output branch: `needs: [links, search, sitemap, redirects]`.
- Validation steps like `check-links` sit on a leaf branch (`needs: [links, redirects]`) without `write` needing to wait for them.

## Data scopes and precedence

Metadata attached to a file resolves across layered scopes from highest to lowest precedence:

1. **Page metadata** — YAML (`---`) or TOML (`+++`) front matter, step-generated fields (`url`, `page`, `toc`, `headings`, `pagination`), and `capture` variables.
2. **Folder data** — `uses: data` with `scope: folder`, walking from the page's own directory up toward `/`.
3. **Site data** — `uses: data` with `scope: site`, plus `collections` published by `collect`.
4. **Settings scope** — `site.url` from `bouze.yml` (completed under any `site` mapping in site data).
5. **Layout fallback** — inside `uses: layout`, front matter from the layout chain (inner layout over outer layout).

When a step lists multiple entries in `needs: [a, b]`, earlier entries take precedence over later ones when merging scopes.

## Read-only branches and zero-copy handoff

Steps such as `collect`, `minisearch`, `redirects`, `sitemap`, and `check-links` inspect upstream files without mutating them. In Bouze's engine (`steps/engine.blood`):

- Single-upstream read-only steps borrow the upstream `Vec<VirtualFile>` directly with zero cloning.
- Every step's downstream consumer count is computed ahead of time; when the last consumer of a step runs, Bouze moves its file buffer directly and immediately releases upstream memory.

See [Configuration (`bouze.yml`)](../reference/configuration.md) for the complete schema and [Built-in steps](../reference/steps/index.md) for all 19 step reference pages.
