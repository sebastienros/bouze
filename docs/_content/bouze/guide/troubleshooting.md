---
title: Troubleshooting
description: Common Bouze build errors, workflow validation mistakes, Liquid escaping gotchas, Git history warnings, and how to fix them.
liquid: false
---

When a build fails, Bouze prints the error to `stderr` prefixed with `error: ` and exits with code `1`. This page covers the most common issues and their fixes.

## Workflow and `bouze.yml` errors

### `workflow contains a dependency cycle`

Two or more steps depend on each other via `needs:`. Run through each step's `needs:` list and ensure edges flow strictly forward (for example `pages` → `permalink` → `collections` → `render` → `markdown` → `layout` → `write`).

### `step '<name>' needs unknown step '<dep>'`

A step references a name in `needs:` that does not match any key under `steps:`. Remember that `needs:` takes the **step name** (the key under `steps:`), not the `uses:` built-in step ID (for example `needs: pages`, not `needs: frontmatter`).

### A page doesn't see `collections` or site data

[`data`](../reference/steps/data.md) and [`collect`](../reference/steps/collect.md) publish scopes without emitting files. Make sure your downstream step lists **both** the page-carrying step and the scope-publishing step in `needs:`, for example:

```yaml title="bouze.yml"
render:
  needs: [permalink, collections]
  uses: liquid
```

### `sitemap`, `search`, or `redirects` files are missing from `_site/`

`sitemap`, `minisearch`, and `redirects` emit only their own generated files. Make sure `write` lists them in `needs:`:

```yaml title="bouze.yml"
write:
  needs: [links, search, sitemap, redirects]
  uses: write
```

## Front matter and data errors

### `frontmatter: <path>: required key 'title' is missing`

Your `frontmatter` step has `require: [title]`, and the named file has no `title` in its front matter, folder data, or site data. Add `title:` to the page (or exclude non-page files from `pages.inputs` or `match`).

### `folder data file '<path>' must contain a mapping`

Every non-empty data file consumed by `uses: data` with `scope: folder` must have a YAML/JSON/TOML object at its root (not a list). Put list-shaped data files (such as `.csv` or `_data/redirects.yml`) in `_data/` with `scope: site` instead, or exclude them from `folder-data.inputs`.

### Draft or future post is missing from `bouze build`

Pages with `draft: true` or a `date:` later than the build clock are dropped during `bouze build` unless you pass `--drafts` (or set `future: true` for future-dated pages). `bouze serve` includes drafts by default.

## Liquid template errors

### HTML is escaped as `&lt;p&gt;...&lt;/p&gt;`

Bouze HTML-encodes `{{ ... }}` expressions in HTML files by default. Pass trusted HTML variables through `| raw`:

```liquid
{{ content | raw }}
{{ toc | toc: class: "toc" | raw }}
```

### Inline `{{ ... }}` in Markdown prose causes a Liquid error

`uses: liquid` protects Markdown **fenced code blocks** (` ``` ` / `~~~`) automatically, but not inline backtick spans in prose. Either wrap inline Liquid examples in `{% raw %}...{% endraw %}`, or add `liquid: false` to the page's front matter if the page needs no Liquid evaluation at all.

## Markdown and code-check errors

### `check-markdown: <path>: unclosed code fence starting at line N`

A fenced code block (` ``` ` or `~~~`) was opened without a matching closing fence. If you need to show a Markdown code block inside a code block, use four backticks (```` ````markdown ````) for the outer fence.

### `check-code: <path>: invalid yaml/json/toml fence`

[`check-code`](../reference/steps/check-code.md) parses every `yaml`/`yml`, `json`, and `toml` fence in HTML pages. Fix the syntax error in the snippet, or add `nocheck` after the language name (` ```yaml nocheck `) if the example is intentionally incomplete or pseudocode.

## Link checking and redirects

### `check-links: broken link '...'` or `broken anchor '#...'`

- Verify the target file is actually emitted by the build (for example, check that `redirects` or `search` is in `check-links`'s `needs:` if pages link to them).
- Verify [`headings`](../reference/steps/headings.md) runs before `links` if you link to heading `#fragments`.
- For relative `.md` links, make sure [`collect`](../reference/steps/collect.md) ran upstream of `markdown` so relative links are rewritten to their output URLs.

## Sitemap, feeds, and Git

### `step 'sitemap' needs 'site.url'` / `a feed needs absolute urls`

Add `site.url` to `bouze.yml` (or `url` to `_data/site.yml`):

```yaml title="bouze.yml"
site:
  url: https://example.com
```

### All pages show the same `page.updated` date in CI

CI runners default to shallow Git checkouts (`fetch-depth: 1`), so Git only sees the latest commit. Set `fetch-depth: 0` on `actions/checkout` so [`uses: git`](../reference/steps/git.md) reads full commit history.

## Related

- [CLI reference](../reference/cli.md)
- [Configuration (`bouze.yml`)](../reference/configuration.md)
- [Built-in steps reference](../reference/steps/index.md)
