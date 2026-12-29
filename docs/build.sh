#!/bin/sh
# Build the offline handbook and the Meter reference from this checkout.
set -eu
cd "$(dirname "$0")/.."
blood build -o bloody-docs
./bloody-docs lint --no-watch .
./bloody-docs lint --no-watch examples/meter
mkdir -p docs/site
./bloody-docs build --format bundle --no-watch -o docs/site/bloody-docs.docs.json
cp docs/site/bloody-docs.docs.json ./bloody-docs.docs.json
./bloody-docs build examples/meter --format bundle --no-watch -o docs/site/meter.docs.json
cp docs/llms.txt docs/site/
cp docs/api.md docs/site/api.md
./bloody-docs build docs/site/api.md --format html --template docs/handbook.html --no-watch -o docs/site/api.html
./bloody-docs build examples/meter --no-watch -o docs/site/meter.md
./bloody-docs build examples/meter --format json --no-watch -o docs/site/meter.json
./bloody-docs build docs/site/meter.md --format html --no-watch -o docs/site/meter.html
cp docs/assets/bloody-docs.png docs/site/
./bloody-docs build docs/guide.md --format html --template docs/handbook.html --no-watch -o docs/site/index.html
./bloody-docs build docs/features.md --format html --template docs/handbook.html --no-watch -o docs/site/features.html
(cd docs/site && zip -q -FS bloody-docs-handbook.zip llms.txt bloody-docs.docs.llms.txt meter.docs.llms.txt bloody-docs.docs.json meter.docs.json index.html features.html api.html api.md meter.html meter.json meter.md bloody-docs.png)
echo 'Open docs/site/index.html'
