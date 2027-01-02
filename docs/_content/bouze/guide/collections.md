---
title: Collections & taxonomies
description: Group pages into collections by tags or section, sort and iterate lists, link adjacent posts in O(1), and customize taxonomy labels and slugs.
liquid: false
---

The [`collect`](../reference/steps/collect.md) step organizes pages into lists and lookup tables available as `collections` in Liquid templates.

## Joining collections with `collection` and `tags`

Pages enter `collections.all` automatically. To put pages into named collections, set `collection` (typically via folder data for a content type like `post` or `docs`) and/or `tags` (typically in each page's front matter for topics):

```yaml title="_content/posts/posts.yml"
layout: post.html
collection: post
```

```markdown title="_content/posts/hello.md"
---
title: Hello world
date: 2026-04-15
tags: [blood, ssg]
---

First post!
```

This page appears in `collections.all`, `collections.post`, `collections.blood`, `collections.ssg`, and `collections.urls["/posts/hello/"]`.

## Listing and sorting items

Collection items are sorted ascending by `(date, path)` using front matter `date` (falling back to `page.date`). Use `reversed` in a `for` loop to display newest posts first:

```liquid
<ul>
  {% for post in collections.post reversed %}
  <li>
    <a href="{{ post.url | replace: 'index.html', '' }}">{{ post.data.title }}</a>
    <time datetime="{{ post.date | date_to_xmlschema }}">
      {{ post.date | date: "%B %-d, %Y" }}
    </time>
  </li>
  {% endfor %}
</ul>
```

Each item exposes `post.data` (the page's own metadata plus inherited folder data), `post.date`, `post.url`, and `post.inputPath` (plus `post.content` when `collect` sets `content: true`).

## Previous and next post links

Use [`previous_item` and `next_item`](../reference/liquid.md#previous_item-and-next_item) inside a post layout to link adjacent entries in O(1) time without looping over the whole collection:

```liquid
{% assign prev = collections.post | previous_item %}
{% assign next = collections.post | next_item %}

<nav aria-label="Post navigation">
  {% if prev %}<a href="{{ prev.url | replace: 'index.html', '' }}">← {{ prev.data.title }}</a>{% endif %}
  {% if next %}<a href="{{ next.url | replace: 'index.html', '' }}">{{ next.data.title }} →</a>{% endif %}
</nav>
```

## Grouping by tags or dates (`group_by`)

Group any collection by a metadata key or date format with [`group_by`](../reference/liquid.md#group_by):

```liquid
{% assign tags = collections.post | group_by: "tags" %}
<ul>
  {% for tag in tags %}
  <li><a href="/tags/{{ tag.slug }}/">{{ tag.label }}</a> ({{ tag.size }})</li>
  {% endfor %}
</ul>
```

Group posts by year or month:

```liquid
{% assign years = collections.post | reverse | group_by: "date", format: "%Y" %}
{% for year in years %}
  <h2>{{ year.label }}</h2>
  <ul>
    {% for post in year.items %}
    <li><a href="{{ post.url | replace: 'index.html', '' }}">{{ post.data.title }}</a></li>
    {% endfor %}
  </ul>
{% endfor %}
```

## Customizing labels and slugs (`_data/taxonomies.yml`)

Define `_data/taxonomies.yml` to assign human-friendly labels, resolve slug collisions (such as `C#` vs. `C++`, or `Łódź` vs. `Łodz`), or attach extra metadata to terms:

```yaml title="_data/taxonomies.yml"
tags:
  ssg:
    label: Static Site Generators
    description: Tools that compile content into static HTML.
  "C#":
    slug: csharp
  "C++":
    slug: cpp
  blood: Blood Language
```

`group_by`, `term`, `terms`, `feed`, and `pagination.by` read `taxonomies.<key>.<name>` automatically:

```liquid
{% assign page_tags = tags | terms: "tags" %}
{% for t in page_tags %}
  <a href="/tags/{{ t.slug }}/">{{ t.label }}</a>
{% endfor %}
```

## Finding related pages (`related`)

Use [`related`](../reference/liquid.md#related) to list pages that share the most tags with the current page without scanning every collection in Liquid:

```liquid
{% assign related_posts = collections | related: 3 %}
{% if related_posts.size > 0 %}
<ul>
  {% for post in related_posts %}
  <li><a href="{{ post.url | replace: 'index.html', '' }}">{{ post.data.title }}</a></li>
  {% endfor %}
</ul>
{% endif %}
```

Bouze builds an inverted tag index once during `collect`, ranking candidates by shared tag count (descending), then newest `date`, then ascending `url`.

## Related

- [`collect` step reference](../reference/steps/collect.md)
- [Pagination guide](pagination.md)
- [Blog guide](blog.md)
- [Liquid filters reference](../reference/liquid.md)
