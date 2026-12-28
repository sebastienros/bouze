---
title: Getting started
description: Install Bouze from prebuilt native binaries on Linux, macOS, or Windows, verify it runs, and build your first site.
---

Bouze ships as a single **4.5 MiB** native executable with zero runtime dependencies (no Blood compiler, no .NET, no Node.js, and no ICU library required).

Prebuilt binaries are published on [GitHub Releases](https://github.com/sebastienros/bouze/releases) for:

- **Linux x86-64** (`linux-x64`, glibc, `x86-64-baseline`)
- **Linux ARM64** (`linux-arm64`, glibc)
- **macOS Apple silicon** (`osx-arm64`)
- **Windows x86-64** (`win-x64`)

## Install the prebuilt binary

The install scripts download the archive for your platform, verify its SHA-256 digest against `SHA256SUMS.txt`, extract `bouze` into `~/.bouze/<version>` (`%LOCALAPPDATA%\bouze\<version>` on Windows), link `bin` to the active version, and add it to your `PATH`:

::::tabs[Install]
:::tab[Linux / macOS]
```sh
curl -fsSL https://github.com/sebastienros/bouze/releases/latest/download/install.sh | sh
```
:::
:::tab[Windows (PowerShell)]
```powershell
irm https://github.com/sebastienros/bouze/releases/latest/download/install.ps1 | iex
```
:::
:::tab[Pin version]
```sh
curl -fsSL https://github.com/sebastienros/bouze/releases/download/v0.1.0/install.sh | sh -s -- --version 0.1.0
```
:::
:::tab[Direct archive]
```sh
# Linux / macOS: replace linux-x64 with linux-arm64 or osx-arm64 as needed
# Windows: download bouze-<version>-win-x64.zip and verify against SHA256SUMS.txt
curl -fsSLO https://github.com/sebastienros/bouze/releases/download/v0.1.0/bouze-0.1.0-linux-x64.tar.gz
curl -fsSLO https://github.com/sebastienros/bouze/releases/download/v0.1.0/SHA256SUMS.txt
grep bouze-0.1.0-linux-x64.tar.gz SHA256SUMS.txt | sha256sum -c -
tar -xzf bouze-0.1.0-linux-x64.tar.gz
sudo mv bouze-0.1.0-linux-x64/bouze /usr/local/bin/
```
:::
::::

Open a new terminal (or run the `export PATH=...` line printed by the installer) and verify:

```sh
bouze --version
# bouze 0.1.0
```

### Installer options

Pass options after `sh -s --` when piping `install.sh` from `curl` (or pass `-Version`, `-InstallDir`, `-NoModifyPath`, `-Uninstall` to `install.ps1` on Windows):

| Option (`install.sh` / `install.ps1`) | Meaning |
| --- | --- |
| `--version <version>` / `-Version <version>` | Install a specific version (for example `0.1.0` or `v0.1.0`). Defaults to the latest release. |
| `--install-dir <dir>` / `-InstallDir <dir>` | Installation directory (default: `$BOUZE_INSTALL_DIR`, `~/.bouze`, or `%LOCALAPPDATA%\bouze`). |
| `--no-modify-path` / `-NoModifyPath` | Do not edit your shell profile or user `PATH`. |
| `--uninstall` / `-Uninstall` | Remove Bouze versions, the `bin` link, and the `PATH` entry added by the installer. |
| `-h`, `--help` | Print `install.sh` usage and exit (use `Get-Help ./install.ps1` on Windows). |

## Create a minimal site

A Bouze site needs no configuration file to start. Put content in `_content/` and layouts in `_includes/`:

```text
my-site/
├── _content/
│   ├── index.md
│   └── about.md
└── _includes/
    └── base.html
```

Create `_includes/base.html`:

```html
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>{{ title }}</title>
</head>
<body>
  <main>{{ content | raw }}</main>
</body>
</html>
```

Create `_content/index.md`:

```markdown
---
title: Hello from Bouze
layout: base.html
---

Welcome to my static site built with **Bouze**.
```

Build the site into `my-site/_site/`:

```sh
bouze -s my-site
```

## Preview with the built-in server

Run `bouze serve` to build the site and serve the output directory over HTTP (including drafts by default):

```sh
bouze serve -s my-site --port 8080
```

:::tip[Inspect the default workflow]
Run `bouze -s my-site --print-workflow` to print the exact YAML workflow Bouze inferred for your site. Save that output as `bouze.yml` whenever you want to customize individual steps.
:::

## Build from source

If you are contributing to Bouze or want to build from `main`, install Blood `0.0.24` (and `clang` on Linux) and run the repository build script:

```sh
git clone https://github.com/sebastienros/bouze.git
cd bouze

# Install pinned Blood 0.0.24 with SHA-256 verification
./scripts/setup-blood.sh
export PATH="$HOME/.blood/bin:$PATH"

# Fetch packages, check, test, and build ./bouze (pass --docs to also build docs/)
./scripts/build.sh --docs
```

## Next steps

- Learn how steps and data scopes flow in [Workflows](workflows.md).
- Explore [Markdown](markdown.md) extensions and [Liquid templates](liquid.md).
- Configure automated builds in [GitHub Pages](github-pages.md).
