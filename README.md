<p align="center">
  <img src="docs/assets/bloody-docs.png" width="144" height="144" alt="">
</p>

<h1 align="center">Bloody Docs</h1>

<p align="center">
  <strong>Generate Markdown API docs from Blood. Turn them into searchable HTML when you need it.</strong><br>
  Bloody Docs 0.1.0 · Tested with Blood 0.0.20
</p>

<p align="center">
  <a href="#install">Install</a> ·
  <a href="#quickstart">Quickstart</a> ·
  <a href="docs/guide.md#document-a-function">Write docs in Blood</a> ·
  <a href="docs/guide.md#generate-markdown">Generate Markdown</a> ·
  <a href="docs/guide.md#tag-reference">Tags</a> ·
  <a href="https://setupcz.github.io/bloody-docs/features.html">Blood feature guide</a>
</p>

Write `///` comments beside your Blood code. Bloody Docs reads signatures from
the compiler and combines them with your descriptions, links, and examples.
Use `@needs` to explain **why a service is needed** and `@fails` to describe
**what can go wrong**.

[![The generated folio reference filtered by Stdio. The print_list entry shows its signature, parameter, required service, possible I/O failure and a call example.](docs/assets/reference.png)](docs/assets/reference.png)

**[From a Blood comment to Markdown →](docs/guide.md)** Follow a
complete example, add service and failure descriptions, and catch a stale
parameter name before you share your docs.

**[How do I document this Blood feature?](docs/features.md)** See which
tags the linter checks, how to explain ownership, contracts and effects,
and what the compiler leaves out. The [meter example](examples/meter/lib.blood)
uses all ten tags in one tested package. Compare the [source](examples/meter/lib.blood)
with the [generated reference](https://setupcz.github.io/bloody-docs/meter.html).

## Install

Install [Blood](https://github.com/anomalyco/blood) 0.0.20 and its native build
tools first. Bloody Docs uses `blood` both to build the CLI and to read your
package's public API.

**Install on macOS or Linux:**

```sh
curl -fsSL https://raw.githubusercontent.com/SetupCZ/bloody-docs/main/install.sh | sh
export PATH="$HOME/.local/bin:$PATH"
bloody-docs --help
```

The [installer](install.sh) downloads `main` with `curl`, extracts it with `tar`,
and builds in a temporary directory. From a checkout, run `sh install.sh --local`
instead. Both install to `~/.local/bin/bloody-docs`. Add the `export` line above
to your shell profile if needed.

<details>
<summary>Custom install directory, updates, and removal</summary>

Set `BLOODY_DOCS_BIN_DIR` to choose another directory:

```sh
BLOODY_DOCS_BIN_DIR="$HOME/bin" sh install.sh --local
```

To update, rerun the one-line install or pull the latest changes in your
checkout and rerun `sh install.sh --local`. A failed build leaves the previous
executable in place. To uninstall, remove the installed `bloody-docs` executable.

</details>

## Quickstart

Run one command from the directory containing `package.blood`:

| Command | Result |
| --- | --- |
| `bloody-docs build` | Write Markdown to `index.md` |
| `bloody-docs build --format html` | Render Markdown as searchable `index.html` |
| `bloody-docs build --format json` | Export a symbol index to `api.json` |
| `bloody-docs lint` | Point to invalid comments with a file, line, column and caret |
| `bloody-docs serve` | Open `http://127.0.0.1:8080/` for a live preview |

**All three commands watch by default.** Save a Blood file to rebuild, rerun
lint or reload the preview. Stop with Ctrl+C. Use `--no-watch` for a single
pass in scripts and CI. With `serve --no-watch`, the server stays up with a
fixed snapshot.

If the package has dependencies or is part of a workspace, add `--package NAME`
to any command to include only that package.

```sh
bloody-docs lint --no-watch
bloody-docs build --no-watch -o reference.md
bloody-docs build reference.md --format html --no-watch -o reference.html
```

### Try the sample without installing

From the root of the Bloody Docs checkout:

```sh
blood build -o bloody-docs
./bloody-docs build examples/folio --no-watch -o sample.md
./bloody-docs build sample.md --format html --no-watch -o sample.html
```

Open `sample.html` in a browser (`open sample.html` on macOS). You should see
**five public symbols**. Search for `Stdio` to reproduce the screenshot, or
search for `case-sensitive` and follow the `folio.Shelf` link from `folio.find`.

You can start with the signatures alone. Bloody Docs includes public declarations
even without comments, and renders declared `needs` and `fails` entries even
when you haven't described them yet.

## Write docs

> [!NOTE]
> **Waiting on block comments.** Blood 0.0.20 rejects `/** ... */` before
> Bloody Docs can read it. Block documentation is waiting on the Blood compiler
> to accept and expose those comments. For now, put `///` on each line,
> including blank lines between paragraphs.

Start with a short summary above the declaration. Use the spelling from the
signature for parameter, service, and error names. Here's the function from
the screenshot, taken from the [working `folio` package](examples/folio/lib.blood):

```blood
/// Print one book per line, in shelf order.
/// @param shelf - Books to send to standard output.
/// @needs std.sys.Stdio - Writes the formatted list.
/// @fails std.sys.IoError - The output stream refused a write.
/// @example
/// folio.print_list(folio.Shelf { titles: ["Dune", "Emma"] })?
pub fn print_list(shelf: Shelf) needs { std.sys.Stdio } fails { std.sys.IoError } {
    for title in shelf.titles {
        std.sys.Stdio.write_out("${bullet(title)}\n")?
    }
}
```

## CLI and integration

| I want to… | Start here |
| --- | --- |
| Generate a standalone reference | [Markdown](docs/guide.md#generate-markdown) · [HTML](docs/guide.md#generate-html) |
| Explain required services and failures | [Document effects](docs/guide.md#document-services-and-failures) |
| Document a generic function or type | [Writing useful comments](docs/guide.md#write-useful-comments) |
| Look up a tag or link another symbol | [All ten tags](docs/guide.md#tag-reference) |
| Fail CI when a comment goes stale | [Lint and exit codes](docs/guide.md#check-a-package-in-ci) |
| Understand a warning | [Troubleshooting](docs/guide.md#troubleshooting) |
| Build an editor preview or symbol index | [JSON examples](docs/guide.md#json-and-editor-integrations) · [Blood parser](parser.blood) |

### Build the offline handbook

With [Pandoc](https://pandoc.org/installing.html) installed, run this from
the Bloody Docs checkout:

```sh
sh docs/build.sh
```

Open `docs/site/index.html` in a browser. The handbook links to the feature
guide, the `folio` and `meter` samples, and the Bloody Docs API. Copy the whole
`docs/site/` directory to share the guides and references. Pandoc is
only needed to build this handbook.

Run `blood test` from the repository root to exercise the parser, renderer,
and live package checks. See [Architecture](ARCHITECTURE.md) for compiler
compatibility details.
