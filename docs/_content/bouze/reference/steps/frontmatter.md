---
title: frontmatter
description: Parses YAML or TOML front matter into file metadata, sets page.date, enforces required keys, and filters drafts and future-dated pages.
liquid: false
---

`uses: frontmatter` extracts YAML (`---`) or TOML (`+++`) front matter from the top of text files into file metadata, strips the front matter block from the body, sets `page.date` from the source file's modification time, drops draft and future-dated pages unless `--drafts` is enabled, and optionally checks required keys.

| | |
| --- | --- |
| Shape | map (parallel) |
| Default `match` | `**/*.{md,html,liquid}` |
| Default workflow | yes, as `pages` |

## What it does

For each matching non-binary file:

1. **Sets `page.date`** — records the source file's last modification time (UTC) in `page.date` when available.
2. **Parses front matter** — reads a leading YAML mapping delimited by `---` lines or a TOML table delimited by `+++` lines (stripping a UTF-8 BOM if present) and merges its keys into the file's own metadata (nested objects such as `page:` merge into existing objects). Files without front matter keep their content unchanged.
3. **Filters drafts and future posts** — drops the file (so downstream steps never see it) unless `--drafts` is set (default for `bouze serve`) when:
   - `draft` resolves to `true` (from front matter, folder data, or site data — a page can override folder `draft: true` with `draft: false`), or
   - the page's own front matter `date` is later than the build clock (`--date` or current time) and `future` does not resolve to `true`.
4. **Enforces `require`** — checks every key listed in `with.require` through layered scopes (front matter → folder data → site data). A missing or `null` value fails the build.

```markdown
---
title: Getting started
date: 2026-04-15
tags: [guide]
---

# Getting started
```

```markdown
+++
title = "Getting started"
date = 2026-04-15
tags = ["guide"]
+++

# Getting started
```

Binary files and unmatched files pass through unchanged.

## Options

| Option | Type | Default | Meaning |
| --- | --- | --- | --- |
| `require` | string or list of strings | none | Keys that must resolve to a non-null value for every matched file (checked across front matter, folder data, and site data). |

## Errors

```text
error: frontmatter: /_content/guide/intro.md: required key 'title' is missing
error: frontmatter: /_content/bad.md: yaml(2,1): ...
```

## Example

```yaml title="bouze.yml"
steps:
  pages:
    inputs: ["_content/**", "!_content/**/*.{yml,yaml,json}"]
    uses: frontmatter
    with:
      require: [title, description]
  permalink:
    needs: pages
    uses: permalink
    with:
      root: _content
  markdown:
    needs: permalink
    uses: markdown
  write:
    needs: markdown
    uses: write
```

## Related

- [Pages guide](../../guide/pages.md)
- [CLI reference: `--drafts`, `--no-drafts`, `--date`](../cli.md#build-date-and-drafts)
- [git](git.md)
- [Template data](../template-data.md)
