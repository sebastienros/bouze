#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"

export PATH="$HOME/.blood/bin:$PATH"

echo "==> blood pkg fetch"
blood pkg fetch

echo "==> blood check"
blood check

echo "==> blood test"
blood test

echo "==> blood build -o bouze"
blood build -o bouze
ls -lh bouze

if [ "${1:-}" = "--docs" ]; then
  echo "==> ./bouze -s docs --no-cache --plain"
  ./bouze -s docs --no-cache --plain
fi
