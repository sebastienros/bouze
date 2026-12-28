---
title: write
description: Deduplicates output paths, creates parent directories, and writes all virtual files to disk in parallel.
liquid: false
---

`uses: write` is the final sink step that writes virtual files to the output directory (`-o` / `--output`, or `site.output` in `bouze.yml`, defaulting to `_site`).

Every file that reached `write` — rendered HTML pages, generated sitemaps, search assets, redirect stubs, and untouched static assets such as images, CSS, JS, and fonts — is written to disk.

| | |
| --- | --- |
| Shape | sink (parallel) |
| Default `match` | every file (`**`) |
| Default workflow | yes, as `write` (the last step) |

## What it does

1. **Optional filtering** — if `match` is specified on the step, only matching files are written.
2. **Path deduplication** — deduplicates incoming files by virtual output path (if two upstream branches emit the same path, the last entry wins).
3. **Directory creation** — creates the output root and unique ancestor directories first, then creates remaining leaf directories (in parallel when there are multiple subtrees) to avoid parent directory lock contention.
4. **Parallel file writes** — writes text and binary files across worker threads (`std.tasks.run_workers`) using direct file descriptor writes (`std.sys.Fs.open` + `write_all`).

## Options

None. Use the CLI flag `-o` / `--output` or `site.output` in `bouze.yml` to change the target output folder.

## Errors

```text
error: write: cannot create directory '/path/to/_site': ...
error: write: cannot open '/path/to/_site/index.html': ...
error: write: cannot write '/path/to/_site/index.html': ...
```

## Example

Combine the main rendered pages branch with parallel output-generating branches (`search`, `sitemap`, `redirects`):

```yaml title="bouze.yml"
steps:
  layout:
    needs: highlight
    uses: layout
  links:
    needs: layout
    uses: links
  search:
    needs: links
    uses: minisearch
  sitemap:
    needs: links
    uses: sitemap
  redirects:
    needs: layout
    uses: redirects
    with:
      data: _data/redirects.yml
  write:
    needs: [links, search, sitemap, redirects]
    uses: write
```

## Related

- [CLI reference: `-o`, `--output`, `-p`](../cli.md)
- [Parallelism & performance guide](../../guide/performance.md)
- [layout](layout.md)
