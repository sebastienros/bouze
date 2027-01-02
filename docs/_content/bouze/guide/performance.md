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

Small batches automatically run sequentially without spawning pool tasks (controlled by per-step `min_per_worker` thresholds in `parallel.blood`), so small sites like this documentation site build in ~100 ms (including full TextMate highlighting, link checking, and MiniSearch indexing) with zero thread-scheduling overhead.

## Which steps run in parallel

| Stage | Parallel strategy |
| --- | --- |
| Disk reads (`inputs`) | `run_workers` slices matched disk files across workers and captures `.md` sources in the same pass. |
| `frontmatter` | `par_for_chunks_mut` parses YAML/TOML headers and checks required keys in parallel. |
| `permalink` | `par_for_chunks_mut` computes URLs, dates, and draft filtering, then compacts dropped files. |
| `liquid` | `par_for_chunks_mut` evaluates page templates in parallel against shared read-only scopes (with lazy parallel excerpt precomputation when templates use `excerpt`). |
| `check-markdown`, `check-code` | `run_workers` validates fences and YAML/JSON/TOML snippets across chunks. |
| `markdown` | `par_for_chunks_mut` converts Markdown, diagrams, charts, and MathML in parallel. |
| `headings`, `highlight` | `par_for_chunks_mut` assigns heading IDs / TOCs and tokenizes code blocks in parallel using a pooled per-worker `TmWorker` cache. |
| `layout` | Pre-resolves unique layout chains once, then wraps all HTML pages in parallel with `par_for_chunks_mut`. |
| `links` | `par_for_chunks_mut` scans internal links, anchors, and base-path rewrites in parallel. |
| `minisearch` | `run_workers` extracts page sections per worker, then writes one deterministic `index.json`. |
| `write` | Creates ancestor directories once, groups leaf directories by parent into disjoint buckets for parallel `mkdir` without inode contention, then writes files in parallel across `run_workers`. |

All parallel steps preserve input order and report the lowest-index error first when a failure occurs, keeping output byte-for-byte deterministic regardless of `-p`.

## Key algorithmic optimizations

Several architectural choices account for most of Bouze's speed on 2,000–16,000 page sites:

1. **Consumer-counted buffer and scope ownership (`steps/engine.blood`).** Before running steps, the engine runs a reverse-topological liveness pass to track downstream file consumers and scope consumers separately. When the last consumer finishes, Bouze moves `Vec<VirtualFile>` via `std.mem.take`, skips building or cloning `ScopeSet`s for steps with no downstream scope consumer, deduplicates merged scopes, and releases upstream buffers immediately.
2. **Zero-copy read-only steps.** Read-only steps (`collect`, `minisearch`, `redirects`, `sitemap`, `check-links`) borrow upstream `Vec<VirtualFile>` slices directly — across both single-dependency and multi-dependency inputs — instead of cloning thousands of files.
3. **Zero-copy Liquid evaluation (`pkg/liquid`, `scope.blood`, `liquid/eval.blood`).** `for` loops, `render` calls, and dotted variable paths borrow collections directly from `ScopeSet` (`BorrowSource.Resolver` and `BorrowSource.LocalFrame`) rather than cloning entire arrays or `collections` trees into `liquid.Value`. `assign`, conditions without a comparison, the arguments of `include` and `render`, and the filters `size`, `first`, and `last` use the address of a list or an object in `ScopeSet` (`HostRef`) and do not copy it. Pre-parsed `_includes/` ASTs are shared across all workers via a single `TemplateOptions` instance with zero AST cloning.
4. **Prebuilt indexes, shared pagination, and cached page content.** After `collect`, Bouze precomputes `SiteScope` lookup maps, `collection_indices` ($O(1)$ `previous_item` / `next_item` keyed by a 5-point sampled signature with $O(1)$ URL verification), `collection_url_titles` ($O(1)$ title lookup for `nav_*` filters without cloning `collections.urls`), and `RelatedIndex` (an inverted tag-to-page-ID index backing `related` with zero `collections` serialization). `paginate` stores a single shared `PaginationSet` per step instead of cloning page arrays onto every paginated file. When templates use `excerpt` or `reading_time`, Bouze precomputes HTML excerpts and UAX #29 word counts once in parallel (`ensure_excerpt_cache`, `ensure_word_count_cache`) and reuses them across index pages, tag archives, and feeds.
5. **High-throughput pure-Blood TextMate engine (`highlighting/`).** Grammars are compiled once per OS worker thread via a `Mutex<Vec<TmWorker>>` pool, updating pages in place with `par_for_chunks_mut` to keep peak RSS low. At compile time, `strip_unused_captures` converts unreferenced capture groups to non-capturing `(?:...)` so regexes without captures run `find_at_scratch` instead of full capture allocation. Each regex gets its own minimal `PcreScratch` buffer, a generation-stamped cross-frame match cache avoids re-running unmatched rules across rule pushes/pops on the same line, and CSS style strings are deduplicated into compact `u32` IDs with zero-allocation slice lookup.
6. **Fast-path scanning and zero-alloc hot loops.** `liquid`, `markdown`, `headings`, `highlight`, and `links` skip preprocessing entirely when a file lacks delimiters (`{% raw %}{{{% endraw %}`, `{% raw %}{%{% endraw %}`, fences, `$`, `<h`, `<pre`, `href=`/`src=`), and `forloop` reuses a single mutable struct across loop iterations.

See [Benchmarks](benchmarks.md) for measured wall times, CPU scaling, and memory usage across 250 to 16,000 pages.
