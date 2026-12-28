---
title: Show reading time
description: Display estimated reading time on article pages and blog index lists using the reading_time Liquid filter.
liquid: false
---

The [`reading_time`](../reference/liquid.md#reading_time) filter estimates reading time at 200 words per minute (rounded up, minimum `1`) and works on both a layout's `content` string and collection items.

## Inside a post layout

In `_includes/post.html`, pass `content` to `reading_time`:

```html title="_includes/post.html"
<header>
  <h1>{{ title }}</h1>
  <p class="meta">
    <time datetime="{{ date | date_to_xmlschema }}">{{ date | date: "%B %-d, %Y" }}</time>
    · {{ content | reading_time }} min read
  </p>
</header>
{{ content | raw }}
```

## On a blog index or archive page

When iterating over a collection (`collections.post` or `pagination.items`), pass the collection item directly — Bouze reads the cached source text for that post without requiring `collect` `content: true`:

```liquid
{% for post in collections.post reversed %}
<article>
  <h2><a href="{{ post.url | replace: 'index.html', '' }}">{{ post.data.title }}</a></h2>
  <p>{{ post.date | date: "%B %-d, %Y" }} · {{ post | reading_time }} min read</p>
  {{ post | excerpt }}
</article>
{% endfor %}
```

## Related

- [`reading_time` filter reference](../reference/liquid.md#reading_time)
- [`excerpt` filter reference](../reference/liquid.md#excerpt)
- [Build a blog guide](../guide/blog.md)
