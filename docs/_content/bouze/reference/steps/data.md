---
title: data
description: Parses YAML, JSON, TOML, CSV, TSV, and XML files into site-wide or folder-scoped template data.
liquid: false
---

`uses: data` parses structured data files and publishes them as metadata scopes for downstream steps and templates. With `scope: site`, each file becomes a site variable named after its path. With `scope: folder`, each file's top-level keys apply to every page in its directory and subdirectories.

The step emits no virtual files — consumed data files are not copied to the output directory.

| | |
| --- | --- |
| Shape | reduce |
| Supported formats | `.yml`, `.yaml`, `.json`, `.toml`, `.csv`, `.tsv`, `.xml` |
| Default workflow | yes, as `site-data` (`scope: site`) and `folder-data` (`scope: folder`) |

## What it does

### Site data (`scope: site`)

Each file's path relative to `root` (with extension removed) maps to a nested key in site scope:

| File (with default `root: _data`) | Template variable |
| --- | --- |
| `_data/meta.yml` | `meta` |
| `_data/site.toml` | `site` (layered over `site.url` from `bouze.yml`) |
| `_data/i18n/en.yml` | `i18n.en` |
| `_data/team.csv` | `team` (list of row objects) |
| `_data/people.json` | `people` |

Site data files can contain any value: a mapping, a list, or a scalar.

Two files must not define the same key. If the folder `_data/` contains `pkgs.json` and `pkgs.yml`, or `pkgs.json` and `pkgs/a.json`, the build stops with an error. If the step gets one path from `inputs` and from a step in `needs`, the file from the step gives the value.

### Folder data (`scope: folder`)

Every non-empty file must contain a mapping (empty/null files are ignored). Its top-level keys apply to all pages in that folder and its nested subfolders.

- Multiple data files in the same folder are merged in input order (later keys win).
- Closer subfolders override parent folders; page front matter overrides folder data.
- Because CSV and TSV files parse as lists rather than mappings, exclude them from `folder-data` inputs (as the default workflow does).

### Supported formats

- **YAML (`.yml`, `.yaml`)** — supports plain scalar typing (booleans, integers, floats, ISO-8601 dates, null), aliases, and `<<` merge keys.
- **JSON (`.json`)** — standard JSON values.
- **TOML (`.toml`)** — tables, arrays, strings, numbers, booleans, and dates/datetimes.
- **CSV / TSV (`.csv`, `.tsv`)** — parsed as a list of row objects keyed by the header row column names. Bouze skips empty lines.
- **XML (`.xml`)** — parsed into an object tree keyed by element name: attributes become `@name`, text on elements that also have attributes or children becomes `#text`, text-only elements become strings, and repeated sibling tags become lists. Each start tag must have an end tag with the same name, and each end tag must have a start tag.

A data file can start with a UTF-8 byte order mark. Excel writes this mark in the format "CSV UTF-8".

## Options

| Option | Type | Default | Meaning |
| --- | --- | --- | --- |
| `scope` | `site` or `folder` | required | Publishes files as site variables (`site`) or per-directory defaults (`folder`). |
| `root` | folder | `site.data` (for `site`) or `site.content` (for `folder`) | Base directory that every incoming file must reside under. Determines key nesting for `scope: site`. |

## Errors

```text
error: option 'scope' of step 'site-data' must be 'site' or 'folder', not 'page'
error: data file '/other/a.json' is not under root '/_data/'
error: folder data file '/_content/list.yml' must contain a mapping
error: unsupported data file extension '.txt' for '/_data/notes.txt'
error: data: data key 'pkgs' is defined by both '/_data/pkgs.json' and '/_data/pkgs/a.json'
error: xml(3,1): the end tag '</team>' does not match the start tag '<member>' on line 2
```

## Example

```yaml title="bouze.yml"
steps:
  site-data:
    inputs: "_data/**/*.{yml,yaml,json,toml,csv,tsv,xml}"
    uses: data
    with:
      scope: site
  folder-data:
    inputs: "_content/**/*.{yml,yaml,json,toml}"
    uses: data
    with:
      scope: folder
      root: _content
  pages:
    inputs: ["_content/**", "!_content/**/*.{yml,yaml,json,toml}"]
    needs: [site-data, folder-data]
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

- [Data files guide](../../guide/data.md)
- [Template data](../template-data.md)
- [Configuration (`bouze.yml`)](../configuration.md)
