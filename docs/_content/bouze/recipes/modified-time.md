---
title: Show last update and authors
description: "Display Git last-updated timestamps and linked contributor lists on every documentation page using uses: git and _data/people.yml."
liquid: false
---

Add [`uses: git`](../reference/steps/git.md) to your workflow to show accurate "Last updated" dates and contributor credits automatically from Git history — just like the footer of every page on this site.

## 1. Wire `git` into `bouze.yml`

Place `git` right after `frontmatter` and filter out bots or automated accounts with `ignore-authors`:

```yaml title="bouze.yml"
steps:
  site-data:
    inputs: "_data/**/*.{yml,yaml,json}"
    uses: data
    with:
      scope: site
  pages:
    inputs: ["_content/**", "!_content/**/*.{yml,yaml,json}"]
    needs: site-data
    uses: frontmatter
  git:
    needs: pages
    uses: git
    with:
      ignore-authors: ["*[bot]", "*@anthropic.com"]
  permalink:
    needs: git
    uses: permalink
    with:
      root: _content
```

## 2. Optional: link author profiles with `_data/people.yml`

Create `_data/people.yml` mapping Git author names to profile URLs:

```yaml title="_data/people.yml"
Ada Lovelace:
  url: https://github.com/ada
Grace Hopper:
  url: https://github.com/grace
```

## 3. Render in your layout

Add the update date and contributor list to `_includes/doc.html`:

```html title="_includes/doc.html"
<p class="doc__meta">
  {% if page.uncommitted %}
    Not committed
  {% else %}
    Last updated on
    <time datetime="{{ page.updated | date_to_xmlschema | raw }}">
      {{ page.updated | date: "%B %-d, %Y" }}
    </time>
  {% endif %}
</p>

{% if page.authors.size > 0 %}
<p class="doc__authors">
  {% if page.authors.size == 1 %}Contributor{% else %}Contributors{% endif %}:
  {% for author in page.authors %}
    {% assign person = people[author.name] %}
    {% if person.url %}<a href="{{ person.url }}">{{ author.name }}</a>{% else %}{{ author.name }}{% endif %}{% unless forloop.last %}, {% endunless %}
  {% endfor %}
</p>
{% endif %}
```

## 4. Fetch full history in CI

In GitHub Actions, set `fetch-depth: 0` on `actions/checkout` so Git has the full commit log rather than a single shallow commit:

```yaml
- uses: actions/checkout@v7
  with:
    fetch-depth: 0
```

## Related

- [`git` step reference](../reference/steps/git.md)
- [GitHub Pages guide](../guide/github-pages.md)
- [`sitemap` step reference](../reference/steps/sitemap.md)
