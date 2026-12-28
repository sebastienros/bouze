---
title: Add RSS, Atom, and JSON feeds
description: Generate RSS 2.0, Atom 1.0, and JSON Feed 1.1 outputs from any collection using the built-in feed filter.
liquid: false
---

Bouze includes a built-in [`feed`](../reference/liquid.md#feed) filter that generates standards-compliant RSS 2.0, Atom 1.0, and JSON Feed 1.1 files from any collection.

## 1. Set `site.url` and feed metadata

Feeds require absolute URLs, so configure `site.url` in `bouze.yml` and optional site metadata in `_data/site.yml`:

```yaml title="bouze.yml"
site:
  url: https://example.com
```

```yaml title="_data/site.yml"
title: My Site
description: Latest articles and releases.
language: en
author: Ada Lovelace
```

## 2. Add a feed template

Create `_content/feed.xml.liquid`:

```liquid title="_content/feed.xml.liquid"
{{ collections.post | feed: "rss" }}
```

Because `permalink` strips `.liquid` from double extensions, `_content/feed.xml.liquid` is written to `_site/feed.xml` (and skips `markdown` and `layout`).

For Atom or JSON Feed, add `_content/atom.xml.liquid` or `_content/feed.json.liquid`:

```liquid title="_content/atom.xml.liquid"
{{ collections.post | feed: "atom" }}
```

```liquid title="_content/feed.json.liquid"
{{ collections.post | feed: "json" }}
```

## 3. Customize feed options

Pass named arguments to override defaults per feed (for example a topic-specific or release feed):

```liquid title="_content/releases/feed.xml.liquid"
{{ collections.release | feed: "rss", title: "Releases", url: "/releases/", limit: 50, content: "excerpt" }}
```

Set `content: "none"` to omit entry summaries/excerpts.

## 4. Advertise the feed in `<head>`

Add autodiscovery `<link>` tags to `_includes/base.html`:

```html title="_includes/base.html"
<link rel="alternate" type="application/rss+xml" title="{{ site.title }} (RSS)" href="/feed.xml">
<link rel="alternate" type="application/atom+xml" title="{{ site.title }} (Atom)" href="/atom.xml">
<link rel="alternate" type="application/feed+json" title="{{ site.title }} (JSON)" href="/feed.json">
```

## Related

- [`feed` filter reference](../reference/liquid.md#feed)
- [Build a blog guide](../guide/blog.md)
- [`collect` step reference](../reference/steps/collect.md)
