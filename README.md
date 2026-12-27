# Bloody Docs

Publish Blood documentation that developers and their agents can query offline. Start with public signatures and plain `///` comments.

## Install

Download the [prebuilt binary](https://github.com/SetupCZ/bloody-docs/releases/latest) for macOS (Apple silicon) or Linux (x86-64 or ARM64):

```sh
export PATH="$HOME/.local/bin:$PATH"
curl -fsSL https://raw.githubusercontent.com/SetupCZ/bloody-docs/main/install.sh | sh
```

## Read a library offline

Download the Meter example once. Run these commands in the same directory, even without Blood installed:

```sh
curl -fsSLO https://setupcz.github.io/bloody-docs/meter.docs.json
bloody-docs guide meter
bloody-docs guide meter validation
bloody-docs map meter meter.sample
bloody-docs show meter.sample
bloody-docs search meter "invalid reading" --json
```

Try `bloody-docs show meter.sample --json`. The signature tells you it needs `Sensor`. The `@needs` description explains why: the function reads one raw value, and `Fixed` supplies a repeatable result for tests.

## Quickstart

Bloody Docs uses [Blood](https://github.com/anomalyco/blood#get-started) on your `PATH` to read package signatures. From the directory containing `package.blood`, run:

```sh
bloody-docs serve
```

Open [127.0.0.1:8080](http://127.0.0.1:8080/). Save a `.blood` file to refresh the preview. Press **Ctrl+C** to stop.

To save the reference as Markdown, run `bloody-docs build --no-watch`. This writes or replaces `index.md`.

No package handy? [Explore the Meter example](https://setupcz.github.io/bloody-docs/meter.html) or [start a new library](https://setupcz.github.io/bloody-docs/#document-a-function).

### Write docs

Paste this function below the `namespace` line in a library. The signature gives the type; the comment explains where counting starts and what happens on an empty shelf.

```blood
/// Read a title by its zero-based position on the shelf.
/// An empty shelf or an index past the last book raises `NotFound`.
pub fn title_at(titles: Vec<str>, index: u64) -> str fails { NotFound } {
    let .Some(title) = titles.get_cloned(index) else { fail NotFound {} }
    title
}
```

Search the preview for `zero-based`. Tags are optional. Use them when you want a separate field for a parameter, service, failure or example.

### Publish a bundle

```sh
bloody-docs build --format bundle --no-watch
```

Share `docs.json` alongside your release. It includes the package version, public API, `README.md` and top-level `docs/*.md` files. Prefix drafts in `docs/` with `_` to exclude them. Try `bloody-docs guide docs.json` before publishing.

## CLI and integration

[Public API: commands, JSON and the Blood parser](https://setupcz.github.io/bloody-docs/api.html)

| Command | Result |
| --- | --- |
| `bloody-docs build` | Markdown in `index.md` |
| `bloody-docs build --format html` | Searchable, offline `index.html` |
| `bloody-docs build --format json` | Symbol data in `api.json` |
| `bloody-docs lint` | Errors with source locations and suggested fixes |
| `bloody-docs serve` | Live HTML preview on port 8080 |

`build`, `lint` and `serve` **watch by default**. Reader commands run once. Add `--no-watch` to make `build` or `lint` exit after one pass. With `serve`, it keeps the server running with a fixed preview.

[Handbook](https://setupcz.github.io/bloody-docs/) · [All ten tags](docs/guide.md#tag-reference) · [Blood features](docs/features.md) · [CI](docs/guide.md#check-a-package-in-ci) · [Troubleshooting](docs/guide.md#troubleshooting)

[![Meter sample showing the required sensor and the OutOfRange failure.](docs/assets/reference.png)](https://setupcz.github.io/bloody-docs/meter.html)

<details>
<summary>Install from source, update, or uninstall</summary>

The [installer](install.sh) downloads the latest release, verifies its SHA-256 checksum and installs to `~/.local/bin`. Add `export PATH="$HOME/.local/bin:$PATH"` to your shell profile if needed. Tested with Blood 0.0.20.

From a checkout, run `sh install.sh --local` to build the local source.

Set `BLOODY_DOCS_BIN_DIR` to choose another directory:

```sh
BLOODY_DOCS_BIN_DIR="$HOME/bin" sh install.sh --local
```

To update, rerun the one-line install or pull the latest changes in your
checkout and rerun `sh install.sh --local`. A failed build leaves the previous
executable in place. To uninstall, remove the installed `bloody-docs` executable.

</details>

<details>
<summary>Try Meter or build the handbook from a checkout</summary>

```sh
blood build -o bloody-docs
./bloody-docs build examples/meter --no-watch -o sample.md
./bloody-docs build sample.md --format html --no-watch -o sample.html
```

Open `sample.html` and search for `reject invalid percentages` to reproduce the screenshot. Compare [the source](examples/meter/lib.blood) with `sample.md`.

Run `blood test` for the test suite. Run `sh docs/build.sh` to generate the guides, API references and offline ZIP with the checkout’s Bloody Docs CLI. Open `docs/site/index.html`. See [Architecture](ARCHITECTURE.md) for compiler compatibility.

</details>
