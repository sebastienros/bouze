#!/bin/sh
# Installs bouze on Linux (x64, arm64) and macOS (arm64) from GitHub Releases:
# downloads the platform archive, verifies its SHA-256 checksum, extracts to
# <install dir>/<version>, and links <install dir>/bin to the current version.
#
#   curl -fsSL https://github.com/sebastienros/bouze/releases/latest/download/install.sh | sh
#   curl -fsSL https://github.com/sebastienros/bouze/releases/latest/download/install.sh | sh -s -- --version 0.1.0
#
# Run with --help for all options.

set -eu

REPO="sebastienros/bouze"
PROFILE_MARKER="# Added by the bouze installer"

usage() {
    cat <<'EOF'
Installs bouze, or updates it in place.

Usage: install.sh [options]

Options:
      --version <version>  install this version (e.g. 0.1.0 or v0.1.0; default: latest release)
      --install-dir <dir>  where to install (default: $BOUZE_INSTALL_DIR, or ~/.bouze)
      --no-modify-path     do not add <install dir>/bin to PATH in the shell profile
      --base-url <url>     download archives and SHA256SUMS.txt from this URL instead of GitHub Releases
      --uninstall          remove bouze and what the installer added to the shell profile
  -h, --help               show this help
EOF
}

say() { printf '%s\n' "$*"; }
fail() { printf 'install.sh: %s\n' "$*" >&2; exit 1; }

version=""
install_dir="${BOUZE_INSTALL_DIR:-}"
modify_path=1
base_url=""
uninstall=0

while [ $# -gt 0 ]; do
    case "$1" in
        --version) [ $# -ge 2 ] || fail "--version needs a value"; version="$2"; shift ;;
        --version=*) version="${1#*=}" ;;
        --install-dir) [ $# -ge 2 ] || fail "--install-dir needs a value"; install_dir="$2"; shift ;;
        --install-dir=*) install_dir="${1#*=}" ;;
        --no-modify-path) modify_path=0 ;;
        --base-url) [ $# -ge 2 ] || fail "--base-url needs a value"; base_url="$2"; shift ;;
        --base-url=*) base_url="${1#*=}" ;;
        --uninstall) uninstall=1 ;;
        -h|--help) usage; exit 0 ;;
        *) fail "unknown option '$1' (see --help)" ;;
    esac
    shift
done

[ -n "$install_dir" ] || install_dir="$HOME/.bouze"
case "$install_dir" in
    /*) ;;
    *) install_dir="$(pwd)/$install_dir" ;;
esac
bin_dir="$install_dir/bin"

# --- downloads ---

if command -v curl >/dev/null 2>&1; then
    downloader=curl
elif command -v wget >/dev/null 2>&1; then
    downloader=wget
else
    downloader=""
fi

fetch() {
    case "$downloader" in
        curl) curl -fsSL --retry 3 --proto '=https,http' -o "$2" "$1" ;;
        wget) wget -q --tries=3 -O "$2" "$1" ;;
        *) fail "curl or wget is required" ;;
    esac
}

resolve_latest_version() {
    latest_url="https://github.com/$REPO/releases/latest"
    tag=""
    case "$downloader" in
        curl)
            eff="$(curl -fsSLI -o /dev/null -w '%{url_effective}' --retry 3 "$latest_url" 2>/dev/null || true)"
            case "$eff" in
                */releases/tag/*) tag="${eff##*/releases/tag/}" ;;
            esac
            ;;
        wget)
            eff="$(wget --max-redirect=0 "$latest_url" 2>&1 | sed -n 's/^[[:space:]]*[Ll]ocation:[[:space:]]*//p' | tr -d '\r' | head -n 1 || true)"
            case "$eff" in
                */releases/tag/*) tag="${eff##*/releases/tag/}" ;;
            esac
            ;;
        *) fail "curl or wget is required" ;;
    esac
    tag="${tag%%\?*}"
    tag="${tag%%\#*}"
    tag="${tag#v}"
    [ -n "$tag" ] || fail "cannot determine the latest bouze release from $latest_url (pass --version <version>)"
    printf '%s\n' "$tag"
}

verify_sha256() {
    file="$1"
    expected="$2"
    if command -v sha256sum >/dev/null 2>&1; then
        actual="$(sha256sum "$file" | awk '{print $1}')"
    elif command -v shasum >/dev/null 2>&1; then
        actual="$(shasum -a 256 "$file" | awk '{print $1}')"
    elif command -v openssl >/dev/null 2>&1; then
        actual="$(openssl dgst -sha256 "$file" | awk '{print $NF}')"
    else
        fail "sha256sum, shasum, or openssl is required to verify the download"
    fi
    [ "$actual" = "$expected" ] || fail "SHA-256 mismatch for $(basename "$file"): expected $expected, got $actual"
}

