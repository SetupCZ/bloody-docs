#!/bin/sh
# Build the offline handbook and both live references from this checkout.
set -eu
cd "$(dirname "$0")/.."
command -v pandoc >/dev/null || { echo 'Install Pandoc to build the handbook.' >&2; exit 1; }
blood build -o bloody-docs
./bloody-docs check --strict .
./bloody-docs check --strict examples/folio
mkdir -p docs/site
./bloody-docs generate . docs/site/api.md
./bloody-docs generate examples/folio docs/site/folio.md
./bloody-docs render docs/site/api.md docs/site/api.html
./bloody-docs render docs/site/folio.md docs/site/folio.html
cp docs/assets/bloody-docs.png docs/site/
colors=$(mktemp)
trap 'rm -f "$colors"' EXIT
sed -n '/<style id="bloody-docs-syntax">/,/<\/script>/p' docs/site/api.html > "$colors"
test -s "$colors"
pandoc docs/guide.md --from=gfm --to=html5 --standalone --toc --toc-depth=3 \
    --no-highlight --include-after-body="$colors" --template=docs/handbook.html -o docs/site/index.html
echo 'Open docs/site/index.html'
