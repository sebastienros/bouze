---
title: Configuration (bouze.yml)
description: Full schema of bouze.yml — site, markdown, and steps sections, glob syntax, the default workflow, and validation errors.
liquid: false
---

`bouze.yml` at the root of the source directory (falling back to `douze.yml` if `bouze.yml` is absent, or the path passed to `-w` / `--workflow`) configures a Bouze build. It is a YAML mapping with the optional top-level keys `site`, `markdown`, and `steps`. An unknown name in the file stops the build, see [validation errors](#validation-errors).

A site without `bouze.yml`, an empty file, or a file without `steps:` builds with the [default workflow](#default-workflow). With `steps: {}`, the build has no steps and writes no files.

```yaml title="bouze.yml"
site:
  content: _content
  data: _data
  includes: _includes
  output: _site
  url: https://example.com

markdown:
  extensions: [pipetables, footnotes, tasklists, autolinks, alerts, customcontainers]
  mermaid: true
  graphviz: true
  charts: true

steps:
  site-data:
    inputs: "_data/**/*.{yml,yaml,json}"
    uses: data
    with:
      scope: site
  pages:
    inputs: ["_content/**", "!_content/**/*.{yml,yaml,json}"]
    needs: site-data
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
  layout:
    needs: markdown
    uses: layout
  write:
    needs: layout
    uses: write
```

## `site`

Configures site directories and settings exposed under `site` in templates.

| Key | Type | Default | Meaning |
| --- | --- | --- | --- |
| `content` | folder | `_content` | Folder containing pages, folder data files, and static assets. |
| `data` | folder | `_data` | Folder containing site-wide data files. |
| `includes` | folder | `_includes` | Folder containing layouts and Liquid partials (`{% include %}` / `{% render %}`). |
| `output` | folder | `_site` | Output directory, relative to the source directory (or absolute). Overridden by `-o` / `--output`. |
| `url` | string | none | Site origin or base URL (for example `https://example.com` or `https://user.github.io/project`). Exposed as `site.url`, used by `absolute_url`, `feed`, `sitemap`, `redirects`, and `links` (`base-path: true`). Enables the `sitemap` step in the default workflow. |
| `sitemap` | boolean | `true` | Set to `false` to omit the `sitemap` step from the default workflow even when `site.url` is set. |
| `parallelism` | positive integer | CPU count | Maximum number of worker threads. Overridden by `-p` / `--parallelism`. |
| `shortcodes` | folder | `<includes>/shortcodes` | Folder containing file-based Liquid [shortcodes](liquid.md#shortcodes) (`*.liquid` and `*.html`). |

When site data also defines a `site` mapping (for example `_data/site.yml`), its keys are layered over `site.url` from `bouze.yml`, so templates can read `site.title` from `_data/site.yml` and `site.url` from `bouze.yml`.

```yaml title="bouze.yml"
site:
  content: content
  data: data
  includes: templates
  output: public
  url: https://example.com
  sitemap: true
  parallelism: 4
```

## `markdown`

Configures Markdown rendering for the [markdown](steps/markdown.md) step.

```yaml title="bouze.yml"
markdown:
  extensions: [pipetables, footnotes, tasklists, autolinks, alerts, customcontainers]
  aside:
    tag: aside
    class: aside
    kinds: [note, tip, caution, danger]
    titles:
      note: Note
      tip: Tip
  code:
    class-prefix: language-
  tabs:
    output: assets/tabs
  math:
    output: assets/math
  mermaid: true
  graphviz: true
  charts: true
```

| Key | Type | Default | Meaning |
| --- | --- | --- | --- |
| `extensions` | string or list | all | Names of Markdown extensions: `pipetables`, `gfm-pipetables`, `footnotes`, `tasklists`, `strikethrough`, `autolinks`, `alerts`, and `customcontainers`. Bouze always uses all of them, also if the list has only some of the names. |
| `aside` | mapping | see [below](#markdownaside) | HTML tag, CSS class, allowed kinds, and default titles for `:::note` containers and `> [!NOTE]` alerts. |
| `code.class-prefix` | string | `language-` | Prefix added to the language class on `<code>` inside fenced code blocks (for example `language-yaml`). |
| `tabs` | boolean or mapping | disabled | Enables emitted `tabs.css` and `tabs.js` for `::::tabs` / `:::tab` containers; see [below](#markdowntabs). |
| `math` | boolean or mapping | disabled | Enables inline `$...$`, display `$$...$$`, and `math` fence LaTeX-to-MathML rendering; see [below](#markdownmath). |
| `mermaid` | boolean | `false` | Renders `mermaid` fenced code blocks to inline SVG diagrams. |
| `graphviz` | boolean | `false` | Renders `dot` and `graphviz` fenced code blocks to inline SVG diagrams. |
| `charts` | boolean | `false` | Renders `chart` YAML fenced code blocks to inline SVG charts. |

### `markdown.aside`

| Key | Type | Default | Meaning |
| --- | --- | --- | --- |
| `tag` | string | `aside` | Wrapper HTML element name. |
| `class` | string | `aside` | Base CSS class (`<class>--<kind>`, `<class>__title`, `<class>__content`). |
| `kinds` | list of strings | `[note, tip, caution, danger, warning, important]` when empty | Container names recognized as asides (case-insensitive). |
| `titles` | mapping | capitalized kind name | Default heading text per kind (for example `{ caution: "Watch out" }`). |

GitHub alert blockquotes map `> [!IMPORTANT]` to `note` and `> [!WARNING]` to `caution`.

### `markdown.tabs`

| Key | Type | Default | Meaning |
| --- | --- | --- | --- |
| `output` | folder | none (assets not emitted if empty) | Output folder where `tabs.css` and `tabs.js` are emitted when at least one page contains tabs (for example `assets/tabs`). |
| `url` | string | `output`, else `/assets/tabs/` | URL prefix written into the `<link>` and `<script>` tags injected before the first tab group on a page. |

### `markdown.math`

| Key | Type | Default | Meaning |
| --- | --- | --- | --- |
| `output` | folder | none (assets not emitted if empty) | Output folder where `math.0257f140.css`, `stix-two-math.03f1adf3.woff2`, and `stix-two-math.LICENSE.txt` are emitted when at least one page contains math. |

Setting `math: true` enables MathML rendering (referencing `/assets/math/math.0257f140.css`); providing a mapping such as `math: { output: assets/math }` both enables rendering and emits the stylesheet and font files into that output folder.

## `steps`

`steps` maps step names to step definitions. Bouze topologically sorts all steps into a directed acyclic graph (DAG) before executing them.

Step names must start with a lowercase ASCII letter (`a`–`z`), contain only lowercase letters, digits (`0`–`9`), and hyphens (`-`), and be at most 64 characters long.

| Field | Type | Default | Meaning |
| --- | --- | --- | --- |
| `uses` | string | required | Built-in step ID (see [Built-in steps](steps/index.md)). |
| `inputs` | string or list of strings | none | Glob patterns (relative to the source directory) read from disk into this step. |
| `needs` | string or list of strings | none | Upstream step names whose output files and published scopes enter this step. Earlier entries take higher precedence when merging scopes. |
| `match` | string or list of strings | step default | Glob patterns selecting which incoming virtual files the step transforms. Unmatched files pass through unchanged. |
| `with` | mapping | `{}` | Step-specific options documented on each step's reference page. |
| `enabled` | `true` or `false` | `true` | Set to `false` to remove the step from the build. A step that needs a removed step gets the `needs` of that step. The Liquid expressions of Douze are not supported and stop the build. |

`match` is evaluated against each file's **current virtual path**. After [permalink](steps/permalink.md) runs, `/_content/guide/intro.md` becomes `/guide/intro/index.md`; after [markdown](steps/markdown.md) runs, it becomes `/guide/intro/index.html`.

### Globs

Globs match virtual paths (a leading `/` is optional) and are case-sensitive:

| Syntax | Matches |
| --- | --- |
| `*` | Any characters within a single path segment (not `/`). |
| `**` | Any characters across zero or more path segments. |
| `?` | Any single character except `/`. |
| `{a,b}` | Comma-separated alternatives (nestable). |
| `[a-z]`, `[abc]` | A single character in the class. |
| `[!a-z]` | A single character outside the class. |
| `!pattern` | Negation/exclusion rule in a pattern list. |

For example, `["_content/**", "!_content/**/*.{yml,yaml,json}"]` selects every file under `_content/` except YAML and JSON data files.

## Default workflow

When a site has no `bouze.yml` (or omits `steps:`), Bouze infers the following workflow (using `site.content`, `site.data`, `site.url`, and `site.sitemap`):

```yaml title="bouze.yml"
steps:
  site-data:
    inputs: "_data/**/*.{yml,yaml,json,xml,toml,csv,tsv}"
    uses: data
    with:
      scope: site
  folder-data:
    inputs: "_content/**/*.{yml,yaml,json,xml,toml}"
    uses: data
    with:
      scope: folder
      root: _content
  pages:
    inputs: ["_content/**", "!_content/**/*.{yml,yaml,json,xml,toml}"]
    needs: [site-data, folder-data]
    uses: frontmatter
  permalink:
    needs: pages
    uses: permalink
    with:
      root: _content
  collections:
    needs: permalink
    uses: collect
  paginate:
    needs: [permalink, collections]
    uses: paginate
  render:
    needs: paginate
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

- When `site.data` is `/`, `site-data` is omitted and `pages` depends only on `folder-data`.
- When `site.url` is set and `site.sitemap` is not `false`, a `sitemap` step (`needs: layout`, `uses: sitemap`) is added and `write` depends on `[layout, sitemap]`.

Run `bouze --print-workflow` to print the exact resolved workflow YAML for your site.

## Validation errors

Bouze validates the workflow before reading site files and exits with code `1` on invalid configuration. Each message starts with the path of the workflow file:

```text
error: ./bouze.yml: unknown option 'skpi' for step 'search'; did you mean 'skip'?
```

The message about an unknown name gives the nearest correct name. If no name is near, it gives all names that have an effect.

| Error | Cause |
| --- | --- |
| `workflow file must be a YAML mapping` | The root of `bouze.yml` is a list or scalar. |
| `unknown top-level key '<key>'` | The file has a top-level key that is not `site`, `markdown`, `steps`, or `vars`. |
| `unknown key '<key>' in 'site'` | Unrecognized key under `site:` (also checked for `markdown:`, `markdown.aside:`, `markdown.tabs:`, `markdown.math:`, and `markdown.code:`). |
| `unknown Markdown extension '<name>' in 'markdown'` | `extensions` has a name that is not a Markdown extension. |
| `'mermaid' must be true or false` | Non-boolean value for `mermaid`, `graphviz`, or `charts`. |
| `invalid step name '<name>'` | Step name does not match `[a-z][a-z0-9-]*` or exceeds 64 characters. |
| `duplicate step name '<name>'` | Two steps share the same name. |
| `step '<name>' must specify 'uses' or 'run'` | Step definition omits `uses`. |
| `unknown built-in step '<uses>'` | Unrecognized step ID in `uses:`. |
| `unknown field '<field>' in step '<name>'` | Unrecognized field inside a step mapping. |
| `field '<field>' in step '<name>' is only valid with 'run'` | A step with `uses` has a field that describes a command: `tool`, `mode`, `outputs`, `sources`, `version`, `env`, `cwd`, `timeout`, `stderr`, or `shell`. |
| `unknown option '<option>' for step '<name>'` | The step in `uses` does not have this option in `with`. |
| `'enabled' of step '<name>' must be true or false; expressions are not supported` | `enabled` has another value, for example `"vars.og"` or `"false"` in quotation marks. |
| `step '<name>' needs unknown step '<dep>'` | A `needs` entry references a step name that is not defined. |
| `step '<name>' cannot depend on itself` | Self-dependency in `needs`. |
| `step '<name>' has no 'needs' and no 'inputs', so nothing enters it` | Step definition omits `needs` and `inputs`. This error can also occur if a step in its `needs` is disabled. |
| `workflow contains a dependency cycle` | Cyclic `needs` edges among steps. |

Bouze removes disabled steps before it checks the names in `uses`, `with`, and `needs`.

### Settings of Douze

Douze can build a site with the same file. Bouze knows the settings and the Markdown extensions of Douze, and the options of each step that both programs have. A name that has no effect in Bouze gives a warning, and the build continues:

```text
warn: ./bouze.yml: key 'theme' in 'site' is not supported and has no effect
```

There is no warning for an empty value, for a value that asks for what Bouze always does, such as `links: true` in `markdown`, and for a step with `enabled: false`. `--quiet` hides the warnings.

### No `write` step

If no step uses `write`, the build prints a warning: `no 'write' step: nothing will be written to the output folder`. `--quiet` hides the warning.
