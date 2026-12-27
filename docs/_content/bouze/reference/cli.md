---
title: CLI reference
description: Commands and command-line flags accepted by the bouze binary.
---

Bouze exposes a compact CLI compatible with Douze's build and serve commands (`main.blood`).

## Commands

```bash
bouze [build] [options]        # Build once (default command)
bouze serve [options]          # Build and serve output folder over HTTP
bouze help                     # Show usage information
bouze version                  # Print version string
```

You can also pass a positional directory argument as a shorthand for `-s`:

```bash
bouze docs
```

## Options

| Flag | Default | Description |
| --- | --- | --- |
| `-s`, `--source <dir>` | `.` | Source directory containing `_content/`, `_data/`, `_includes/`, and optional `douze.yml`. |
| `-o`, `--output <dir>` | `_site` | Output directory (overrides `site.output` in `douze.yml`). |
| `-w`, `--workflow <file>` | `<source>/douze.yml` | Explicit path to a workflow YAML file. |
| `-p`, `--parallelism <n>` | CPU count | Maximum number of parallel worker threads (`>= 1`). |
| `--date <date>` | Current time | Override the build clock (ISO-8601 date or timestamp) used for future-dated post filtering. |
| `--drafts` | `false` (`true` for `serve`) | Include pages with `draft: true` or future `date:`. |
| `--no-drafts` | `false` | Exclude drafts and future-dated pages even during `bouze serve`. |
| `--port <n>` | `8080` | TCP port for `bouze serve` (`1`–`65535`). |
| `--host <name>` | `localhost` | Bind address for `bouze serve` (use `*` to listen on all interfaces). |
| `--serve` | — | Alias for the `serve` subcommand. |
| `--print-workflow` | `false` | Print the resolved effective workflow as YAML and exit without building. |
| `--no-cache` | `false` | Accepted for Douze CLI compatibility (Bouze always runs clean in-memory builds). |
| `--plain` | `false` | Plain non-interactive log output for CI pipelines. |
| `-q`, `--quiet` | `false` | Suppress per-step progress output; print errors only. |
| `-v`, `--verbose` | `false` | Verbose diagnostic output. |
| `-h`, `--help` | — | Show CLI usage and exit with code `0`. |
| `--version` | — | Print the Bouze version string and exit with code `0`. |

For drop-in compatibility with Douze scripts, `--cache-dir`, `--var`, `--env`, `--trace`, and `--timeline` with their value arguments are also accepted without error.

## Exit codes

- **`0`** — build succeeded (or `help` / `version` / `--print-workflow` completed).
- **`1`** — configuration, template, link, code-check, or I/O error (printed to `stderr` prefixed with `error: `).

## Examples

```bash
# Build this documentation site cleanly with plain CI output
./bouze -s docs --no-cache --plain

# Build with a fixed build date and 4 workers
./bouze -s my-blog -o dist --date 2026-12-27 -p 4

# Serve locally on port 3000 without drafts
./bouze serve -s docs --port 3000 --no-drafts

# Inspect the inferred default workflow
./bouze -s my-site --print-workflow
```
