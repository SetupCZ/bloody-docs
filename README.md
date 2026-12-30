# <img src="docs/assets/bloody-docs.png" width="48" alt=""> Bloody Docs

Turn Blood signatures and `///` comments into searchable HTML, Markdown and offline docs for developers and agents.

## Install

Paste this prompt into your coding agent:

```text
Set up Bloody Docs using https://setupcz.github.io/bloody-docs/#manual-setup
Then run `bloody-docs guide` to verify the installation.
```

[Manual setup](https://setupcz.github.io/bloody-docs/#manual-setup) · macOS (Apple silicon) and Linux (x86-64, ARM64)

## Read a library offline

Bloody Docs includes its own offline handbook. Try it without the Blood compiler:

```sh
bloody-docs guide
bloody-docs guide api
bloody-docs guide cli/build
bloody-docs search "examples" --json
```

Reader commands default to terminal output (`--format=tty`). Use `--format=md` for Markdown or `--json` (short for `--format=json`) for structured output.

## Quickstart

With [Blood](https://github.com/anomalyco/blood#get-started) on your `PATH`, run this beside `package.blood`:

```sh
bloody-docs serve
```

Open [127.0.0.1:8080](http://127.0.0.1:8080/). Save a `.blood` file to refresh. Press Ctrl+C to stop.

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
bloody-docs guide list --bundle docs.json
```

Share `docs.json` and `llms.txt` with your release. The bundle includes the public API, README and top-level `docs/*.md` guides. Prefix drafts with `_`.

Bundle and reader builds generate `llms.txt` with a link to the bundle and offline queries. To write your own index, replace the generated file, including its final comment.

### Build documentation

Run `bloody-docs build` to generate Markdown, HTML, JSON, an offline bundle and `llms.txt` in `docs/site/`. Bloody Docs discovers the public API, the CLI or both. Add `--watch` to rebuild on save.

Use `--target api` or `--target cli` to narrow the content. Directory builds keep the JSON references, offline bundle and `llms.txt` even with `--format=md` or `--format=html`. [See the CLI example](docs/api.md#generate-a-cli-reference).

## CLI and integration

[Handbook](https://setupcz.github.io/bloody-docs/) · [Commands and JSON](https://setupcz.github.io/bloody-docs/api.html) · [Tags](docs/guide.md#tag-reference) · [Blood features](docs/features.md) · [CI](docs/guide.md#check-a-package-in-ci)

Example output for [Meter](examples/meter/lib.blood), a sample Blood library that reads sensor data:

[![Meter API showing the required sensor and possible failure](docs/assets/reference.png)](https://setupcz.github.io/bloody-docs/meter.html)

<details>
<summary>Install options and development</summary>

- Rerun the installer to update. Remove `bloody-docs` and `bloody-docs.docs.json` from `~/.local/bin` to uninstall.
- Set `BLOODY_DOCS_BIN_DIR` to change the destination. Add it to your shell’s `PATH`.
- From a checkout: `sh install.sh --local` builds from source. Run `blood test` to test.
- Run `blood pkg fetch`, `blood build -o bloody-docs`, then `./bloody-docs build` to build this handbook at `docs/site/index.html`. See the [build definition](bloody-docs.json) and [CLI reference](https://setupcz.github.io/bloody-docs/cli.html).

</details>
