---
title: highlight
description: Highlights fenced code blocks with bundled TextMate grammars and VS Code themes, multi-theme CSS variables, WCAG contrast adjustment, markers, diffs, and collapsed sections.
liquid: false
---

`uses: highlight` tokenizes fenced code blocks in HTML pages using Bouze's pure-Blood TextMate engine (`highlighting/`), bundled `tm-grammars` (plus Blood's `source.blood`), and bundled `tm-themes` VS Code themes — with zero Node.js or external binaries.

Place `highlight` after [markdown](markdown.md) (and after [check-code](check-code.md) if used) and before [layout](layout.md).

| | |
| --- | --- |
| Shape | map (parallel) |
| Default `match` | `**/*.html` |
| Default workflow | no |

## What it does

- Finds Markdown code blocks (`<pre><code class="language-...">` or `<pre data-lang="..."><code>`) while leaving hidden diagram source blocks (`<pre class="mermaid" hidden>`) and custom styled `<pre class="...">` elements untouched.
- Tokenizes each block across **all configured themes simultaneously**, emitting CSS custom properties (`--0:#color;--1:#color` plus font style/weight/decoration variables) on token `<span>` elements so light/dark theme switching works purely in CSS.
- Automatically adjusts token colors to meet WCAG contrast ratio `min-contrast` (default `5.5`) against both the theme background and marked line backgrounds (`mark`, `ins`, `del`).
- Wraps each block in `<figure class="code code-<frame>">` with optional `<figcaption class="code-title">`, line numbers, collapsed `<details class="code-section">` groups, inline markers (`<mark>`, `<ins>`, `<del>`), and a Copy button carrying `data-code="..."`.
- When `stylesheet` is set, emits the complete CSS stylesheet for the configured themes and marker backgrounds.

## Fence meta options

Metadata placed after the language on a fenced code block controls frames, titles, markers, diffs, line numbers, wrapping, and collapsed sections (keys are case-insensitive; the last occurrence wins):

| Option | Meaning |
| --- | --- |
| `title="bouze.yml"` | Sets the block caption (`has-title`). Without an explicit title, a filename comment on one of the first 4 lines (`// src/app.ts`, `# config.yml`, `<!-- index.html -->`, `/* a.css */`) is extracted as the title and removed when `title-from-comment: true`. |
| `frame=auto \| code \| terminal \| none` | Chooses the frame style. `auto` selects `terminal` for shell languages (`bash`, `sh`, `shell`, `zsh`, `fish`, `powershell`, `cmd`, `console`, `nu`, etc.) unless the title is a filename or the code starts with `#!`. `frame=none` omits the Copy button. |
| `{1,3-5}`, `mark={2}`, `ins={3}`, `del={4}` | Highlights whole lines (`add=` aliases `ins=`; `rem=` aliases `del=`). Prefix a range with a label (`{"Note":2-3}`) to set `data-label="..."` on the first line of each contiguous range. |
| `"literal"`, `ins="text"`, `del="text"`, `/regex/` | Inline text or PCRE regex markers rendered as `<mark>`, `<ins>`, or `<del>`. Regexes with capturing groups mark the captured groups. |
| `diff` language, `lang=ts`, `useDiffSyntax` | Strips leading `+`/`-`/` ` diff prefixes and marks lines as `ins`/`del` (unless the block starts with unified diff headers like `--- `, `+++ `, `@@ `). Use ```` ```diff lang=ts ```` or ```` ```ts useDiffSyntax ```` to combine diff markers with language highlighting. |
| `collapse={4-10}` | Wraps line ranges in native `<details class="code-section"><summary>N lines</summary>...</details>` disclosures. |
| `showLineNumbers`, `startLineNumber=10` | Shows line numbers starting at `1` (or `startLineNumber`). Overrides `with.line-numbers`. |
| `wrap` | Adds `class="wrap"` on `<pre>` for soft line wrapping. |

## Options

| Option | Type | Default | Meaning |
| --- | --- | --- | --- |
| `themes` | string or list of strings | `[github-dark, github-light]` | Bundled `tm-themes` names or relative paths to VS Code JSON(C) theme files inside the source directory. First theme is `--0`, second is `--1`, etc. |
| `min-contrast` | number (`>= 0`) | `5.5` | Minimum WCAG contrast ratio enforced for token foreground colors against theme and marker backgrounds. Set to `0` to keep original theme colors unchanged. |
| `grammars` | mapping (`name: path`) | none | Additional TextMate JSON grammar files relative to the source directory. Each grammar file must declare a `scopeName`. |
| `aliases` | mapping (`fence: grammar`) | none | Maps custom fence language names to bundled or custom grammar names. |
| `markers` | mapping (`mark`, `ins`, `del`) | derived from themes | Custom background color per theme for `mark`, `ins`, and `del` lines (must list one color per entry in `themes`). |
| `title-from-comment` | boolean | `true` | Extracts a filename from a leading comment line as the block title and strips that comment line. |
| `copy-terminal-comments` | boolean | `false` | When `false`, strips `#` comment lines from `data-code` on terminal frames so copied shell commands can be pasted cleanly. |
| `line-numbers` | boolean | `false` | Default visibility of line numbers when the fence does not set `showLineNumbers`. |
| `tab-width` | integer (`0`–`16`) | `0` | Expands tab characters to spaces before highlighting (`0` keeps tabs as-is). |
| `stylesheet` | string | none | Output path (for example `assets/code.css`) where the generated theme and marker CSS file is written. |

## Errors

```text
error: option 'themes' of step 'highlight' needs at least one theme
error: step 'highlight': unknown theme 'my-theme'; use a bundled tm-themes name or a path to a theme JSON file
error: step 'highlight': grammar file 'syntax/foo.json' of 'foo' cannot be read
error: step 'highlight': grammar file 'syntax/foo.json' has no scopeName
error: option 'markers' of step 'highlight': 'ins' needs 2 colors (one per theme)
error: option 'tab-width' of step 'highlight' must be 0 to 16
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
  highlight:
    needs: markdown
    uses: highlight
    with:
      themes: [github-light, github-dark]
      min-contrast: 5.5
      stylesheet: assets/code.css
      aliases:
        conf: ini
  layout:
    needs: highlight
    uses: layout
  write:
    needs: layout
    uses: write
```

## Related

- [Syntax highlighting guide](../../guide/syntax-highlighting.md)
- [markdown](markdown.md)
- [check-code](check-code.md)
- [layout](layout.md)
