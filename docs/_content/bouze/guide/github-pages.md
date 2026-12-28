---
title: GitHub Pages
description: Build and deploy a Bouze site to GitHub Pages with GitHub Actions using the prebuilt binary release.
---

Bouze deploys cleanly to GitHub Pages using GitHub Actions workflows (`build_type: workflow`), without committing generated HTML to your repository.

## Project-site URL layout

A GitHub Pages project site is served under `https://<user>.github.io/<repo>/`. To keep relative Markdown links, assets, search indices, and redirects aligned without URL rewriting:

1. Set `site.url` to your GitHub Pages origin (`https://<user>.github.io`).
2. Put your pages inside `_content/<repo>/` (so `_content/my-docs/guide/index.md` becomes `/my-docs/guide/index.html`).
3. Add a tiny `_content/index.html` meta-refresh redirect from `/` to `/<repo>/` for local `bouze serve` convenience.
4. Point `actions/upload-pages-artifact` at `docs/_site/<repo>` so GitHub Pages mounts it directly at `/<repo>/`.

## Example workflow

Install the prebuilt Bouze binary directly from GitHub Releases — downloading and verifying the 4.5 MiB binary takes about one second with no compiler toolchain required:

```yaml
name: Documentation

on:
  push:
    branches: [main]
    paths:
      - "docs/**"
      - ".github/workflows/docs.yml"
  workflow_dispatch:

permissions:
  contents: read
  pages: write
  id-token: write

concurrency:
  group: pages
  cancel-in-progress: false

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v7
        with:
          fetch-depth: 0

      - name: Install Bouze
        run: |
          curl -fsSL https://github.com/sebastienros/bouze/releases/download/v0.1.0/install.sh \
            | sh -s -- --version 0.1.0 --no-modify-path
          echo "$HOME/.bouze/bin" >> "$GITHUB_PATH"

      - name: Build docs
        run: bouze -s docs --no-cache --plain

      - uses: actions/configure-pages@v6

      - uses: actions/upload-pages-artifact@v5
        with:
          path: docs/_site/my-docs

  deploy:
    environment:
      name: github-pages
      url: ${{ steps.deployment.outputs.page_url }}
    runs-on: ubuntu-latest
    needs: build
    steps:
      - name: Deploy to GitHub Pages
        id: deployment
        uses: actions/deploy-pages@v5
```

:::note[Dogfooding inside the Bouze repository]
Bouze's own [`.github/workflows/docs.yml`](https://github.com/sebastienros/bouze/blob/main/.github/workflows/docs.yml) compiles `bouze` from source on every push to `main` so the documentation site continuously tests the current commit.
:::

:::tip[Keep `fetch-depth: 0` for the `git` step]
Checking out full Git history lets `uses: git` compute accurate `page.updated` timestamps and `page.authors` contributor lists for every documentation page.
:::

## Repository Pages settings

In your repository's **Settings → Pages**:

1. Set **Source** to **GitHub Actions** (`build_type: workflow`).
2. Enable **Enforce HTTPS** (`https_enforced: true`).
3. Keep `check-markdown`, `check-code`, and `check-links` enabled in `bouze.yml` — broken links or invalid code blocks fail CI before anything is deployed.