# --- platform ---

detect_rid() {
    case "$(uname -s)" in
        Linux) os=linux ;;
        Darwin) os=osx ;;
        MINGW*|MSYS*|CYGWIN*) fail "use install.ps1 on Windows (win-x64): irm https://github.com/$REPO/releases/latest/download/install.ps1 | iex" ;;
        *) fail "unsupported operating system $(uname -s): bouze ships prebuilt binaries for Linux (x64, arm64), macOS (arm64), and Windows (x64 via install.ps1)" ;;
    esac
    case "$(uname -m)" in
        x86_64|amd64) arch=x64 ;;
        aarch64|arm64) arch=arm64 ;;
        *) fail "unsupported architecture $(uname -m): bouze ships for x64 (Linux) and arm64 (Linux, macOS)" ;;
    esac
    # An x64 shell under Rosetta on Apple silicon: use the native arm64 build.
    if [ "$os" = osx ] && [ "$arch" = x64 ] && [ "$(sysctl -n sysctl.proc_translated 2>/dev/null || true)" = 1 ]; then
        arch=arm64
    fi
    if [ "$os" = osx ] && [ "$arch" = x64 ]; then
        fail "Intel macOS (osx-x64) is not supported: bouze ships prebuilt binaries for Apple silicon macOS (osx-arm64) and Linux (linux-x64, linux-arm64)"
    fi
    if [ "$os" = linux ]; then
        if ls /lib/ld-musl-* >/dev/null 2>&1 || (ldd --version 2>&1 || true) | grep -qi musl; then
            fail "musl-based Linux distributions (Alpine) are not supported: bouze ships for glibc"
        fi
    fi
    printf '%s-%s\n' "$os" "$arch"
}

# --- shell profile ---

profile_file() {
    case "$(basename "${SHELL:-sh}")" in
        zsh) printf '%s\n' "${ZDOTDIR:-$HOME}/.zshrc" ;;
        bash)
            if [ "$(uname -s)" != Darwin ]; then
                printf '%s\n' "$HOME/.bashrc"
            elif [ ! -f "$HOME/.bash_profile" ] && [ ! -f "$HOME/.bash_login" ] && [ -f "$HOME/.profile" ]; then
                printf '%s\n' "$HOME/.profile"
            elif [ ! -f "$HOME/.bash_profile" ] && [ -f "$HOME/.bash_login" ]; then
                printf '%s\n' "$HOME/.bash_login"
            else
                printf '%s\n' "$HOME/.bash_profile"
            fi ;;
        fish) printf '%s\n' "${XDG_CONFIG_HOME:-$HOME/.config}/fish/conf.d/bouze.fish" ;;
        *) printf '%s\n' "$HOME/.profile" ;;
    esac
}

profile_path() {
    case "$bin_dir" in
        "$HOME"/*) printf '%s\n' "\$HOME${bin_dir#"$HOME"}" ;;
        *) printf '%s\n' "$bin_dir" ;;
    esac
}

add_to_path() {
    case ":${PATH:-}:" in
        *":$bin_dir:"*) return 0 ;;
    esac
    profile="$(profile_file)"
    if [ "$modify_path" = 0 ]; then
        say "Add $bin_dir to PATH to run bouze, for instance in $profile."
        return 0
    fi
    if [ -f "$profile" ] && grep -qF "$PROFILE_MARKER" "$profile"; then
        say "$profile already adds $bin_dir to PATH: open a new shell to run bouze."
        return 0
    fi
    mkdir -p "$(dirname "$profile")"
    case "$profile" in
        *.fish) line="fish_add_path -g \"$(profile_path)\"" ;;
        *) line="export PATH=\"$(profile_path):\$PATH\"" ;;
    esac
    printf '\n%s\n%s\n' "$PROFILE_MARKER" "$line" >> "$profile"
    say "Added to $profile:"
    say "  $line"
    say "Open a new shell to run bouze, or run that line in this one."
}

remove_from_path() {
    for profile in "${ZDOTDIR:-$HOME}/.zshrc" "$HOME/.bashrc" "$HOME/.bash_profile" "$HOME/.bash_login" "$HOME/.profile" \
        "${XDG_CONFIG_HOME:-$HOME/.config}/fish/conf.d/bouze.fish"; do
        if [ ! -f "$profile" ] || ! grep -qF "$PROFILE_MARKER" "$profile"; then
            continue
        fi
        awk -v marker="$PROFILE_MARKER" '
            skip { skip = 0; next }
            $0 == marker { skip = 1; held = 0; next }
            held { print ""; held = 0 }
            $0 == "" { held = 1; next }
            { print }
            END { if (held) print "" }' "$profile" > "$profile.bouze-tmp"
        if [ -s "$profile.bouze-tmp" ]; then
            cat "$profile.bouze-tmp" > "$profile"
        else
            rm -f "$profile"
        fi
        rm -f "$profile.bouze-tmp"
        say "Removed bouze from PATH in $profile."
    done
}

# --- install ---

version_folders() {
    for folder in "$install_dir"/*/; do
        folder="${folder%/}"
        [ -d "$folder" ] && [ ! -L "$folder" ] && [ -f "$folder/bouze" ] && basename "$folder"
    done
    return 0
}

