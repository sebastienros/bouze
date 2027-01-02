---
title: liquid
description: Renders matching text files as Liquid templates with content-type output encoding and Markdown code fence protection.
liquid: false
---

`uses: liquid` evaluates Liquid templates in matching text files using Bouze's embedded Liquid engine (`pkg/liquid`) and layered `ScopeSet` metadata.

| | |
| --- | --- |
| Shape | map (parallel) |
| Default `match` | `**/*.html`, `**/*.md`, `**/*.json`, `**/*.liquid`, `**/*.xml`, `**/*.txt`, and [template files](#template-files) such as `main.css.liquid` |
| Default workflow | yes, as `render` (after `paginate`, before `markdown`) |

## What it does

For each matching non-binary file:

1. **Fast path** — files with no Liquid delimiters (`{{` or `{%`) are skipped without parsing.
2. **Per-page opt-out** — files where `liquid` resolves to `false` (in front matter, folder data, or site data) pass through untouched.
3. **Markdown fence protection** — for Markdown files (`text/markdown`), fenced code blocks (` ``` ` and `~~~`) are automatically protected before Liquid parsing and restored afterwards, so documentation pages can show Liquid examples inside fences without wrapping them in `{% raw %}`. Inline code outside fences is not protected; use `{% raw %}...{% endraw %}` or `liquid: false` when needed.
4. **Output encoding** — output expressions (`{{ ... }}`) are encoded according to `with.encode` (`auto` selects HTML, XML, JSON, or none from the file's content type). Use `| raw` to emit trusted HTML or XML unescaped.
5. **Captured variables** — any variables assigned via `{% capture name %}...{% endcapture %}` are written back to the file's own metadata so outer layouts rendered later by [layout](layout.md) can read them.

File paths and other metadata are preserved unchanged.

### Template files

A source file whose name ends with `.liquid` is a template for a text file of any type. Bouze renders `assets/main.css.liquid` and writes `assets/main.css`. To keep the Liquid code in the output, set `liquid: false` in the front matter.

Bouze copies `assets/main.css` without a change, because CSS and JavaScript can contain `{{`.

If the step has a `match`, it renders only the files of `match`. The names of the source files then have no effect. Use the path that the file has when the step runs. In the default workflow, this is the path after [permalink](permalink.md): `assets/main.css`.

## Options

| Option | Type | Default | Meaning |
| --- | --- | --- | --- |
| `encode` | `auto`, `html`, `xml`, `json`, or `none` | `auto` | Output encoder for `{{ ... }}` expressions. `auto` selects an encoder from the file's extension (`.html`/`.md`/`.liquid` → HTML, `.xml`/`.svg` → XML, `.json` → JSON string, others → none). |
| `protect` | `fences` or `none` | `fences` | Set to `none` to evaluate Liquid inside Markdown fenced code blocks as well. |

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
  collections:
    needs: permalink
    uses: collect
  render:
    needs: [permalink, collections]
    uses: liquid
    with:
      encode: auto
  markdown:
    needs: render
    uses: markdown
  write:
    needs: markdown
    uses: write
```

## Related

- [Liquid templates guide](../../guide/liquid.md)
- [Liquid filters and tags reference](../liquid.md)
- [Template data](../template-data.md)
- [layout](layout.md)
- [markdown](markdown.md)
