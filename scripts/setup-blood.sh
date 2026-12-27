#!/usr/bin/env bash
set -euo pipefail

BLOOD_VERSION="${BLOOD_VERSION:-0.0.24}"

detect_arch() {
  local platform
  platform="$(uname -sm)"
  case "$platform" in
    "Linux x86_64")  echo "linux-x86_64" ;;
    "Linux aarch64") echo "linux-arm64" ;;
    "Darwin arm64")  echo "macos-arm64" ;;
    *)
      echo "Unsupported platform for Blood ${BLOOD_VERSION}: ${platform}" >&2
      exit 1
      ;;
  esac
}

expected_sha256() {
  local arch="$1"
  if [ "$BLOOD_VERSION" != "0.0.24" ]; then
    echo ""
    return
  fi
  case "$arch" in
    linux-x86_64) echo "e17a873659d8efbc8b772a50fdfda5d4caa34918f03d69b7bbc519028aceda94" ;;
    linux-arm64)  echo "668b100fa33ad18a6ecd06977bf758c0c24eccdcdf2ea8f813d37d83c7f483d9" ;;
    macos-arm64)  echo "092cfc0b1a1b47b59e237d0ccf419a0c39ccc57e2f88b348fea947490574fac7" ;;
    *) echo "" ;;
  esac
}

ARCH="$(detect_arch)"

# Ensure clang is available on Linux runners
if [ "$(uname -s)" = "Linux" ] && ! command -v clang >/dev/null 2>&1; then
  sudo DEBIAN_FRONTEND=noninteractive apt-get \
    -o Acquire::Retries=3 \
    -o Acquire::http::Timeout=30 \
    -o Acquire::https::Timeout=30 \
    update -qq
  sudo DEBIAN_FRONTEND=noninteractive apt-get \
    -o Acquire::Retries=3 \
    -o Acquire::http::Timeout=30 \
    -o Acquire::https::Timeout=30 \
    install -y -qq --no-install-recommends clang
fi

INSTALL_BASE="${RUNNER_TEMP:-$HOME/.blood/toolchains}"
TC_DIR="${INSTALL_BASE}/blood-${BLOOD_VERSION}"
ARCHIVE="${INSTALL_BASE}/blood-${BLOOD_VERSION}-${ARCH}.tar.gz"

if [ ! -x "${TC_DIR}/blood" ]; then
  mkdir -p "${INSTALL_BASE}"
  URL="https://github.com/anomalyco/blood/releases/download/v${BLOOD_VERSION}/blood-${BLOOD_VERSION}-${ARCH}.tar.gz"
  echo "Downloading Blood ${BLOOD_VERSION} (${ARCH})..."
  curl --fail --location --retry 3 --max-time 180 "$URL" -o "$ARCHIVE"

  SHA="$(expected_sha256 "$ARCH")"
  if [ -n "$SHA" ]; then
    if command -v sha256sum >/dev/null 2>&1; then
      echo "${SHA}  ${ARCHIVE}" | sha256sum -c -
    else
      echo "${SHA}  ${ARCHIVE}" | shasum -a 256 -c -
    fi
  fi

  mkdir -p "${TC_DIR}"
  tar -xzf "$ARCHIVE" -C "${TC_DIR}"
  chmod 755 "${TC_DIR}/blood"
  rm -f "$ARCHIVE"
fi

if [ -n "${GITHUB_PATH:-}" ]; then
  echo "${TC_DIR}" >> "${GITHUB_PATH}"
else
  mkdir -p "$HOME/.blood/bin"
  ln -sf "${TC_DIR}/blood" "$HOME/.blood/bin/blood"
fi
if [ -n "${GITHUB_ENV:-}" ]; then
  echo "BLOOD_CC=$(command -v clang)" >> "${GITHUB_ENV}"
fi

"${TC_DIR}/blood" --version
