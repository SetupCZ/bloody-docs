#!/bin/sh
# Keep the entry point last: a truncated download must not start installation.
set -eu

die() {
    printf 'bloody-docs: %s\n' "$*" >&2
    exit 1
}

install_bloody_docs() {
    case "${1-}" in
        -h|--help)
            printf '%s\n' 'Usage: sh install.sh [--local]' \
                '  --local  Build the Bloody Docs checkout in the current directory.' \
                '  Default: download the prebuilt Bloody Docs release.' \
                '  BLOODY_DOCS_BIN_DIR sets the install directory (default: ~/.local/bin).'
            return
            ;;
        ''|--local) ;;
        *) die 'Usage: sh install.sh [--local]' ;;
    esac
    [ "$#" -le 1 ] || die 'Usage: sh install.sh [--local]'

    bin_dir=${BLOODY_DOCS_BIN_DIR:-"$HOME/.local/bin"}
    case "$bin_dir" in
        /*) ;;
        *) bin_dir=$PWD/$bin_dir ;;
    esac
    dest=$bin_dir/bloody-docs
    [ ! -d "$dest" ] || die "$dest is a directory"
    work=$(mktemp -d "${TMPDIR:-/tmp}/bloody-docs.XXXXXXXX")
    staged=
    trap 'rm -rf "$work"; if [ -n "$staged" ]; then rm -f "$staged"; fi' EXIT
    trap 'exit 1' HUP INT TERM

    if [ "${1-}" = --local ]; then
        [ -f package.blood ] && [ -f main.blood ] && [ -f parser.blood ] ||
            die 'Run --local from the root of the Bloody Docs checkout.'
        blood build -o "$work/bloody-docs"
    else
        host=$(uname -s)-$(uname -m)
        case "$host" in
            Darwin-arm64) platform=macos-arm64 ;;
            Linux-x86_64) platform=linux-x86_64 ;;
            Linux-aarch64|Linux-arm64) platform=linux-arm64 ;;
            *) die "No binary for $host. From a checkout, run sh install.sh --local." ;;
        esac
        asset=bloody-docs-$platform
        url=https://github.com/SetupCZ/bloody-docs/releases/latest/download
        printf 'Downloading Bloody Docs for %s…\n' "$platform"
        curl -fsSL "$url/$asset" -o "$work/bloody-docs"
        curl -fsSL "$url/SHA256SUMS" -o "$work/SHA256SUMS"
        expected=$(awk -v file="$asset" '$2 == file { print $1 }' "$work/SHA256SUMS")
        if command -v sha256sum >/dev/null 2>&1; then
            actual=$(sha256sum < "$work/bloody-docs")
        else
            actual=$(shasum -a 256 < "$work/bloody-docs")
        fi
        [ "${actual%% *}" = "$expected" ] || die "Checksum mismatch for $asset"
    fi

    mkdir -p "$bin_dir"
    staged=$(mktemp "$bin_dir/.bloody-docs.XXXXXXXX")
    cp "$work/bloody-docs" "$staged"
    chmod 755 "$staged"
    mv -f "$staged" "$dest"
    staged=
    printf 'Installed %s\n' "$dest"
    command -v blood >/dev/null 2>&1 ||
        printf '%s\n' 'To document a Blood package, install Blood: https://github.com/anomalyco/blood#get-started'
    case ":${PATH-}:" in
        *":$bin_dir:"*) ;;
        *) printf 'Add %s to PATH to run bloody-docs by name.\n' "$bin_dir" ;;
    esac
}

install_bloody_docs "$@"
