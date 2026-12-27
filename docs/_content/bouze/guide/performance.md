---
title: Parallelism & performance
description: How Bouze scales across CPU cores with Blood's work-stealing pool and eliminates per-page bottlenecks.
---

Bouze is designed to saturate every available CPU core cleanly while keeping memory usage and binary size tiny.

## Controlling parallelism

By default (`-p 0`), Bouze queries `std.tasks.Tasks.width()` from Blood's runtime work-stealing thread pool (`std.tasks.PoolTasks`) and scales automatically to the machine's CPU count. Override it with `-p` / `--parallelism`:

```bash
# Use all available CPU cores (default)
./bouze -s docs

# Pin to 4 worker threads
./bouze -s docs -p 4

# Single-threaded deterministic run
./bouze -s docs -p 1
```

Small batches automatically run sequentially without spawning pool tasks (controlled by per-step `min_per_worker` thresholds in `parallel.blood`), so small sites like this documentation site build in ~50 ms with zero thread-scheduling overhead.

## Which steps run in parallel

| Stage | Parallel strategy |
| --- | --- |
| Disk reads (`inputs`) | `run_workers` slices matched disk files across workers and captures `.md` sources in the same pass. |
| `frontmatter` | `par_for_chunks_mut` parses YAML/TOML headers and checks required keys in parallel. |
| `permalink` | `par_for_chunks_mut` computes URLs, dates, and draft filtering, then compacts dropped files. |
| `liquid` | `par_for_chunks_mut` evaluates page templates in parallel against shared read-only scopes. |
| `check-markdown`, `check-code` | `run_workers` validates fences and YAML/JSON/TOML snippets across chunks. |
| `markdown` | `par_for_chunks_mut` converts Markdown, diagrams, charts, and MathML in parallel. |
| `headings`, `highlight` | `par_for_chunks_mut` assigns heading IDs / TOCs and tokenizes code blocks in parallel. |
| `layout` | Pre-resolves unique layout chains once, then wraps all HTML pages in parallel with `par_for_chunks_mut`. |
| `links` | `par_for_chunks_mut` scans internal links, anchors, and base-path rewrites in parallel. |
| `minisearch` | `run_workers` extracts page sections per worker, then writes one deterministic `index.json`. |
| `write` | Creates unique output directories in sorted order (single `mkdir` per directory), then writes files in parallel across `run_workers`. |

All parallel steps preserve input order and report the lowest-index error first when a failure occurs, keeping output byte-for-byte deterministic regardless of `-p`.

## Key algorithmic optimizations

Several architectural choices account for most of Bouze's speed on 4,000–16,000 page sites:

1. **Consumer-counted buffer ownership (`steps/engine.blood`).** Before running steps, the engine counts how many downstream steps depend on each step. When the last consumer finishes, Bouze moves `Vec<VirtualFile>` via `std.mem.take` and clears upstream buffers immediately instead of holding every intermediate stage in memory.
2. **Zero-copy read-only steps.** Steps like `collect`, `minisearch`, `redirects`, `sitemap`, and `check-links` borrow a single upstream `Vec<VirtualFile>` directly instead of cloning thousands of files.
3. **$O(N)$ `collect` and $O(1)$ `previous_item` / `next_item`.** `collect` builds a single hash-indexed collection table rather than scanning linearly, and precomputes `collection_indices` once on `BuildContext` so adjacent-post lookups never scan or clone the collection map.
4. **Pre-parsed includes and layout chains.** `_includes/` files are parsed into ASTs once at build startup (`parsed_includes`) and borrowed across all workers by integer index.
5. **Fast-path scanning and zero-alloc hot loops.** `liquid`, `markdown`, `headings`, `highlight`, and `links` skip preprocessing entirely when a file lacks delimiters (`{% raw %}{{{% endraw %}`, `{% raw %}{%{% endraw %}`, fences, `$`, `<h`, `<pre`, `href=`/`src=`), and `forloop` reuses a single mutable struct across loop iterations.

See [Benchmarks](benchmarks.md) for measured wall times, CPU scaling, and memory usage across 250 to 16,000 pages.
