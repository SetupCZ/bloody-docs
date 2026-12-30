## Install

Follow [manual setup](./index.html#manual-setup), then run `bloody-reader guide list`.
The installer includes the handbook. Reading a bundle works offline without Blood.
Markdown builds work without Blood. Documenting a Blood package requires the [Blood compiler](https://github.com/anomalyco/blood#readme).

## Working with an agent

Use the [CLI reference](./cli.md) for flags and defaults, or [workflows and JSON](./api.md) for examples.
Run `bloody-reader guide list` to find guides. Read `bloody-reader guide api` for the whole workflow or `bloody-reader guide api/build` for one section.
Check `package.version` before using a signature. Read `symbol.sig` for required
services and failures, then match `@needs` and `@fails` by name for explanations.
Missing comments do not imply missing requirements.

After editing documentation, run `bloody-docs lint`. On trusted
projects, add `--examples` to run the documented Blood examples.

## Checked examples

- [Query Meter](./meter.docs.json): run `bloody-reader show ./meter.docs.json meter.sample --json` to see the required `Sensor` service and possible `OutOfRange` failure.
- [Read a sensor with Meter](./meter.md#meter.sample): provide a service and handle a failed reading.
- [Meter offline queries](./meter.docs.llms.txt): explore the teaching library separately.
