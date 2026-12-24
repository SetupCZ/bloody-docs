## Document a function

Put `///` immediately above a public declaration in a `.blood` file.
Write a one-sentence summary, then use tags to explain details the signature
doesn't tell the reader. Here, `index: u64` gives the type. The `@param`
description tells the reader to start counting at zero.

The following is a complete `lib.blood` for a library named `bookmarks`.
If you're documenting an existing package, use the same comment pattern
above your own functions.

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

**Waiting on block comments:** Blood 0.0.20 rejects `/** ... */` before
Bloody Docs sees the source. Until the compiler supports documentation blocks,
use `///` on every line, including blank lines between paragraphs.

## Generate Markdown

### From an existing package

With `blood` and `bloody-docs` on your `PATH`, run these commands from the
directory containing `package.blood`:

```sh
bloody-docs lint --no-watch
bloody-docs build --no-watch
```

Open **`index.md`** in a Markdown preview. Each public symbol has a heading,
a fenced Blood signature and sections for its documented behavior. You can
commit the file with your source and review API changes in the same diff.

To keep the output separate from your source, choose a path explicitly:

```sh
mkdir -p build/docs
bloody-docs build --no-watch -o build/docs/index.md
```

`-o` selects the output filename. Omit `--no-watch` to rebuild on save.
Generation replaces that file. Keep permanent changes in the `///` comments.

### Generate HTML

To publish the Markdown you just reviewed, render the saved file:

```sh
bloody-docs build index.md --format html --no-watch
```

An HTML build from a file reads the Bloody Docs Markdown layout, including `##` symbol headings
and `###` sections. It preserves edits to descriptions and examples without
calling the Blood compiler. Open `index.html` in a browser to search the API.
Styles, highlighting and search are embedded in the file.

If you only want HTML, run `bloody-docs build --format html --no-watch`. It builds
the Markdown in memory and renders it directly, leaving any saved Markdown alone.

### Install the CLI

