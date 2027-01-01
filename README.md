# <img src="docs/assets/bloody-docs.png" width="48" alt=""> Bloody Docs

Turn a Markdown folder or a Blood package into a searchable offline CLI, HTML and JSON.

Use `bloody-docs` to build, lint and serve documentation. Use `bloody-reader` to read guides, browse IDs and search offline. A library can ship the reader under its own name.

## Install

Paste this prompt into your coding agent:

```text
Set up Bloody Docs using https://setupcz.github.io/bloody-docs/#manual-setup
Then run `bloody-reader guide` to verify the installation.
```

[Manual setup](https://setupcz.github.io/bloody-docs/#manual-setup) · macOS (Apple silicon) and Linux (x86-64, ARM64)

## Read a library offline

Bloody Docs includes its own offline handbook. Try it without the Blood compiler:

```sh
bloody-reader guide
bloody-reader guide api
bloody-reader guide cli/build
bloody-reader search "examples" --json
```

Reader commands default to terminal output (`--format=tty`). Use `--format=md` for Markdown or `--json` (short for `--format=json`) for structured output.

## Turn Markdown into a CLI

Given `manual/setup/install.md` with a `## Linux` section:

```sh
bloody-docs build manual --reader
./dist/manual guide list
./dist/manual map setup
./dist/manual show setup/install/linux
./dist/manual guide setup/install
./dist/manual guide setup/install/linux
./dist/manual search linux --json
```

Ship `dist/manual` and `dist/manual.docs.json` together. Building and reading Markdown guides works without the Blood compiler. [Guide IDs and exports](docs/api.md#build-from-markdown)

At an npm package root, `bloody-docs build` reads `README.md` and Markdown under `docs/`. To use TypeDoc output instead, run `bloody-docs build build/docs`.

For [Tab completion](docs/api.md#tab-completion) of topics and symbols, put `dist/` on `PATH` and run `eval "$(manual completion zsh)"` or `eval "$(manual completion bash)"`.

## Quickstart

With [Blood 0.0.30](https://github.com/anomalyco/blood/releases/tag/v0.0.30) on your `PATH`, run this beside `package.blood`:

```sh
bloody-docs serve
```

The preview opens at [127.0.0.1:8080](http://127.0.0.1:8080/). Use `--auto-open=disable` to skip opening the browser. Save a `.blood` file to refresh. Press Ctrl+C to stop.

### Build a workspace

Run `bloody-docs build` beside `workspace.blood`. Open `docs/site/index.html` to browse the declared packages. Each package gets its own reference and offline bundle. Use `bloody-docs build --package core` to rebuild one member. [Workspace outputs and selection](docs/api.md#build-a-workspace)

### Write docs

Put `///` above a public declaration. Explain what the signature leaves out:

```blood
/// Convert whole minutes to seconds.
/// @param minutes - Elapsed time, rounded down by the caller.
pub fn seconds(minutes: u64) -> u64 {
    minutes * 60
}
```

### Give your library its own docs command

Run `bloody-docs build --reader` in a library. For a package named `meter`, ship `dist/meter` and `dist/meter.docs.json` together. With that directory on `PATH`, readers can run:

```sh
meter guide
meter map
meter show meter.sample --json
meter search "invalid reading"
```

The executable targets the build machine’s OS and architecture. For a portable file, publish a bundle instead.

### Publish a bundle

```sh
bloody-docs build --bundle
bloody-reader guide list --bundle docs.json
```

Share `docs.json` and `llms.txt` with your release. The bundle includes the public API, README and top-level `docs/*.md` guides. Prefix drafts with `_`.

Bundle and reader builds generate `llms.txt` with a link to the bundle and offline queries. To write your own index, replace the generated file, including its final comment.

### Build documentation

Run `bloody-docs build` to generate Markdown, HTML, JSON, an offline bundle and `llms.txt` in `docs/site/`. Bloody Docs discovers the public API, the CLI or both. Add `--watch` to rebuild on save.

Default HTML pages follow your system’s light or dark theme. Label fenced code blocks with a language such as `ts`, `blood` or `json` for offline syntax highlighting.

Use `--target api` or `--target cli` to narrow the content. Directory builds keep the JSON references, offline bundle and `llms.txt` even with `--format=md` or `--format=html`. [See the CLI example](docs/api.md#generate-a-cli-reference).

## CLI and integration

[Handbook](https://setupcz.github.io/bloody-docs/) · [Released handbooks](https://setupcz.github.io/bloody-docs/versions/) · [Commands and JSON](https://setupcz.github.io/bloody-docs/api.html) · [Tags](docs/guide.md#tag-reference) · [Blood features](docs/features.md) · [CI](docs/guide.md#check-a-package-in-ci)

Example output for [Meter](examples/meter/lib.blood), a sample Blood library that reads sensor data:

<a href="https://setupcz.github.io/bloody-docs/meter.html">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/assets/reference-dark.png">
    <img src="docs/assets/reference.png" alt="Meter API showing the required sensor and possible failure">
  </picture>
</a>

<details>
<summary>Install options and development</summary>

- Remove `bloody-docs`, `bloody-reader` and `bloody-docs.docs.json` from `~/.local/bin` to uninstall.
- Set `BLOODY_DOCS_BIN_DIR` to change the destination. Add it to your shell’s `PATH`.
- From a checkout: `sh install.sh --local` builds from source. Run `blood test` to test.
- For local `--reader` exports, build the reader alongside the author tool with `blood build bloody_reader.main --release --opt z --lto full -o bloody-reader`.
- Run `blood pkg fetch`, `blood build -o bloody-docs`, then `./bloody-docs build` to build this handbook at `docs/site/index.html`. See the [build definition](bloody-docs.json) and [CLI reference](https://setupcz.github.io/bloody-docs/cli.html).
- To release, raise `version` in `package.blood` to a higher `MAJOR.MINOR.PATCH` and merge the PR into `main`. CI builds and tests the distribution on the PR, then publishes `vVERSION` from the merged commit. [Release workflow](ARCHITECTURE.md#release-and-deployment)

</details>
