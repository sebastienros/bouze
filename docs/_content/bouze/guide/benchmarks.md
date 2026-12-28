---
title: Benchmarks
description: Measured build speed, CPU scaling, memory usage, and binary size — Bouze vs. Douze (C# Native AOT) vs. Hugo.
---

Bouze was benchmarked directly against [Douze](https://github.com/sebastienros/douze) (C# .NET 11 Native AOT with Satori GC) and Hugo `0.168.0+extended` on the same two benchmark suites (Zach Leatherman's Markdown blog benchmark and a docs-heavy benchmark).

## Hardware and methodology

- **Machine:** Linux x86-64, 4 vCPUs (`Intel Xeon Platinum 8581C @ 2.10 GHz`), 15 GiB RAM.
- **Runs:** 3 clean builds per generator and scale (`--no-cache`, fresh output directory each run). Both fastest and median wall times are reported alongside median peak RSS.
- **Binaries:**
  - **Bouze:** compiled from Blood `0.0.24` (`blood build -o bouze`), stripped.
  - **Douze (C# AOT):** .NET 11 Native AOT release publish with Satori GC.
  - **Hugo:** `0.168.0+extended` Linux amd64 release binary.

## Binary size

<div class="bench-chart" role="img" aria-label="Stripped x86-64 binary size in MiB, smaller is better: Bouze 4.54 MiB, Hugo 59.68 MiB, Douze C# AOT 87.51 MiB">
  <p class="bench-title">Stripped Linux x86-64 executable size (smaller is better)</p>
  <div class="bench-row" data-generator="bouze"><span class="bench-label">Bouze (Blood)</span><span class="bench-bar" style="--value: 0.052"></span><span class="bench-value">4.54 MiB</span></div>
  <div class="bench-row" data-generator="hugo"><span class="bench-label">Hugo 0.168</span><span class="bench-bar" style="--value: 0.682"></span><span class="bench-value">59.68 MiB</span></div>
  <div class="bench-row" data-generator="douze"><span class="bench-label">Douze (C# AOT)</span><span class="bench-bar" style="--value: 1"></span><span class="bench-value">87.51 MiB</span></div>
</div>

| Generator | Exact size (bytes) | Size (MiB) | Relative |
| --- | --- | --- | --- |
| **Bouze (Blood)** | `4,757,920` | **4.54 MiB** | **1.0×** |
| Hugo `0.168.0+extended` | `62,578,816` | 59.68 MiB | 13.2× |
| Douze (C# Native AOT + Satori GC) | `91,759,552` | 87.51 MiB | 19.3× |

## Benchmark 1: Zach Leatherman's Markdown blog (250–4,000 posts)

Clean builds of Markdown blog posts with front matter, layouts, prev/next collection navigation, and output writing (`250` to `4,000` posts).

<div class="bench-chart" role="img" aria-label="4,000 Markdown posts median build time in seconds, lower is better: Bouze 0.358, Douze C# AOT 0.376, Hugo 0.680">
  <p class="bench-title">4,000 Markdown posts, clean build, median of 3 runs (lower is better)</p>
  <div class="bench-row" data-generator="bouze"><span class="bench-label">Bouze (Blood)</span><span class="bench-bar" style="--value: 0.526"></span><span class="bench-value">0.358 s</span></div>
  <div class="bench-row" data-generator="douze"><span class="bench-label">Douze (C# AOT)</span><span class="bench-bar" style="--value: 0.553"></span><span class="bench-value">0.376 s</span></div>
  <div class="bench-row" data-generator="hugo"><span class="bench-label">Hugo 0.168</span><span class="bench-bar" style="--value: 1"></span><span class="bench-value">0.680 s</span></div>
</div>

### Fastest wall time (seconds)

| Posts | Bouze (Blood) | Douze (C# AOT) | Hugo 0.168 |
| --- | --- | --- | --- |
| 250 | **0.029 s** | 0.069 s | 0.126 s |
| 500 | **0.043 s** | 0.090 s | 0.123 s |
| 1,000 | **0.088 s** | 0.111 s | 0.191 s |
| 2,000 | **0.162 s** | 0.191 s | 0.337 s |
| 4,000 | 0.347 s | **0.338 s** | 0.659 s |

### Median wall time (seconds)

| Posts | Bouze (Blood) | Douze (C# AOT) | Hugo 0.168 |
| --- | --- | --- | --- |
| 250 | **0.031 s** | 0.080 s | 0.132 s |
| 500 | **0.044 s** | 0.103 s | 0.128 s |
| 1,000 | **0.089 s** | 0.222 s | 0.198 s |
| 2,000 | **0.187 s** | 0.258 s | 0.346 s |
| 4,000 | **0.358 s** | 0.376 s | 0.680 s |

### Median peak RSS (MB)

| Posts | Bouze (Blood) | Douze (C# AOT) | Hugo 0.168 |
| --- | --- | --- | --- |
| 250 | **14.4 MB** | 96.2 MB | 62.2 MB |
| 500 | **17.6 MB** | 102.7 MB | 72.6 MB |
| 1,000 | **30.7 MB** | 116.7 MB | 87.8 MB |
| 2,000 | **56.7 MB** | 127.5 MB | 122.6 MB |
| 4,000 | **108.5 MB** | 159.6 MB | 189.9 MB |

## Benchmark 2: Docs-heavy site (1,000–16,000 pages)

Documentation pages combining Markdown prose, tables, headings + TOC extraction, syntax-highlighted code blocks, sidebar navigation, and HTML layouts.

<div class="bench-chart" role="img" aria-label="16,000 docs-heavy pages fastest build time in seconds, lower is better: Bouze 2.223, Douze C# AOT 6.954, Hugo 25.768">
  <p class="bench-title">16,000 docs-heavy pages, clean build, fastest of 3 runs (lower is better)</p>
  <div class="bench-row" data-generator="bouze"><span class="bench-label">Bouze (Blood)</span><span class="bench-bar" style="--value: 0.086"></span><span class="bench-value">2.223 s</span></div>
  <div class="bench-row" data-generator="douze"><span class="bench-label">Douze (C# AOT)</span><span class="bench-bar" style="--value: 0.270"></span><span class="bench-value">6.954 s</span></div>
  <div class="bench-row" data-generator="hugo"><span class="bench-label">Hugo 0.168</span><span class="bench-bar" style="--value: 1"></span><span class="bench-value">25.768 s</span></div>
</div>

### Wall time (fastest / median)

| Pages | Bouze (Blood) | Douze (C# AOT) | Hugo 0.168 |
| --- | --- | --- | --- |
| 1,000 | **0.109 s** / 0.119 s | 0.466 s / 0.484 s | 1.503 s / 1.528 s |
| 4,000 | **0.456 s** / 0.463 s | 1.682 s / 1.716 s | 5.922 s / 6.068 s |
| 16,000 | **2.223 s** / 2.626 s | 6.954 s / 6.965 s | 25.768 s / 25.884 s |

### CPU time, core utilization, and peak RSS

| Pages | Bouze CPU (util) | Bouze RSS | Douze C# CPU (util) | Douze C# RSS | Hugo CPU (util) | Hugo RSS |
| --- | --- | --- | --- | --- | --- | --- |
| 1,000 | 0.334 s (2.94×) | **71.6 MB** | 1.570 s (3.11×) | 182.8 MB | 5.496 s (3.63×) | 371.4 MB |
| 4,000 | 1.406 s (3.06×) | **264.5 MB** | 5.708 s (3.27×) | 306.3 MB | 21.949 s (3.69×) | 1,238.6 MB |
| 16,000 | 6.835 s (3.05×) | 1,042.5 MB | 22.849 s (3.22×) | **848.8 MB** | 95.534 s (3.71×) | 3,930.9 MB |

## Caveats and fair comparison notes

> [!NOTE]
> The numbers above were captured on `v0.1.0`, when Bouze used a lightweight built-in syntax tokenizer while Douze C# ran full TextMate (`tm-grammars`) tokenization and Hugo ran Chroma. Subsequent commits on `main` replaced Bouze's lightweight highlighter with a full pure-Blood TextMate grammar and theme engine (`tm-grammars` + `tm-themes`), which trades some binary size and highlighting time for full VS Code grammar fidelity. Douze C# also ships an incremental disk cache (`BuildCache`) for sub-second rebuilds on subsequent runs, whereas Bouze runs full parallel builds from source every time.
