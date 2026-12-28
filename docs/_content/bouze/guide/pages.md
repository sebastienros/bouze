---
title: Pages & front matter
description: Author Markdown and HTML pages with YAML or TOML front matter, drafts, scheduled dates, required keys, and per-page toggles.
liquid: false
---

Pages live in `_content/` (or your configured `site.content` directory). Any `.md`, `.html`, or `.liquid` file can begin with optional front matter parsed by [`uses: frontmatter`](../reference/steps/frontmatter.md).

## YAML and TOML front matter

Bouze accepts both YAML (`---`) and TOML (`+++`) front matter blocks at the start of a file:

::::tabs[FrontMatter]
:::tab[YAML]
```markdown
---
title: Getting started
description: Install Bouze and build your first site.
date: 2026-04-15
tags: [guide, install]
layout: doc.html
---

Your page content starts here.
```
:::
:::tab[TOML]
```markdown
+++
title = "Getting started"
description = "Install Bouze and build your first site."
date = 2026-04-15
tags = ["guide", "install"]
layout = "doc.html"
+++

Your page content starts here.
```
:::
::::

Front matter keys can be anything your layouts or templates read. Nested mappings (such as `page:` or custom metadata objects) are preserved and accessible with dot notation (`{{ author.name }}`).

## Drafts and future-dated pages

Keep works-in-progress or scheduled posts in your repository without publishing them prematurely:

```yaml
---
title: Upcoming release notes
draft: true
---
```

```yaml
---
title: Next month's announcement
date: 2027-01-15
---
```

- **`draft: true`** drops the page during `bouze build` unless `--drafts` is passed. `bouze serve` includes drafts by default (use `--no-drafts` to preview production output).
- **Future `date:`** drops the page whenever its front matter `date` is later than the build clock (`--date` or current time), unless `--drafts` is active or the page sets `future: true`.
- **Folder-level drafts:** setting `draft: true` in a folder data file marks the whole folder as draft; an individual page can opt back in with `draft: false`.

## Requiring keys across all pages

Add `require:` to your `frontmatter` step so pages missing essential metadata fail the build immediately:

```yaml title="bouze.yml"
steps:
  pages:
    inputs: ["_content/**", "!_content/**/*.{yml,yaml,json}"]
    needs: [site-data, folder-data]
    uses: frontmatter
    with:
      require: [title, description]
```

`require` resolves through all scopes, so a default defined in folder data or site data satisfies the check.

## Per-page step opt-outs

Several steps check boolean flags in page or folder metadata:

| Front matter key | Effect |
| --- | --- |
| `permalink: false` | Drops the file during [`permalink`](../reference/steps/permalink.md) (nothing is written). |
| `liquid: false` | Skips [`liquid`](../reference/steps/liquid.md) template evaluation for the page. Useful on pages documenting Liquid syntax. |
| `markdown: false` | Skips [`markdown`](../reference/steps/markdown.md) conversion and keeps the `.md` output file as plain Markdown. |
| `search: false` | Excludes the page from the [`minisearch`](../reference/steps/minisearch.md) index. |
| `sitemap: false` or `noindex: true` | Excludes the page from [`sitemap`](../reference/steps/sitemap.md). |

## Related

- [`frontmatter` step reference](../reference/steps/frontmatter.md)
- [Routing & permalinks](routing.md)
- [Data files](data.md)
- [Template data reference](../reference/template-data.md)
