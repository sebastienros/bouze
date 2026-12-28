# Security Policy

## Reporting a Vulnerability

If you discover a security vulnerability in Bouze, please report it privately through [GitHub Security Advisories](https://github.com/sebastienros/bouze/security/advisories/new) rather than opening a public issue.

## Scope & Caveats

- Bouze is built with [Blood](https://github.com/anomalyco/blood), which is currently pre-alpha. Follow Blood's upstream security advisories for compiler, standard library, and runtime caveats.
- Bouze is a static site generator designed to process trusted site repositories and templates. Do not run `bouze` on untrusted templates or arbitrary `bouze.yml` workflows without review.
- `bouze serve` is a local development server and is not intended to be exposed directly to the public internet.
- Release binaries are built in GitHub Actions and published with `SHA256SUMS.txt` checksums verified by `install.sh`.
