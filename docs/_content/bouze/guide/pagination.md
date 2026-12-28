---
title: Pagination
description: Split collections, data lists, or taxonomy groups across numbered or grouped pages with automatic navigation links.
liquid: false
---

The [`paginate`](../reference/steps/paginate.md) step expands a single template file into multiple pages — slicing a collection or data array into fixed-size pages, generating one page per data record, or building paginated archive pages per tag or year.

## Paginating a collection

Add a `pagination:` block to any page's front matter:

```markdown title="_content/blog/index.md"
---
title: "Blog{% if pagination.pageNumber > 0 %} — Page {{ pagination.pageNumber | plus: 1 }}{% endif %}"
layout: base.html
pagination:
  data: collections.post
  size: 10
  reverse: true
---

{% for post in pagination.items %}
<article>
  <h2><a href="{{ post.url | replace: 'index.html', '' }}">{{ post.data.title }}</a></h2>
  {{ post | excerpt }}
</article>
{% endfor %}

<nav aria-label="Pagination">
  {% if pagination.page.previous %}
    <a href="{{ pagination.page.previous.href | replace: 'index.html', '' }}">← Newer</a>
  {% endif %}
  {% if pagination.page.next %}
    <a href="{{ pagination.page.next.href | replace: 'index.html', '' }}">Older →</a>
  {% endif %}
</nav>
```

When there are 25 posts, Bouze generates `/blog/index.html`, `/blog/1/index.html`, and `/blog/2/index.html`. Front matter `title` and `description` containing `{{ ... }}` are rendered per page automatically.

## Generating one page per data item (`size: 1` + `alias`)

Combine `size: 1`, `alias`, and a custom `permalink` template to turn a `_data/` list or mapping into individual pages:

```markdown title="_content/projects/item.md"
---
title: "{{ project.name }}"
layout: base.html
pagination:
  data: projects
  size: 1
  alias: project
permalink: "/projects/{{ project.slug }}/"
---

<h1>{{ project.name }}</h1>
<p>{{ project.summary }}</p>
```

When `pagination.data` points to an object rather than a list, `paginate` iterates its keys by default — add `resolve: values` to iterate its values instead.

## Grouped archive pages (`by`)

Use `by:` to group items by tag, category, author, or date and paginate each group independently:

```markdown title="_content/tags.md"
---
title: "Posts tagged {{ pagination.group.label }}"
layout: base.html
pagination:
  data: collections.post
  by: tags
  size: 10
  reverse: true
permalink: "/tags/{{ pagination.group.slug }}/"
---

<h1>{{ pagination.group.label }} ({{ pagination.group.size }})</h1>
<ul>
  {% for post in pagination.items %}
  <li><a href="{{ post.url | replace: 'index.html', '' }}">{{ post.data.title }}</a></li>
  {% endfor %}
</ul>
```

For date archives, pass `by: date` with an optional `strftime` `format:` (defaults to `"%Y"`):

```yaml
pagination:
  data: collections.post
  by: date
  format: "%Y/%m"
  reverse: true
permalink: "/archive/{{ pagination.group.slug }}/"
```

## Pagination navigation links

Every generated page receives:

- `pagination.pageNumber` (zero-based index)
- `pagination.pages` (list of `{ pageNumber, href }`)
- `pagination.hrefs` (list of URLs)
- `pagination.page.first`, `pagination.page.previous`, `pagination.page.next`, `pagination.page.last`

```liquid
<ol class="pager">
  {% for p in pagination.pages %}
  <li>
    <a href="{{ p.href | replace: 'index.html', '' }}"{% if p.pageNumber == pagination.pageNumber %} aria-current="page"{% endif %}>
      {{ p.pageNumber | plus: 1 }}
    </a>
  </li>
  {% endfor %}
</ol>
```

## Related

- [`paginate` step reference](../reference/steps/paginate.md)
- [Collections guide](collections.md)
- [Blog guide](blog.md)
- [Template data: `pagination`](../reference/template-data.md#pagination)
