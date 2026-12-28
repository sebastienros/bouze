---
title: Syntax highlighting
description: Highlight code blocks at build time with bundled TextMate grammars, multi-theme CSS variables, WCAG contrast adjustment, line/inline markers, diffs, and collapsed sections.
---

Bouze ships a pure-Blood TextMate syntax highlighting engine (`highlighting/`) with bundled `tm-grammars` (plus Blood's `source.blood`) and `tm-themes` VS Code themes — zero Node.js, Shiki, or external binaries required.

## Enabling syntax highlighting

Add [`uses: highlight`](../reference/steps/highlight.md) after `markdown` (and after `check-code`, if used) and include the generated stylesheet in your base layout:

```yaml title="bouze.yml"
steps:
  markdown:
    needs: render
    uses: markdown
  highlight:
    needs: markdown
    uses: highlight
    with:
      themes: [github-light, github-dark]
      stylesheet: assets/code.css
  layout:
    needs: highlight
    uses: layout
```

Link `assets/code.css` in `_includes/base.html`:

```html
<link rel="stylesheet" href="/assets/code.css">
```

Every token is emitted once with per-theme CSS custom properties (`--0`, `--1`, ...), so switching between light and dark themes requires only CSS — never duplicating code markup.

## Titles and filename comments

Pass `title="..."` on a fence info string to add a caption header:

```blood title="hello.blood"
pub fn greet(name: str) -> str {
    "Hello, $name!"
}
```

When `title-from-comment` is `true` (the default) and no `title="..."` is given, Bouze automatically promotes a leading filename comment (`// src/app.ts`, `# bouze.yml`, `<!-- index.html -->`, `/* site.css */`) into the caption and removes that comment line.

## Terminal frames and copying

Shell languages (`sh`, `bash`, `zsh`, `fish`, `powershell`, `cmd`, `console`, `nu`, etc.) automatically render with a terminal frame (`code-terminal`) unless the title is a filename or the code begins with `#!`:

```sh
# Install Bouze
curl -fsSL https://github.com/sebastienros/bouze/releases/latest/download/install.sh | sh
bouze --version
```

By default (`copy-terminal-comments: false`), `#` comment lines are stripped from the `data-code` attribute on terminal frames so pasting copied commands into a shell runs cleanly. Force any frame style explicitly with `frame=code`, `frame=terminal`, or `frame=none` (which omits the Copy button).

## Line markers, labels, and inline markers

Highlight whole lines with `{1,3-5}`, `mark={...}`, `ins={...}` (`add=`), and `del={...}` (`rem=`), optionally prefixed with a label (`{"Note":2}`), and highlight inline substrings (`"text"`) or regex matches (`/pattern/`):

```yaml title="bouze.yml" {"Highlight step":4-8} ins={6}
steps:
  markdown:
    needs: render
    uses: markdown
  highlight:
    needs: markdown
    uses: highlight
    with:
      themes: [github-light, github-dark]
```

Bouze automatically boosts token foreground contrast (`min-contrast: 5.5` by default) over both theme backgrounds and marked line backgrounds to keep text WCAG-accessible.

## Diff syntax

Use `diff` with `lang=<language>` (or `useDiffSyntax` on any language fence) to render `+` and `-` lines as `ins` and `del` markers while preserving full TextMate syntax highlighting for the underlying language:

```diff lang=yaml title="bouze.yml"
 steps:
   markdown:
     needs: render
     uses: markdown
-  layout:
-    needs: markdown
+  highlight:
+    needs: markdown
+    uses: highlight
+  layout:
+    needs: highlight
     uses: layout
```

## Line numbers, wrapping, and collapsed sections

- Add `showLineNumbers` (and optional `startLineNumber=10`) on a fence, or enable `line-numbers: true` globally in `with:`.
- Add `wrap` on a fence to enable soft line wrapping (`<pre class="wrap">`).
- Add `collapse={2-4}` to fold boilerplate lines into native `<details class="code-section">` disclosures:

```blood title="example.blood" showLineNumbers collapse={2-4}
pub fn main() {
    let a = 1
    let b = 2
    let c = a + b
    std.sys.Stdio.println("done")
}
```

## Custom grammars, themes, and aliases

Load custom TextMate JSON grammars or VS Code JSON(C) themes from your source directory, or map shorthand fence names with `aliases`:

```yaml title="bouze.yml"
highlight:
  needs: markdown
  uses: highlight
  with:
    themes: [github-light, themes/my-dark.json]
    grammars:
      mylang: syntax/mylang.tmLanguage.json
    aliases:
      conf: ini
    stylesheet: assets/code.css
```

## Related

- [`highlight` step reference](../reference/steps/highlight.md)
- [`check-code` step reference](../reference/steps/check-code.md)
- [Markdown guide](markdown.md)
