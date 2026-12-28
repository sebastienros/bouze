---
title: Reference
description: Complete reference for Bouze's command line, bouze.yml configuration, template data, Liquid engine, built-in steps, and architecture.
---

This section documents every command, configuration option, template variable, Liquid tag and filter, and built-in workflow step implemented in Bouze. For walkthroughs and conceptual guides, start with the [Guide](../guide/index.md) or [How-to recipes](../recipes/index.md).

## Reference pages

| Page | Contains |
| --- | --- |
| [CLI reference](cli.md) | `build`, `serve`, `help`, `version`, every flag, defaults, and exit codes. |
| [Configuration (`bouze.yml`)](configuration.md) | `site`, `markdown`, and `steps` schemas, globs, default workflow, and validation errors. |
| [Template data](template-data.md) | `page`, `url`, `content`, `collections`, `pagination`, `site`, `headings`, `toc`, `links`, `anchors`, `sidebar`, `taxonomies`, and scope precedence. |
| [Liquid filters and tags](liquid.md) | Standard Liquid tags and filters, built-in site filters, output encoding, and Markdown fence protection. |
| [Built-in steps](steps/index.md) | All 19 built-in workflow steps, their default `match` globs, and `with` options. |
| [Architecture & packages](architecture.md) | Blood source modules, package dependencies in `package.blood`, and build pipeline internals. |

## Built-in steps

| Group | Steps |
| --- | --- |
| Data & ingestion | [data](steps/data.md), [frontmatter](steps/frontmatter.md), [git](steps/git.md) |
| Routing & collections | [permalink](steps/permalink.md), [collect](steps/collect.md), [paginate](steps/paginate.md) |
| Rendering & presentation | [liquid](steps/liquid.md), [markdown](steps/markdown.md), [headings](steps/headings.md), [highlight](steps/highlight.md), [layout](steps/layout.md) |
| Checks & links | [check-markdown](steps/check-markdown.md), [check-code](steps/check-code.md), [links](steps/links.md), [check-links](steps/check-links.md) |
| Site outputs | [redirects](steps/redirects.md), [minisearch](steps/minisearch.md), [sitemap](steps/sitemap.md), [write](steps/write.md) |
