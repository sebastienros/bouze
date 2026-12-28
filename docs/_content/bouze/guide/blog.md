---
title: Build a blog
description: End-to-end walkthrough of a blog in Bouze with folder data, posts, drafts, excerpts, reading time, tag archives, pagination, and RSS/Atom/JSON feeds.
liquid: false
---

Bouze's default workflow already includes `site-data`, `folder-data`, `frontmatter`, `permalink`, `collect`, `paginate`, `liquid`, `markdown`, `layout`, `sitemap`, and `write` — everything needed for a full blog.

## 1. Site structure

```text
my-blog/
├── bouze.yml
├── _data/
│   ├── site.yml
│   └── taxonomies.yml
├── _includes/
│   ├── base.html
│   └── post.html
└── _content/
    ├── index.md
    ├── tags.md
    ├── feed.xml.liquid
    ├── atom.xml.liquid
    └── posts/
        ├── posts.yml
        ├── 2026-04-10-hello.md
        └── 2026-04-20-draft.md
```

## 2. Configure site metadata

Set `site.url` in `bouze.yml` (used by `sitemap` and `feed`) and descriptive metadata in `_data/site.yml`:

```yaml title="bouze.yml"
site:
  url: https://example.com
```

```yaml title="_data/site.yml"
title: My Engineering Blog
description: Notes on compilers, static sites, and performance.
language: en
author: Ada Lovelace
```

## 3. Set folder defaults for posts

Add `_content/posts/posts.yml` so every Markdown file in `_content/posts/` automatically uses the `post.html` layout and joins `collections.post`:

```yaml title="_content/posts/posts.yml"
layout: post.html
collection: post
```

## 4. Write a post with an excerpt marker

```markdown title="_content/posts/2026-04-10-hello.md"
---
title: Hello Bouze
date: 2026-04-10
tags: [blood, ssg]
---

Welcome to my new static blog built with Bouze.

<!-- more -->

Everything after the marker stays on the full post page while the paragraph above appears on index pages and in feeds.
```

Set `draft: true` or a future `date:` on unpublished drafts — they appear in `bouze serve` and are automatically omitted from `bouze build`.

## 5. Build the post layout

Use `reading_time`, `term`, `previous_item`, and `next_item` in `_includes/post.html`:

```html title="_includes/post.html"
---
layout: base.html
---
<article>
  <header>
    <h1>{{ title }}</h1>
    <p>
      <time datetime="{{ date | date_to_xmlschema }}">{{ date | date: "%B %-d, %Y" }}</time>
      · {{ content | reading_time }} min read
    </p>
    {% if tags.size > 0 %}
    <p>
      {% for raw_tag in tags %}
        {% assign t = raw_tag | term: "tags" %}
        <a href="/tags/{{ t.slug }}/">#{{ t.label }}</a>
      {% endfor %}
    </p>
    {% endif %}
  </header>

  {{ content | raw }}

  {% assign prev = collections.post | previous_item %}
  {% assign next = collections.post | next_item %}
  <nav aria-label="Adjacent posts">
    {% if prev %}<a href="{{ prev.url | replace: 'index.html', '' }}">← {{ prev.data.title }}</a>{% endif %}
    {% if next %}<a href="{{ next.url | replace: 'index.html', '' }}">{{ next.data.title }} →</a>{% endif %}
  </nav>
</article>
```

## 6. Paginated blog index and tag archives

Create `_content/index.md` to paginate `collections.post` newest-first with excerpts:

```markdown title="_content/index.md"
---
title: My Engineering Blog
layout: base.html
pagination:
  data: collections.post
  size: 10
  reverse: true
---

{% for post in pagination.items %}
<article>
  <h2><a href="{{ post.url | replace: 'index.html', '' }}">{{ post.data.title }}</a></h2>
  <p>{{ post.date | date: "%B %-d, %Y" }} · {{ post | reading_time }} min read</p>
  {{ post | excerpt }}
</article>
{% endfor %}
```

Create `_content/tags.md` to emit one archive page per tag:

```markdown title="_content/tags.md"
---
title: "Tag: {{ pagination.group.label }}"
layout: base.html
pagination:
  data: collections.post
  by: tags
  reverse: true
permalink: "/tags/{{ pagination.group.slug }}/"
---

<h1>{{ pagination.group.label }}</h1>
<ul>
  {% for post in pagination.items %}
  <li><a href="{{ post.url | replace: 'index.html', '' }}">{{ post.data.title }}</a></li>
  {% endfor %}
</ul>
```

## 7. Add RSS, Atom, or JSON feeds

Create `_content/feed.xml.liquid` (a one-line template):

```liquid title="_content/feed.xml.liquid"
{{ collections.post | feed: "rss" }}
```

Bouze strips `.liquid` to output `_site/feed.xml` with valid RSS 2.0 XML. Pass `"atom"` or `"json"` for Atom 1.0 or JSON Feed 1.1. See the [Feeds recipe](../recipes/rss.md) for all feed options.

## Related

- [Collections & taxonomies](collections.md)
- [Pagination](pagination.md)
- [Feeds recipe](../recipes/rss.md)
- [Reading time recipe](../recipes/reading-time.md)