do_uninstall() {
    [ -d "$install_dir" ] || { say "bouze is not installed in $install_dir."; remove_from_path; return 0; }
    [ -L "$bin_dir" ] && rm -f "$bin_dir"
    for name in $(version_folders); do
        rm -rf "${install_dir:?}/$name"
    done
    rmdir "$install_dir" 2>/dev/null || say "Kept $install_dir, which has other files."
    remove_from_path
    say "bouze was uninstalled from $install_dir."
}

tmp="$(mktemp -d 2>/dev/null || mktemp -d -t bouze)"
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT TERM

if [ "$uninstall" = 1 ]; then
    do_uninstall
    exit 0
fi

command -v tar >/dev/null 2>&1 || fail "tar is required to extract the release archive"

rid="$(detect_rid)"

if [ -n "$version" ]; then
    found_version="${version#v}"
else
    [ -z "$base_url" ] || fail "--version is required when --base-url is set"
    found_version="$(resolve_latest_version)"
fi

if [ -n "$base_url" ]; then
    download_base="${base_url%/}"
else
    download_base="https://github.com/$REPO/releases/download/v$found_version"
fi

archive_name="bouze-$found_version-$rid.tar.gz"
target="$install_dir/$found_version"

if [ -f "$target/bouze" ] && "$target/bouze" --version >/dev/null 2>&1; then
    say "bouze $found_version ($rid) is already installed."
else
    say "Downloading bouze $found_version ($rid)..."
    fetch "$download_base/$archive_name" "$tmp/$archive_name" \
        || fail "cannot download $download_base/$archive_name"
    fetch "$download_base/SHA256SUMS.txt" "$tmp/SHA256SUMS.txt" \
        || fail "cannot download $download_base/SHA256SUMS.txt"

    expected_sha="$(awk -v f="$archive_name" '{ gsub(/^\*/, "", $2); if ($2 == f) { print $1; exit } }' "$tmp/SHA256SUMS.txt")"
    [ -n "$expected_sha" ] || fail "no SHA-256 entry for $archive_name in SHA256SUMS.txt"
    verify_sha256 "$tmp/$archive_name" "$expected_sha"

    mkdir -p "$tmp/extract"
    tar -xzf "$tmp/$archive_name" -C "$tmp/extract" || fail "cannot extract $archive_name"

    tool_bin="$(find "$tmp/extract" -type f -name bouze | head -n 1)"
    [ -n "$tool_bin" ] || fail "archive $archive_name does not contain a bouze executable"
    tool_dir="$(dirname "$tool_bin")"
    chmod +x "$tool_bin"
    "$tool_bin" --version >/dev/null 2>&1 || fail "the downloaded bouze does not run ($tool_bin --version failed)"

    mkdir -p "$install_dir"
    rm -rf "$target" "$target.tmp"
    cp -R "$tool_dir" "$target.tmp"
    mv "$target.tmp" "$target"
fi

previous=""
if [ -L "$bin_dir" ]; then
    previous="$(basename "$(readlink "$bin_dir")")"
elif [ -e "$bin_dir" ]; then
    fail "$bin_dir exists and is not a link the installer made"
fi
if [ "$previous" != "$found_version" ]; then
    ln -sfn "$found_version" "$bin_dir"
    for name in $(version_folders); do
        if [ "$name" != "$found_version" ] && [ "$name" != "$previous" ]; then
            rm -rf "${install_dir:?}/$name"
        fi
    done
fi

say "$("$bin_dir/bouze" --version) is installed in $target, linked from $bin_dir."
add_to_path
