#!/bin/sh
# Build the offline handbook and both live references from this checkout.
set -eu
cd "$(dirname "$0")/.."
command -v pandoc >/dev/null || { echo 'Install Pandoc to build the handbook.' >&2; exit 1; }
blood build -o bloody-docs
./bloody-docs lint --no-watch .
./bloody-docs lint --no-watch examples/folio
./bloody-docs lint --no-watch examples/meter
mkdir -p docs/site
./bloody-docs build . --no-watch -o docs/site/api.md
./bloody-docs build examples/folio --no-watch -o docs/site/folio.md
./bloody-docs build --format html --no-watch docs/site/api.md -o docs/site/api.html
./bloody-docs build --format html --no-watch docs/site/folio.md -o docs/site/folio.html
./bloody-docs build examples/meter --no-watch -o docs/site/meter.md
./bloody-docs build examples/meter --format json --no-watch -o docs/site/meter.json
./bloody-docs build docs/site/meter.md --format html --no-watch -o docs/site/meter.html
cp docs/assets/bloody-docs.png docs/site/
colors=$(mktemp)
trap 'rm -f "$colors"' EXIT
sed -n '/<style id="bloody-docs-syntax">/,/<\/script>/p' docs/site/api.html > "$colors"
test -s "$colors"
pandoc docs/guide.md --from=gfm --to=html5 --standalone --toc --toc-depth=3 \
    --no-highlight --include-after-body="$colors" --template=docs/handbook.html -o docs/site/index.html
pandoc docs/features.md --from=gfm --to=html5 --standalone --toc --toc-depth=3 \
    --no-highlight --include-after-body="$colors" --template=docs/handbook.html \
    -V features=true -o docs/site/features.html
echo 'Open docs/site/index.html'
