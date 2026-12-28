---
title: How-to recipes
description: Focused, copy-pasteable recipes for common Bouze site features — feeds, sitemaps, redirects, search, reading time, Git metadata, and custom URLs.
---

Short, practical recipes for adding common capabilities to any Bouze site using built-in workflow steps and Liquid filters.

## Recipes

| Recipe | What it builds |
| --- | --- |
| [Add RSS, Atom, and JSON feeds](rss.md) | Generate RSS 2.0, Atom 1.0, and JSON Feed 1.1 files from any collection. |
| [Add a sitemap and `robots.txt`](sitemap.md) | Emit `sitemap.xml` with `<lastmod>` timestamps and `/robots.txt`. |
| [Redirect old URLs](redirects.md) | Preserve legacy URLs, folder prefixes, and split-page `#fragments` with `_data/redirects.yml`. |
| [Add client-side search](search.md) | Index pages by heading with `uses: minisearch` and wire a themed search dialog. |
| [Show reading time](reading-time.md) | Display estimated reading times on posts and blog index cards. |
| [Show last update and authors](modified-time.md) | Display Git commit dates and contributor links with `uses: git` and `_data/people.yml`. |
| [Customize output paths](output-paths.md) | Shape URLs by date, slug, section, or flat filename with `permalink` templates. |
| [Deploy to GitHub Pages](../guide/github-pages.md) | Build and publish automatically with GitHub Actions. |
