---
title: check-code
description: Validates JSON, YAML, and TOML fenced code blocks in HTML pages before syntax highlighting.
liquid: false
---

`uses: check-code` validates fenced code blocks inside rendered HTML pages using Bouze's built-in parsers so broken JSON, YAML, or TOML snippets in documentation fail CI automatically.

Place `check-code` after [markdown](markdown.md) (or [headings](headings.md)) and **before** [highlight](highlight.md), which replaces `<pre><code>` blocks with highlighted `<figure>` markup. Files pass through unchanged.

| | |
| --- | --- |
| Shape | map (parallel) |
| Default `match` | `**/*.html` |
| Default workflow | no |

## What it checks

`check-code` scans `<pre><code class="language-...">` blocks in each matched HTML file (ignoring empty blocks) and parses:

| Fence language | Validator |
| --- | --- |
| `json` | Bouze's JSON parser (`parse_json`). |
| `yaml`, `yml` | Blood's `yaml.parse_all` multi-document YAML parser. |
| `toml` | Bouze's TOML parser (`parse_toml`). |

Language names are matched case-insensitively. Fences in other languages pass through unchecked.

A YAML block with `bouze.yml` or `douze.yml` in its info string, as in `title="bouze.yml"`, must also be a correct [workflow file](../configuration.md). An unknown key, step, or option in the block is an error. A name of Douze that has no effect in Bouze is correct.

### Skipping intentionally invalid samples

Add the skip keyword (`nocheck` by default, or `no-check` / `invalid`) to a code fence's info string to skip validation for that block:

````markdown
```yaml nocheck
title: [intentionally unclosed
```
````

## Options

| Option | Type | Default | Meaning |
| --- | --- | --- | --- |
| `skip` | string | `nocheck` | Meta keyword in `data-meta` that skips validation for a fence (`no-check` and `invalid` are always skipped too). |
| `errors` | `fail` or `warn` | `fail` | Set to `warn` to print `warn: ...` to `stderr` instead of failing the build. |
| `ignore` | glob or list of globs | none | Output paths excluded from code validation (for example `["legacy/**"]`). |

## Errors

```text
error: check-code: /guide/config/index.html: invalid yaml fence
error: check-code: /guide/data/index.html: invalid json fence
error: check-code: /guide/frontmatter/index.html: invalid toml fence
error: check-code: /guide/search/index.html: invalid workflow fence: unknown option 'skpi' for step 'search'; did you mean 'skip'?
```

## Example

```yaml title="bouze.yml"
steps:
  pages:
    inputs: "_content/**"
    uses: frontmatter
  markdown:
    needs: pages
    uses: markdown
  check-code:
    needs: markdown
    uses: check-code
    with:
      skip: nocheck
      ignore: ["examples/broken/**"]
  highlight:
    needs: check-code
    uses: highlight
  layout:
    needs: highlight
    uses: layout
  write:
    needs: layout
    uses: write
```

## Related

- [check-markdown](check-markdown.md)
- [highlight](highlight.md)
- [check-links](check-links.md)
- [Markdown guide](../../guide/markdown.md)
