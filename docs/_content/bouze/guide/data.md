---
title: Data files
description: Load YAML, JSON, TOML, CSV, TSV, and XML files into site-wide and folder-scoped template data.
liquid: false
---

The [`data`](../reference/steps/data.md) step loads structured data files into template scopes without copying those files to `_site/`. Bouze supports **YAML** (`.yml`, `.yaml`), **JSON** (`.json`), **TOML** (`.toml`), **CSV** (`.csv`), **TSV** (`.tsv`), and **XML** (`.xml`).

## Site data (`_data/`)

Files under `_data/` (configured by `uses: data` with `scope: site`) become top-level template variables named after their relative path without extension:

| File | Variable |
| --- | --- |
| `_data/site.yml` | `site` (layered over `site.url` from `bouze.yml`) |
| `_data/meta.json` | `meta` |
| `_data/team.csv` | `team` (list of row objects keyed by header names) |
| `_data/people.toml` | `people` |
| `_data/docs/releases.yml` | `docs.releases` |

Two files must not define the same key. The build stops if `_data/` contains `docs.yml` and `docs.json`, or `docs.yml` and `docs/releases.yml`.

For example, given `_data/team.csv`:

```text title="_data/team.csv"
name,role
Ada Lovelace,Maintainer
Grace Hopper,Compiler Lead
```

Render it in any page or layout:

```liquid
<ul>
  {% for member in team %}
  <li>{{ member.name }} — {{ member.role }}</li>
  {% endfor %}
</ul>
```

## Folder data (cascading defaults)

Any YAML, JSON, TOML, or XML mapping inside `_content/` (loaded by `uses: data` with `scope: folder`) supplies default metadata for every page in that folder and all nested subfolders.

For example, create `_content/blog/blog.yml`:

```yaml title="_content/blog/blog.yml"
layout: post.html
collection: post
```

Every Markdown post in `_content/blog/` (and `_content/blog/2026/`) automatically inherits `layout: post.html` and joins `collections.post` without repeating those keys in every file's front matter.

## Scope precedence

When multiple scopes define the same key, higher-precedence scopes win:

1. Page front matter (and step-generated keys such as `url`, `page`, `toc`)
2. Folder data — walking from the page's own folder up through parent folders to `/`
3. Site data (`_data/`) and `collect` outputs (`collections`)
4. `site` settings from `bouze.yml` (`site.url`)
5. Layout front matter (innermost layout first)

When `_data/site.yml` defines a `site` mapping, Bouze merges it over `site.url` from `bouze.yml`, so `site.title` comes from `_data/site.yml` while `site.url` still comes from `bouze.yml` unless `_data/site.yml` sets `url` too.

## YAML merge keys

YAML data files and front matter support standard anchors and `<<` merge keys:

```yaml title="_data/plans.yml"
defaults: &defaults
  currency: USD
  billing: monthly

starter:
  <<: *defaults
  price: 0
pro:
  <<: *defaults
  price: 29
```

## Related

- [`data` step reference](../reference/steps/data.md)
- [Template data reference](../reference/template-data.md)
- [Collections guide](collections.md)
