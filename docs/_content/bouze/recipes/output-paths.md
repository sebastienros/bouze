---
title: Customize output paths
description: "Control where pages are written with Liquid permalink templates, folder data defaults, flat HTML filenames, and permalink: false."
liquid: false
---

By default, [`uses: permalink`](../reference/steps/permalink.md) writes `_content/guide/install.md` to `_site/guide/install/index.html`. Use the `permalink` metadata key in front matter or folder data to customize output paths.

## Dated blog URLs for an entire folder

Put a `permalink` template in `_content/posts/posts.yml` so every post in that folder gets a dated slug URL automatically:

```yaml title="_content/posts/posts.yml"
layout: post.html
collection: post
permalink: "/blog/{{ date | date: '%Y/%m' }}/{{ title | slug }}/"
```

`_content/posts/hello.md` with `title: Hello Bouze` and `date: 2026-04-15` is written to `_site/blog/2026/04/hello-bouze/index.html`.

## Exact `.html` or non-HTML filenames

Include a file extension in `permalink` when a host expects a specific filename (such as `404.html` or `robots.txt`):

```markdown title="_content/404.md"
---
title: Page not found
permalink: /404.html
search: false
---

The page you requested could not be found.
```

## Excluding a file from output

Set `permalink: false` in front matter (or folder data) to drop a file during `permalink` so nothing is written for it:

```yaml
---
title: Internal notes
permalink: false
---
```

## Related

- [`permalink` step reference](../reference/steps/permalink.md)
- [Routing & permalinks guide](../guide/routing.md)
- [Data files guide](../guide/data.md)
