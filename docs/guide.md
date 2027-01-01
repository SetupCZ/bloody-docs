# Publish Markdown and Blood documentation

## Install the CLI

Paste this prompt into your coding agent:

```text
Set up Bloody Docs using https://setupcz.github.io/bloody-docs/#manual-setup
Then run `bloody-reader guide` to verify the installation.
```

### Manual setup

```sh
export PATH="$HOME/.local/bin:$PATH"
curl -fsSL https://raw.githubusercontent.com/SetupCZ/bloody-docs/main/install.sh | sh
```

Keep `~/.local/bin` on your `PATH`. The installer provides `bloody-docs` for authoring and `bloody-reader` for offline queries. Install [Blood](https://github.com/anomalyco/blood#get-started) to document source packages.

**Upgrading from 0.6:** use `bloody-reader` for `guide`, `map`, `show` and `search`. Rebuild previously exported readers in a fresh directory to get the smaller executable and [Tab completion](./api.html#tab-completion).

## Start with Markdown

Point Bloody Docs at a folder of Markdown files. You can try this without a Blood compiler:

```sh
mkdir -p manual/setup
printf '# Install\n\n## Linux\n\nDownload the archive.\n' > manual/setup/install.md
bloody-docs build manual
bloody-docs build manual --reader
./dist/manual map setup
./dist/manual show setup/install/linux
```

The first build writes the site, JSON and offline bundle to `manual/docs/site/`. The second creates a standalone command in `dist/`. Ship `manual` and `manual.docs.json` together.

Run `bloody-docs serve manual` to open a live preview. The default layout follows your system theme and highlights labelled code blocks. [Learn how files become topics](./api.html#build-from-markdown).

## Read the docs offline

```sh
bloody-reader guide list
bloody-reader guide api
bloody-reader guide api/query-published-docs
bloody-reader guide api --format=md > workflows.md
```

`guide api` reads the whole workflow guide. `guide api/query-published-docs` reads just one section. Run `bloody-reader guide` to see all section IDs. Give your library the same commands with [a native docs reader](https://setupcz.github.io/bloody-docs/api.html#publish-a-docs-command).

## Generate Markdown

Run beside `package.blood`:

```sh
bloody-docs build
```

Open `docs/site/reference.md` for the API or `docs/site/cli.md` for commands. A package with both gets both references. Add `--watch` to rebuild on save.

### Generate HTML

Edit `docs/site/reference.md`, keeping `##` for symbols and `###` for sections. Then run:

```sh
bloody-docs build docs/site/reference.md --format html
```

Open `index.html` to search the reference offline.

## Document a function

```sh
blood new bookmarks --lib
cd bookmarks
```

Replace `lib.blood` with:

```blood
namespace bookmarks

/// Read a title by its position on the shelf.
/// @param titles - Books in display order.
/// @param index - Zero-based position. Use `0` for the first book.
/// @returns A copy of the title, preserving its original spelling.
/// @fails NotFound - The shelf is empty or the index is past the last book.
/// @example
/// assert bookmarks.title_at(["Dune", "Emma"], 1)? == "Emma"
pub fn title_at(titles: Vec<str>, index: u64) -> str fails { NotFound } {
    let .Some(title) = titles.get_cloned(index) else { fail NotFound {} }
    title
}

test "read the second title and handle an empty shelf" {
    assert title_at(["Dune", "Emma"], 1)? == "Emma"
    assert (try title_at([], 0)).is_err()
}
```

```sh
blood test
bloody-docs lint
bloody-docs serve
```

The browser opens [127.0.0.1:8080](http://127.0.0.1:8080/) automatically. Search for `zero-based`. Blood supplies `index: u64`. The comment tells readers where counting starts.

## Document services and failures

Append this to `lib.blood` and save:

```blood
/// Print one title followed by a newline.
/// @remarks The title is selected with [[bookmarks.title_at]].
/// @param titles - Books in display order.
/// @param index - Zero-based position to print.
/// @needs std.sys.Stdio - Writes to standard output.
/// @fails NotFound - No book occupies this position. Nothing is written.
/// @fails std.sys.IoError - The output stream refused the write.
/// @example
/// bookmarks.print_at(["Dune", "Emma"], 0)?
pub fn print_at(titles: Vec<str>, index: u64)
    needs { std.sys.Stdio } fails { NotFound, std.sys.IoError } {
    let title = title_at(titles, index)?
    std.sys.Stdio.write_out("$title\n")?
}
```

Search for `Stdio`. The signature lists both failures. The `@fails` text tells callers that a missing book leaves the output untouched.

### Catch a stale comment

Stop the preview with Ctrl+C. Rename the first `@param index` to `@param position` and run `bloody-docs lint`:

```text
lib.blood:5:12: @param 'position' is not declared; declared: titles, index
```

Restore `@param index` and lint again.

## Write useful comments

### What belongs in the summary?

Describe what the caller can expect. Everything before the first recognized tag becomes the summary. Use `///` alone between paragraphs. Start each tag on a new line.

### Type parameters and arguments

For `move reading: Reading<T>`, use `@param reading` for the value and `@typeParam T` for the measurement type.

### Fields, variants and operations

Put `///` directly above a field or variant. Its description appears under **Members**. Trait and service operations get separate entries. See the [Blood feature guide](https://setupcz.github.io/bloody-docs/features.html).

### Tag reference

Tags are optional. Match names exactly, including `std.sys.Stdio`.

| Tag | What to write | Repeat |
| --- | --- | --- |
| `@param name - text` | Purpose, units, range or default | Once per argument |
| `@typeParam T - text` | What a generic type represents | Once per type parameter |
| `@returns text` | Meaning of the result, including edge cases | Once |
| `@needs Service - text` | Why the caller must provide this service | Once per service |
| `@fails Error - text` | When this failure occurs and what already happened | Once per error |
| `@remarks text` | Behavior that needs more room than the summary | Once |
| `@example code` | One call or a multiline usage example | Yes |
| `@see package.symbol - text` | A related API and when to choose it | Yes |
| `@since version` | First version that included the symbol | Once |
| `@deprecated text` | Replacement and migration advice | Once |

`@return` aliases `@returns`. Using both is a duplicate. Unknown tags stay in the text, so lint misses typos like `@params`.

### Links, examples and Markdown

Link to a public symbol with `[[bookmarks.title_at]]` or `[[title_at]]` if the name is unique. Lint reports missing and ambiguous local names. References to other packages, such as `[[std.sys.Fs]]`, stay unverified. Use `[label](https://example.org)` for web links.

Backticks and code fences keep links literal. `{@link bookmarks.title_at}` and `@see bookmarks.title_at` still work.

Run `bloody-docs lint --examples` to test `@example` code against the public API. Include setup in each example. Use a `text` fence for illustrative snippets.

## CLI and CI

### Commands and paths

Package commands default to the current directory. Output paths are relative to where you run the command. See [commands and formats](https://setupcz.github.io/bloody-docs/api.html#build).

### Build a usage guide

Use a [project build](./api.html#project-build) to publish Markdown guides alongside your library’s generated reference. If your app uses `cli.Command`, [generate a CLI reference](./api.html#generate-a-cli-reference) from the same definitions as `--help`. See [Bloody Docs’ own commands](./cli.html).

### Live preview

`bloody-docs serve` opens your browser once and reloads the page after successful rebuilds. `bloody-docs serve docs/site/reference.md` watches a saved reference. A failed rebuild keeps the last working page. Use `--auto-open=disable` to skip the browser launch.

### Check a package in CI

```sh
set -eu
blood check
bloody-docs lint
bloody-docs build -o build/docs
```

Publish `build/docs/`. Readers can query the named `.docs.json` bundle without Blood.

### Troubleshooting

| Problem | Fix |
| --- | --- |
| `I/O error: blood` | Run `blood --version` in the same shell. Check `PATH`. |
| `No public symbols` | Check the package directory and `pub` declarations. |
| Undeclared tag subject | Copy the exact name from the signature. |
| Unresolved link | Use the full public name or an external URL. |
| Output error | Create the parent directory and check permissions. |
| Unexpected or incomplete metadata | Check `blood --json map --docs`. Tested with Blood 0.0.30. |
| Truncated summary | Run `blood show --docs bookmarks.title_at` for the complete comment. |

## JSON and editor integrations

### Build a symbol index

`bloody-docs build --format json` writes `docs/site/reference.json` for a library. Index entries by `symbol.name`. See [JSON fields](https://setupcz.github.io/bloody-docs/api.html#read-the-json).

### Inspect one symbol

Run `bloody-reader show ./meter.docs.json meter.sample --json` with the [Meter example bundle](./meter.docs.json). Read `documentation.summary` for the description and `documentation.tags` for examples and explanations.
