#!/bin/sh
# Build the offline handbook and both live references from this checkout.
set -eu
cd "$(dirname "$0")/.."
blood build -o bloody-docs
./bloody-docs lint --no-watch .
./bloody-docs lint --no-watch examples/folio
./bloody-docs lint --no-watch examples/meter
mkdir -p docs/site
cp docs/api.md docs/site/api.md
./bloody-docs build examples/folio --no-watch -o docs/site/folio.md
./bloody-docs build docs/site/api.md --format html --template docs/handbook.html --no-watch -o docs/site/api.html
./bloody-docs build --format html --no-watch docs/site/folio.md -o docs/site/folio.html
./bloody-docs build examples/meter --no-watch -o docs/site/meter.md
./bloody-docs build examples/meter --format json --no-watch -o docs/site/meter.json
./bloody-docs build docs/site/meter.md --format html --no-watch -o docs/site/meter.html
cp docs/assets/bloody-docs.png docs/site/
./bloody-docs build docs/guide.md --format html --template docs/handbook.html --no-watch -o docs/site/index.html
./bloody-docs build docs/features.md --format html --template docs/handbook.html --no-watch -o docs/site/features.html
(cd docs/site && zip -q bloody-docs-handbook.zip index.html features.html api.html api.md folio.html folio.md meter.html meter.json meter.md bloody-docs.png)
echo 'Open docs/site/index.html'
