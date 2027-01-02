---
title: Built-in steps
description: Every built-in workflow step in Bouze, with its shape, default match glob, and place in the default workflow.
liquid: false
---

Each entry under `steps:` in `bouze.yml` names a built-in step with `uses: <name>` and configures it with `with:`. This page lists all 19 built-in steps; each step has its own reference page documenting every option, output, and error. An unknown option stops the build, and an option of Douze that has no effect in Bouze gives a [warning](../configuration.md#settings-of-douze).

## All steps

| Step | Shape | Default `match` | Default workflow | What it does |
| --- | --- | --- | --- | --- |
| [data](data.md) | reduce | all incoming files | `site-data`, `folder-data` | Parses YAML, JSON, TOML, CSV, TSV, and XML files into site or folder scopes. |
| [frontmatter](frontmatter.md) | map (parallel) | `**/*.{md,html,liquid}` | `pages` | Extracts YAML (`---`) or TOML (`+++`) front matter, sets `page.date`, checks `require`, and filters drafts/future posts. |
| [git](git.md) | map | `**/*.{md,html,liquid}` | — | Sets `page.updated`, `page.created`, `page.commit`, `page.uncommitted`, and `page.authors` from Git history. |
| [permalink](permalink.md) | map (parallel) | every file | `permalink` | Computes clean output paths and sets `url` (or drops files with `permalink: false`). |
| [collect](collect.md) | reduce (read-only) | `**/*.html`, `**/*.md` | `collections` | Builds `collections.all`, `collections.<name>`, `collections.urls`, and source URL mappings for relative links. |
| [paginate](paginate.md) | map | `**/*.{html,md,json,liquid,xml,txt}` | `paginate` | Expands paginated pages (flat or grouped by `by`) into numbered or grouped output pages. |
| [liquid](liquid.md) | map (parallel) | `**/*.{html,md,json,liquid,xml,txt}` | `render` | Evaluates Liquid templates with content-type output encoding and Markdown code fence protection. |
| [check-markdown](check-markdown.md) | map (parallel) | `**/*.md` | — | Scans Markdown files and fails the build on unclosed fenced code blocks. |
| [markdown](markdown.md) | map (parallel) | `**/*.md` | `markdown` | Converts Markdown to HTML with GFM, alerts, asides, tabs, diagrams, charts, MathML, and relative link rewriting. |
| [headings](headings.md) | map (parallel) | `**/*.html` | — | Assigns unique GitHub-style `id` attributes to headings, optionally appends anchors, and populates `headings`, `toc`, and `page.heading`. |
| [check-code](check-code.md) | map (parallel) | `**/*.html` | — | Validates `json`, `yaml`/`yml`, and `toml` fenced code blocks in HTML pages. |
| [highlight](highlight.md) | map (parallel) | `**/*.html` | — | Highlights code fences using bundled TextMate grammars and VS Code themes with multi-theme CSS variables and WCAG contrast adjustment. |
| [layout](layout.md) | map (parallel) | `**/*.html` | `layout` | Wraps HTML pages in their `_includes/` layout chains using pre-parsed ASTs. |
| [links](links.md) | map (parallel) | `**/*.html` | — | Extracts outgoing links and `id` anchors into `links` and `anchors`, and optionally prepends `base-path` from `site.url`. |
| [redirects](redirects.md) | reduce (read-only) | every file | — | Generates HTML redirect stub pages (including prefix and fragment redirects) and an optional JSON manifest. |
| [check-links](check-links.md) | reduce (read-only) | every file | — | Verifies every internal link and `#fragment` anchor against all site files and redirects. |
| [minisearch](minisearch.md) | reduce (parallel) | `**/*.html` | — | Indexes page sections by heading and emits `index.json`, `minisearch.js`, `search.js`, and `search.css`. |
| [sitemap](sitemap.md) | reduce (read-only) | `**/*.html` | `sitemap` (when `site.url` is set) | Writes `sitemap.xml` and an optional `robots.txt`. |
| [write](write.md) | sink (parallel) | every file | `write` | Deduplicates files by output path, creates parent directories, and writes files to disk in parallel. |

## Shapes and wiring

- **Map steps** (`frontmatter`, `git`, `permalink`, `paginate`, `liquid`, `check-markdown`, `markdown`, `headings`, `check-code`, `highlight`, `layout`, `links`) transform matching files and pass unmatched files through unchanged.
- **Scope-publishing reduce steps** (`data`, `collect`) emit no files — they publish site or folder scopes. Any downstream step that needs both pages and those scopes must list both in `needs`, for example `needs: [permalink, collections]`.
- **Output-generating reduce steps** (`redirects`, `minisearch`, `sitemap`) emit only their own generated files, so `write` must list both the main page branch and these branches: `needs: [links, search, sitemap, redirects]`.
- **Validation branch steps** (`check-links`) emit no files and run on a side branch without blocking downstream file flow, while still failing the build on errors.

```yaml title="bouze.yml"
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
  headings:
    needs: markdown
    uses: headings
    with:
      anchors: true
  highlight:
    needs: headings
    uses: highlight
    with:
      stylesheet: assets/code.css
  layout:
    needs: highlight
    uses: layout
  links:
    needs: layout
    uses: links
  check-links:
    needs: links
    uses: check-links
  write:
    needs: links
    uses: write
```

- `inputs` reads files directly from disk relative to the source directory; `needs` receives virtual files and scopes from upstream steps.
- `match` filters against each file's **current** virtual path (after `permalink`, `/_content/guide.md` is `/guide/index.md`; after `markdown`, `/guide/index.html`).
- Files that no step transforms (images, stylesheets, scripts, fonts) pass straight through to `write`.

Run `bouze --print-workflow` to print the resolved workflow YAML, and see [Configuration (`bouze.yml`)](../configuration.md#steps) for the full step schema.
