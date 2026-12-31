#!/usr/bin/env bash
set -euo pipefail

assets=(bloody-{docs,reader}-{linux-arm64,linux-x86_64,macos-arm64}
        {bloody-docs,meter}.docs.{json,llms.txt} cli.{md,json} bloody-docs-handbook.zip)
(
  cd release
  diff -u <(printf '%s\n' "${assets[@]}" | sort) <(printf '%s\n' * | sort)
  jq -e --arg v "$VERSION" '.package.version == $v' bloody-docs.docs.json
  printf '%s\n' "${assets[@]}" | LC_ALL=C sort | xargs sha256sum > SHA256SUMS
  sha256sum -c SHA256SUMS
)

# Exercise the real installer against the staged files, before creating a tag.
case "$(uname -s)-$(uname -m)" in
  Darwin-arm64) platform=macos-arm64 ;;
  Linux-x86_64) platform=linux-x86_64 ;;
  Linux-aarch64|Linux-arm64) platform=linux-arm64 ;;
  *) exit 1 ;;
esac
bin="$RUNNER_TEMP/installed"
sed "s|https://github.com/SetupCZ/bloody-docs/releases/latest/download|file://$PWD/release|" \
  install.sh > "$RUNNER_TEMP/staged-install.sh"
BLOODY_DOCS_BIN_DIR="$bin" sh "$RUNNER_TEMP/staged-install.sh"
cmp "$bin/bloody-docs" "release/bloody-docs-$platform"
cmp "$bin/bloody-reader" "release/bloody-reader-$platform"
cmp "$bin/bloody-docs.docs.json" release/bloody-docs.docs.json
"$bin/bloody-docs" build docs/api.md --reader -o "$RUNNER_TEMP/export"
"$RUNNER_TEMP/export/api" show api/serve --json | jq -e '.id == "api/serve"'
"$bin/bloody-reader" show release/meter.docs.json meter.sample --json | jq -e '.symbol.name == "meter.sample"'
