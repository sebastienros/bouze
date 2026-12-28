---
title: Layouts & includes
description: Wrap pages with chained Liquid layouts, set default layouts with folder or site data, share partials with include and render, and pass captured blocks up to layouts.
liquid: false
---

Layouts and reusable Liquid partials live in `_includes/` (configurable via `site.includes` in `bouze.yml`). Bouze parses every file in `_includes/` once at build startup and shares the compiled ASTs across all worker threads.

## Creating a base layout

Create `_includes/base.html` and output the page HTML via `{{ content | raw }}`:

```html title="_includes/base.html"
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>{{ title }} | {{ site.title }}</title>
  {% if description %}
  <meta name="description" content="{{ description | strip_html }}">
  {% endif %}
</head>
<body class="{{ body_class | default: 'page' }}">
  <header>{% include "header.html" %}</header>
  {{ content | raw }}
</body>
</html>
```

## Assigning layouts

Because `layout` resolves through layered scopes, you can set it at three levels:

1. **Site-wide default** — `_data/layout.yml` containing `doc.html` applies to every HTML page on the site.
2. **Section default** — `_content/blog/blog.yml` containing `layout: post.html` overrides the site default for all pages inside `blog/`.
3. **Single page** — `layout: base.html` in front matter overrides both (for example a custom landing page). Set `layout: ""` to skip layout wrapping for a page.

## Chaining layouts

A layout can itself have YAML or TOML front matter naming a parent `layout:`. Bouze wraps from innermost layout to outermost layout (up to 32 levels deep):

```html title="_includes/doc.html"
---
layout: base.html
body_class: doc
---
<main class="doc">
  <article>
    <h1>{{ title }}</h1>
    {{ content | raw }}
  </article>
</main>
```

Front matter keys declared on layouts act as a fallback scope below page, folder, site, and settings scopes — inner layouts take precedence over outer layouts, and a page can always override them.

## Partials: `include` vs. `render`

Reuse snippets from `_includes/` inside pages or layouts:

- **`{% include "nav-links.html" %}`** renders `_includes/nav-links.html` with access to the current template's variables and scopes.
- **`{% render "card.html", title: post.data.title, href: post.url %}`** renders `_includes/card.html` in an isolated scope with only the explicitly passed parameters.

## Passing captured snippets from a page to its layout

Variables created with `{% capture %}` during [`uses: liquid`](../reference/steps/liquid.md) are written back into the page's metadata, so an outer layout rendered later by [`uses: layout`](../reference/steps/layout.md) can place them anywhere in the HTML:

```markdown
---
title: Release notes
layout: base.html
---
{% capture head_extra %}
<meta name="robots" content="noindex">
{% endcapture %}

Main page content here.
```

Then in `_includes/base.html`:

```liquid
<head>
  <title>{{ title }}</title>
  {{ head_extra | raw }}
</head>
```

## Related

- [`layout` step reference](../reference/steps/layout.md)
- [`liquid` step reference](../reference/steps/liquid.md)
- [Liquid templates guide](liquid.md)
- [Template data reference](../reference/template-data.md)
