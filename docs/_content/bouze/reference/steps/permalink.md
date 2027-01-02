---
title: permalink
description: Computes clean output paths, evaluates custom permalink Liquid templates, strips root prefixes, and sets url on every file.
liquid: false
---

`uses: permalink` computes each file's output path, strips `root` from the beginning of the path, sets `url` in file metadata, and drops files with `permalink: false`.

| | |
| --- | --- |
| Shape | map (parallel) |
| Default `match` | every file (`**`) |
| Default workflow | yes, as `permalink` (with `root` set to `site.content`) |

## What it does

### Default output paths

When a file has no explicit `permalink`:

| Source path (under `root`) | Virtual path after `permalink` | `url` |
| --- | --- | --- |
| `index.html`, `index.md` | `/index.html`, `/index.md` | `/index.html` |
| `guide/README.md`, `guide/readme.md` | `/guide/index.md` | `/guide/index.html` |
| `about.html` | `/about/index.html` | `/about/index.html` |
| `guide/install.md` | `/guide/install/index.md` | `/guide/install/index.html` |
| `feed.xml.liquid` | `/feed.xml` | `/feed.xml` |
| `feed.liquid` | `/feed.liquid` | `/feed.liquid` |
| `assets/logo.png` | `/assets/logo.png` | `/assets/logo.png` |

- Markdown pages keep their `.md` virtual extension until [markdown](markdown.md) converts them to `.html`, so intermediate steps (`liquid`, `check-markdown`, `markdown`) still match `**/*.md`. Their `url` metadata is already the `.html` path.
- Files named `index` or `README` (case-insensitive) become `index.md` / `index.html` in their directory instead of creating a nested `README/` directory.
- Double-extension `.liquid` templates (such as `feed.xml.liquid` or `search.json.liquid`) strip the trailing `.liquid`.

### Custom `permalink` values

`permalink` resolves through layered scopes (front matter, folder data, site data) and supports Liquid expressions:

| `permalink` value | Output path |
| --- | --- |
| `/404.html` | `/404.html` |
| `/guide/start` (no extension) | `/guide/start/index.html` (kept as `.md` until `markdown` runs) |
| `/docs/v1.2/` (ends with `/`) | `/docs/v1.2/index.html` (kept as `.md` until `markdown` runs) |
| `/blog/{{ date \| date: '%Y' }}/{{ title \| slug }}/` | `/blog/2026/hello-world/index.html` |
| `/feed.xml` | `/feed.xml` (a `.md` file with a non-HTML permalink keeps that extension and skips `markdown`) |
| `false` | File is dropped and not written to output |
| empty | Uses the default path |

### Paginated files

When a file defines a `pagination:` mapping with `data` and either `size` or `by`, `permalink` assigns the file's default path and defers evaluating any custom `permalink` template until [paginate](paginate.md) expands each page with its `pagination` variables.

## Options

| Option | Type | Default | Meaning |
| --- | --- | --- | --- |
| `root` | folder | `site.content` (default `_content`) | Directory prefix stripped from the start of output paths (`/_content/guide/intro.md` → `/guide/intro/index.md`). Paths outside `root` remain unchanged. |

## Example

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
  render:
    needs: permalink
    uses: liquid
  markdown:
    needs: render
    uses: markdown
  write:
    needs: markdown
    uses: write
```

## Related

- [Routing and permalinks guide](../../guide/routing.md)
- [Customize output paths recipe](../../recipes/output-paths.md)
- [paginate](paginate.md)
- [redirects](redirects.md)
- [Template data: `url`](../template-data.md#url)
