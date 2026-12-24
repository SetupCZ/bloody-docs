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
                '  Default: download and build SetupCZ/bloody-docs main.' \
                '  BLOODY_DOCS_BIN_DIR sets the install directory (default: ~/.local/bin).'
            return
            ;;
        ''|--local) ;;
        *) die 'Usage: sh install.sh [--local]' ;;
    esac
    [ "$#" -le 1 ] || die 'Usage: sh install.sh [--local]'
    command -v blood >/dev/null 2>&1 ||
        die 'Install Blood and its native build tools first. Tested with Blood 0.0.20: https://github.com/anomalyco/blood'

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
        src=$PWD
    else
        printf '%s\n' 'Downloading Bloody Docs from GitHub…'
        src=$work/src
        mkdir "$src"
        curl -fsSL https://github.com/SetupCZ/bloody-docs/archive/refs/heads/main.tar.gz \
            -o "$work/source.tar.gz" || die 'Download failed. For a private checkout, run sh install.sh --local.'
        tar -xzf "$work/source.tar.gz" -C "$src" --strip-components=1
    fi

    printf '%s\n' 'Building Bloody Docs…'
    (cd "$src" && blood build -o "$work/bloody-docs")
    mkdir -p "$bin_dir"
    staged=$(mktemp "$bin_dir/.bloody-docs.XXXXXXXX")
    cp "$work/bloody-docs" "$staged"
    chmod 755 "$staged"
    mv -f "$staged" "$dest"
    staged=
    printf 'Installed %s\n' "$dest"
    case ":${PATH-}:" in
        *":$bin_dir:"*) ;;
        *) printf 'Add %s to PATH to run bloody-docs by name.\n' "$bin_dir" ;;
    esac
}

install_bloody_docs "$@"
