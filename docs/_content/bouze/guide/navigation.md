---
title: Navigation & sidebars
description: Build section tabs, sidebars, breadcrumbs, previous/next pagers, and on-page tables of contents with sidebar.yml and built-in Liquid filters.
liquid: false
---

Bouze ships dedicated navigation filters (`nav_active`, `nav_prev_next`, `nav_breadcrumbs`, `nav_flatten`, `nav_section`, `nav_label`, `nav_link`) and a [`headings`](../reference/steps/headings.md) + [`toc`](../reference/liquid.md#toc) pipeline for building documentation navigation cleanly in Liquid.

## Defining a sidebar (`_data/sidebar.yml`)

Create `_data/sidebar.yml` (loaded into site scope as `sidebar` by `uses: data` with `scope: site`). Each entry can be either a bare URL string (whose label is automatically resolved from the target page's `title` in `collections.urls`) or an explicit mapping with `label`, `link`, `items`, and any custom keys your layout reads (`href`, `collapsed`, `badge`):

```yaml title="_data/sidebar.yml"
- label: Guide
  href: /guide/
  items:
    - label: Introduction
      items:
        - /guide/
        - /guide/getting-started/
        - /guide/workflows/
    - label: Authoring
      collapsed: true
      items:
        - /guide/markdown/
        - /guide/liquid/

- label: Reference
  href: /reference/
  items:
    - label: Reference
      items:
        - /reference/
        - { label: CLI flags, link: /reference/cli/ }
```

## Highlighting active items and open sections

Pass `sidebar` and the current page's `url` through `nav_active`:

```liquid
{% assign nav = sidebar | nav_active: url %}
{% for section in nav %}
  <a href="{{ section.href }}"{% if section.open or section.active %} aria-current="true"{% endif %}>
    {{ section.label }}
  </a>
{% endfor %}
```

`nav_active` strips trailing `index.html` when comparing URLs, expands bare URL strings into `{ label, link }`, sets `active: true` on the matching page, and sets `open: true` on every ancestor group containing it.

## Rendering the sidebar tree

```liquid
{% assign section = sidebar | nav_section: url %}
{% assign nav = sidebar | nav_active: url %}
{% for s in nav %}
  {% if s.open or s.active %}
    {% for group in s.items %}
      <details{% unless group.collapsed and group.open != true %} open{% endunless %}>
        <summary>{{ group.label }}</summary>
        <ul>
          {% for item in group.items %}
          <li>
            <a href="{{ item.link }}"{% if item.active %} aria-current="page"{% endif %}>
              {{ item.label }}
            </a>
          </li>
          {% endfor %}
        </ul>
      </details>
    {% endfor %}
  {% endif %}
{% endfor %}
```

## Breadcrumbs and previous/next pagers

```liquid
{% assign crumbs = sidebar | nav_breadcrumbs: url %}
{% if crumbs.size > 1 %}
  <nav aria-label="Breadcrumb">
    {% for c in crumbs %}{{ c.label }}{% unless forloop.last %} / {% endunless %}{% endfor %}
  </nav>
{% endif %}

{% assign pn = sidebar | nav_prev_next: url %}
<nav aria-label="Previous and next">
  {% if pn.prev %}<a href="{{ pn.prev.link }}">← {{ pn.prev.label }}</a>{% endif %}
  {% if pn.next %}<a href="{{ pn.next.link }}">{{ pn.next.label }} →</a>{% endif %}
</nav>
```

By default `nav_prev_next` stays within the current group. Pass `across: true` (`sidebar | nav_prev_next: url, across: true`) to step continuously across groups.

## On-page table of contents (`headings` + `toc`)

Add [`uses: headings`](../reference/steps/headings.md) between `markdown` and `layout`:

```yaml title="bouze.yml"
headings:
  needs: markdown
  uses: headings
  with:
    anchors: true
    levels: [2, 3]
```

Then render the nested `toc` tree in your layout with the [`toc` filter](../reference/liquid.md#toc):

```liquid
{% if toc.size > 0 %}
  <aside aria-label="On this page">
    <p>On this page</p>
    {{ toc | toc: class: "outline__list", max-depth: 3 | raw }}
  </aside>
{% endif %}
```

## Related

- [Liquid navigation filters reference](../reference/liquid.md#navigation-filters)
- [`headings` step reference](../reference/steps/headings.md)
- [Layouts guide](layouts.md)
