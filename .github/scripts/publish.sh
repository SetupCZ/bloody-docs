#!/usr/bin/env bash
set -euo pipefail

tag="v$VERSION"
(cd release && sha256sum -c SHA256SUMS)

# Re-running a failed verification must never replace a release or move a tag.
refs=$(gh api "repos/$GITHUB_REPOSITORY/git/matching-refs/tags/$tag" \
  --jq ".[] | select(.ref == \"refs/tags/$tag\") | .object.sha")
if [[ -n "$refs" ]]; then
  if [[ "$refs" != "$GITHUB_SHA" ]]; then
    echo "::error::$tag already points to a different commit"
    exit 1
  fi
  gh release view "$tag" --json isDraft,isPrerelease | jq -e '(.isDraft or .isPrerelease) | not'
else
  gh release create "$tag" release/* --target "$GITHUB_SHA" \
    --generate-notes --title "Bloody Docs $VERSION" --latest
fi

gh release download "$tag" --dir "$RUNNER_TEMP/published"
cmp release/SHA256SUMS "$RUNNER_TEMP/published/SHA256SUMS"
(cd "$RUNNER_TEMP/published" && sha256sum -c SHA256SUMS)
