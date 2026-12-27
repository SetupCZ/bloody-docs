# Bloody Docs

Turn Blood signatures and `///` comments into searchable HTML, Markdown and offline docs for developers and agents.

## Install

[Prebuilt binaries](https://github.com/SetupCZ/bloody-docs/releases/latest) for macOS (Apple silicon) and Linux (x86-64, ARM64):

```sh
export PATH="$HOME/.local/bin:$PATH"
curl -fsSL https://raw.githubusercontent.com/SetupCZ/bloody-docs/main/install.sh | sh
```

## Read a library offline

Try it on this handbook. No Blood compiler required.

```sh
curl -fsSLO https://setupcz.github.io/bloody-docs/bloody-docs.docs.json
bloody-docs guide bloody-docs list
bloody-docs guide bloody-docs api/build
```

Add `--json` to any reader command for structured output.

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

### Publish a bundle

```sh
bloody-docs build --format bundle --no-watch
bloody-docs guide docs.json list
```

Share `docs.json` with your release. It includes the public API, README and top-level `docs/*.md` guides. Prefix drafts with `_`.

## CLI and integration

[Handbook](https://setupcz.github.io/bloody-docs/) · [Commands and JSON](https://setupcz.github.io/bloody-docs/api.html) · [Tags](docs/guide.md#tag-reference) · [Blood features](docs/features.md) · [CI](docs/guide.md#check-a-package-in-ci)

Example output for [Meter](examples/meter/lib.blood), a sample Blood library that reads sensor data:

[![Meter API showing the required sensor and possible failure](docs/assets/reference.png)](https://setupcz.github.io/bloody-docs/meter.html)

<details>
<summary>Install options and development</summary>

- Rerun the installer to update. Remove `~/.local/bin/bloody-docs` to uninstall.
- Set `BLOODY_DOCS_BIN_DIR` to change the destination. Add it to your shell’s `PATH`.
- From a checkout: `sh install.sh --local` builds from source. Run `blood test` to test.
- `sh docs/build.sh` builds the handbook at `docs/site/index.html`. See [Architecture](ARCHITECTURE.md).

</details>
