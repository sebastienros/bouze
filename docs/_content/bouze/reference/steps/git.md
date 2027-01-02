---
title: git
description: Populates page.updated, page.created, page.commit, page.uncommitted, and page.authors from Git history.
liquid: false
---

`uses: git` inspects the Git repository containing the source directory and attaches commit timestamps, commit hash, dirty status, and contributor counts to each matching page.

| | |
| --- | --- |
| Shape | map |
| Default `match` | `**/*.{md,html,liquid}` |
| Default workflow | no |

Place `git` right after [frontmatter](frontmatter.md) and before [collect](collect.md) so collections and [sitemap](sitemap.md) can read `page.updated` and `page.authors`.

## What it sets

| Variable | Value |
| --- | --- |
| `page.updated` | Author date of the file's newest commit (UTC). If the file has uncommitted changes or is untracked, falls back to the file's modification time (or build clock). |
| `page.created` | Author date of the file's earliest commit (UTC), or the file's modification time if untracked. |
| `page.commit` | Full 40-character commit hash of the newest commit (absent if untracked). |
| `page.uncommitted` | `true` if the file is modified, staged, or untracked in `git status`, or if the site is outside a Git repository; `false` otherwise. |
| `page.authors` | List of `{ name, commits }` sorted by `commits` descending, then `name` ascending, filtered by `ignore-authors`. |

```liquid
{% if page.uncommitted %}
  Not committed
{% else %}
  Last updated on
  <time datetime="{{ page.updated | date_to_xmlschema }}">
    {{ page.updated | date: "%B %-d, %Y" }}
  </time>
{% endif %}
```

## How it runs

Bouze queries the repository once per build using `git rev-parse`, `git status --porcelain -uall`, and a single `git log` invocation scoped to the source folder (`--no-renames`), rather than spawning a Git process per page.

If `git` is unavailable or the source directory is not inside a Git repository, every matched page gracefully receives `page.uncommitted: true`, empty `page.authors`, and its file modification time for `page.updated` / `page.created`.

## Options

| Option | Type | Default | Meaning |
| --- | --- | --- | --- |
| `ignore-authors` | string or list of strings | `["*[bot]"]` | Names or email addresses to leave out of `page.authors`, in uppercase or lowercase. `*` matches any text. All other characters, such as `[` and `?`, match only themselves. `[]` keeps all authors. |
| `date` | `created` or `updated` | none | Copies `page.created` or `page.updated` into `page.date` (affecting default collection sort order when front matter has no `date`). |

## Continuous integration

CI platforms typically perform shallow clones (`fetch-depth: 1`), which makes every page report the latest commit's date. Fetch full Git history in CI:

```yaml
- uses: actions/checkout@v7
  with:
    fetch-depth: 0
```

## Example

```yaml title="bouze.yml"
steps:
  pages:
    inputs: "_content/**"
    uses: frontmatter
  git:
    needs: pages
    uses: git
    with:
      ignore-authors: ["*[bot]", "*@anthropic.com"]
  permalink:
    needs: git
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

## Related

- [Show last update and authors recipe](../../recipes/modified-time.md)
- [frontmatter](frontmatter.md)
- [sitemap](sitemap.md)
- [Template data: `page`](../template-data.md#page)