If you don't have `bloody-docs` yet, install [Blood](https://github.com/anomalyco/blood)
0.0.20 and its native build tools. From a
[Bloody Docs checkout](https://github.com/SetupCZ/bloody-docs), run:

```sh
sh install.sh --local
export PATH="$HOME/.local/bin:$PATH"
bloody-docs --help
```

Add the `export` line to your shell profile if needed. Bloody Docs also needs
`blood` on `PATH` to read package metadata.

### Try the example from scratch

From a scratch directory, create a library:

```sh
blood new bookmarks --lib
cd bookmarks
```

Replace `lib.blood` with the [complete example](#document-a-function) above.
Run the test, check the comments, then generate both formats:

```sh
blood test
bloody-docs lint --no-watch
bloody-docs build --no-watch
bloody-docs build index.md --format html --no-watch
```

Expect one public symbol and zero warnings. Open `index.html` and search
for `zero-based`. Compare `bookmarks.title_at` with the source:

| What you wrote | What readers see |
| --- | --- |
| `pub fn title_at(...)` | A linked heading and the compiler's signature |
| First line of `///` prose | The summary below the signature |
| `@param titles` and `@param index` | Two rows under **Parameters** |
| `@returns` | The meaning of the returned string under **Returns** |
| `@fails NotFound` | The declared error and its triggering conditions under **Fails** |
| `@example` | A code block under **Examples** |

## Document services and failures

Append this function to `lib.blood`:

```blood
/// Print one title followed by a newline.
/// @remarks The title is selected with {@link bookmarks.title_at}.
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

```sh
blood check
bloody-docs lint --no-watch
bloody-docs build --no-watch
bloody-docs build index.md --format html --no-watch
```

Refresh the page. Search for `Stdio` and follow the `bookmarks.title_at`
link under **Remarks**. The search clears so the linked entry becomes visible.

The compiler supplies the types and the effect lists. The comments tell
callers something the signature can't: a missing book fails **before**
anything is written. Without `@fails` descriptions, both declared errors
still appear in the reference.

### Catch a stale comment

Change just the first `@param index` to `@param position`. Leave the
function signature alone. Run `bloody-docs lint --no-watch` again:

```text
lib.blood:5:12: @param 'position' is not declared; declared: titles, index
  /// @param position - Zero-based position. Use `0` for the first book.
             ^
  error in bookmarks.title_at
Checked 2 symbols: 1 error
```

Restore `@param index` and run the check again. It should exit successfully.
This is the check to run before publishing a new reference.

## Write useful comments

For ownership, traits, contracts, concurrency and FFI, see the
[Blood feature guide](https://github.com/SetupCZ/bloody-docs/blob/main/docs/features.md).

### What belongs in the summary?

Lead with what changes for the caller. For `title_at`, “Read a title by its
position on the shelf” works even in a list of search results. “Returns a
`str`” repeats the signature and leaves out the selection rule.

The text before the first recognized tag becomes the summary. Start every
tag on a new line. A blank line separates paragraphs but does **not** end a
tag. Use `@remarks` for a longer explanation.

### Type parameters and arguments

Use `@typeParam` for a generic placeholder and `@param` for the value a caller
passes. Keep type constraints and ownership modes in the signature.

```blood
/// Take the first item from a nonempty collection, or use a fallback.
/// @typeParam T - A copyable item type.
/// @param items - Items in display order.
/// @param fallback - Value to use for an empty collection.
/// @returns The first item or `fallback`.
/// @example assert folio.first<u64>([1, 2], 0) == 1
pub fn first<T: Copy>(items: Vec<T>, fallback: T) -> T {
    if items.is_empty() { return fallback }
    items[0]
}
```

In `move items: Vec<T>`, the subject is still `items`. For a qualified
service such as `std.sys.Stdio`, use the entire name as printed in the
signature. Bloody Docs compares names by spelling.

### Fields, variants and operations

Place a short description on the member itself. For example, the order of
`titles` matters to every function taking a `Shelf`:

```blood
/// A reading list in display order.
pub struct Shelf {
    /// Book titles, oldest addition first.
    pub titles: Vec<str>,
}
```

Struct fields and enum variants appear under **Members**. Use prose for
these descriptions. Trait methods and service operations get their own
entries, so document their arguments and results on the operation.

### Tag reference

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

`@return` is an alias for `@returns`. Using both on one declaration produces
a duplicate warning. Unknown tags stay in the surrounding text. A misspelling
such as `@params` therefore won't trigger a parameter check.

### Links, examples and Markdown

Link to a fully qualified public symbol in the same package. Use an inline
link to explain a relationship, or `@see` for a separate recommendation.
For example, add these lines above a function in `bookmarks`:

```blood
/// @remarks Positions follow the same rules as {@link bookmarks.title_at}.
/// @see bookmarks.print_at - Use this when the caller wants terminal output.
/// @since 0.1.0
```

Prose supports paragraphs, `**bold**`, `*italic*`, inline backticks, flat
ordered and unordered lists, and `[label](https://example.org)` links.
Raw HTML is escaped. Use triple-backtick fences for code containing lines
that look like tags:

````blood
/// @example
/// ```text
/// @param index - Zero-based position.
/// ```
````

Examples are displayed, not executed. Keep assertions that must stay true in
`test` blocks, as in the `bookmarks` example.

## CLI and CI

### Commands and paths

| Command | Result |
| --- | --- |
| `bloody-docs build [DIR]` | Markdown by default, `index.md` |
| `bloody-docs build [DIR] --format html` | Searchable HTML from in-memory Markdown, `index.html` |
| `bloody-docs build [DIR] --format json` | Package data, `api.json` |
| `bloody-docs build INPUT.md --format html` | Render an edited reference without running the compiler |
| `bloody-docs lint [DIR]` | Check documentation against the public API |
| `bloody-docs serve [DIR] [--port 8080]` | Serve the package or a saved `.md` reference on localhost |

`DIR` defaults to the current directory. `--format` accepts `md`, `html`, or
`json`. Use `-o FILE` or `--output FILE` to replace the default output path.
Paths are relative to the directory where you run the command. Create the
parent directory first. A build replaces the output file.

### Live preview

```sh
bloody-docs serve --port 8080
```

Open `http://127.0.0.1:8080/`. The built-in Blood server renders your package
in memory. Save a `.blood` file and the browser reloads after the next
successful build. A failed build prints diagnostics and leaves the last good
preview available. To preview edits to a generated file, run
`bloody-docs serve index.md`.

All commands default to `--watch`. Stop them with Ctrl+C. `--no-watch` makes
`build` and `lint` run once. With `serve`, it disables rebuilding and browser
reload while continuing to serve the initial page.

### Check a package in CI

Run this from the package root and publish `build/docs/` as a CI artifact:

```sh
set -eu
blood check
bloody-docs lint --no-watch
mkdir -p build/docs
bloody-docs build --no-watch -o build/docs/index.md
bloody-docs build build/docs/index.md --format html --no-watch -o build/docs/index.html
```

`lint` reports undeclared subjects, duplicate tags and unresolved symbol
references. Follow the file, line and column to the source. Missing descriptions
are allowed. Builds report documentation warnings without blocking output.

| Exit | Meaning |
| --- | --- |
| `0` | Successful one-shot build or clean lint pass |
| `1` | Lint errors, compiler failure, unexpected metadata, or I/O error |
| `2` | Invalid arguments |

Diagnostics go to stderr. Read the lint summary from stdout.

### Troubleshooting

| Symptom | Next step |
| --- | --- |
| `I/O error: blood` | Run `blood --version` in the same shell or CI step. Put the compiler on `PATH`. |
| `No public symbols` | Check `DIR` and look for `pub` declarations with `blood map --docs` in the package. |
| `@needs 'Stdio' is not declared` | Copy the service name from the signature, for example `std.sys.Stdio`. |
| `unresolved reference` | Use the full name from the sidebar. For another package, use an HTTP(S) link. |
| `duplicate @returns` | Combine the descriptions. Check for an extra `@return` alias. |
| `I/O error` naming the output | Check that the parent directory exists and is writable. |
| `Unexpected JSON` or incomplete compiler output | Check the compiler version and run `blood --json map --docs` in the package. Bloody Docs 0.1.0 targets Blood 0.0.20. |
| A comment appears truncated in `map` | Inspect the full comment with `blood --json show --docs bookmarks.title_at` inside `bookmarks`. |

## JSON and editor integrations

Choose **package JSON** for a symbol index with signatures and members.
Use **single-comment parsing** to preview an edited comment without loading
the package.

### Build a symbol index

From the Bloody Docs checkout, generate the sample and use `jq` to find every
documented failure of `folio.find`:

```sh
bloody-docs build examples/folio --format json --no-watch
jq -r '.[] | select(.symbol.name == "folio.find")
  | .documentation.tags[] | select(.kind == "fails")
  | "\(.subject): \(.text)"' api.json
```

```text
NotFound: No title matches, or the shelf is empty.
```

The file is an array of entries. Use `symbol.name` as the lookup key.

| Field | Contents |
| --- | --- |
| `symbol.name` | Fully qualified name such as `folio.find` |
| `symbol.file` | Compiler-reported source path |
| `symbol.sig` | Signature, including ownership, services and failures |
| `symbol.doc` | Original compiler comment without `///` prefixes |
| `symbol.member_docs` | Array of `{name, ty, doc}` records. `ty` can be `null`. |
| `documentation.summary` | Prose before the first tag |
| `documentation.tags` | Ordered array of `{kind, subject, text}` records |

Use the signature for the declared contract. The tag list contains only
what the author wrote. For instance, an error can appear in `symbol.sig`
even when there is no corresponding `fails` tag.

### Parse one comment

Call `bloody_docs.parser.parse` with the compiler's `doc` text, without
`///` prefixes. The returned `Doc` has a summary and ordered tags.

```blood
let doc = bloody_docs.parser.parse("Find a book.\n@param phrase - Literal substring.")
assert doc.tags[0].subject == "phrase"
```

`kind` omits `@`. `subject` holds the name for `param`, `typeParam`, `needs`,
`fails`, and `see`. For other tags it's an empty string. Preserve repeated
tags in order, especially examples. The parser doesn't resolve links or
check signatures; those steps require package metadata.
