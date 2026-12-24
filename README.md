<p align="center">
  <img src="docs/assets/blooddoc.png" width="144" height="144" alt="">
</p>

<h1 align="center">BloodDoc</h1>

<p align="center">
  <strong>Searchable API docs for Blood, in one offline HTML file.</strong><br>
  BloodDoc 0.1.0 · Tested with Blood 0.0.20
</p>

<p align="center">
  <a href="#quickstart">Quickstart</a> ·
  <a href="#write-docs">Write docs</a> ·
  <a href="#tag-reference">Tags</a> ·
  <a href="#check-docs-in-ci">CI</a> ·
  <a href="#json-for-tools">JSON</a>
</p>

What does this function need from its caller? When can it fail? Search for a
service like `Stdio` and see the matching functions, their signatures, and
examples together. BloodDoc reads the contract from the Blood compiler. Your
`///` comments explain **why a service is needed** and **what can go wrong**.

[![The generated folio reference filtered by Stdio. The print_list entry shows its signature, parameter, required service, possible I/O failure and a call example.](docs/assets/reference.png)](docs/assets/reference.png)

## Quickstart

Build the CLI from source with [Blood](https://github.com/anomalyco/blood)
0.0.20 and its native build prerequisites. Keep `blood` on your `PATH` when
running BloodDoc. From the root of this checkout:

```sh
blood build -o blooddoc
./blooddoc generate examples/folio sample.html
```

Open `sample.html` in a browser (`open sample.html` on macOS). You should see
**five public symbols**. Search for `Stdio` to reproduce the screenshot, or
search for `case-sensitive` and follow the `folio.Shelf` link from `folio.find`.
You can share the HTML file directly. It includes the styles and search script.

### Document your own package

Point the CLI at the directory containing your `package.blood`. For example,
if `my-library` is next to this checkout:

```sh
./blooddoc check ../my-library
./blooddoc generate ../my-library reference.html
```

You can start with the signatures alone. BloodDoc includes public declarations
even without comments, and renders declared `needs` and `fails` entries even
when you haven't described them yet.

## Write docs

> [!NOTE]
> **Waiting on block comments.** Blood 0.0.20 rejects `/** ... */` before
> BloodDoc can read it. Block documentation is waiting on the Blood compiler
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

The signature already tells readers that `find` returns a `str`. Use
`@returns` to tell them **which** string, and `@fails` to explain the empty
case:

```blood
/// Find the first title containing a phrase.
/// @remarks Matching is case-sensitive. See {@link folio.Shelf} for display order.
/// @param shelf - The collection to search.
/// @param phrase - A literal substring, such as "Sea".
/// @returns The matching title, including its original punctuation.
/// @fails NotFound - No title matches, or the shelf is empty.
/// @example
/// let books = folio.Shelf { titles: ["Land & Sea", "Clouds"] }
/// assert folio.find(books, "Sea")? == "Land & Sea"
pub fn find(shelf: Shelf, phrase: str) -> str fails { NotFound } {
    for title in shelf.titles {
        if title.contains(phrase) { return title.clone() }
    }
    fail NotFound {}
}
```

## Tag reference

Start each tag on its own line. The following lines belong to that tag until
the next recognized tag. Write field and enum variant descriptions directly
above the member using `///`.

| Tag | What to tell the caller | Repeat |
| --- | --- | --- |
| `@param name - text` | Purpose, units, or constraints of an argument | Once per parameter |
| `@typeParam T - text` | What a generic type represents | Once per type parameter |
| `@returns text` | Meaning of the result, including edge cases | Once |
| `@needs Service - text` | What the function uses the service for | Once per service |
| `@fails Error - text` | Conditions that trigger the failure | Once per error |
| `@example` | A call or short usage example, inline or on following lines | Yes |
| `@remarks text` | Behavior that needs more detail than the summary | Once |
| `@see package.symbol - text` | A related API and when to use it | Yes |
| `@deprecated text` | What callers should use instead | Once |
| `@since version` | First version that included the symbol | Once |

`@return` is an alias for `@returns`. Examples are displayed as code;
BloodDoc doesn't run them. Unknown tags stay in the surrounding text.

**Links and formatting.** Use `{@link folio.Shelf}` in prose or
`@see folio.print_list - Print the entire shelf.` for a separate entry.
Both resolve fully qualified public symbols in the same package. For external
references, use `[label](https://example.org)`. Prose also supports paragraphs,
bold, italics, inline code, fenced code blocks, and flat ordered and unordered
lists. Raw HTML is escaped.

## Check docs in CI

Run this after building the CLI. Replace `examples/folio` with your package
directory:

```sh
./blooddoc check --strict examples/folio
```

```text
Checked 5 symbols: 0 warnings
```

`check` catches references to renamed parameters, type parameters, services
and failures, duplicate tags or subjects, and broken symbol links. It checks
the documentation you've written. Missing descriptions are allowed.

To see a failing check, run `./blooddoc check --strict fixtures/contracts`.
The [fixture](fixtures/contracts/lib.blood) deliberately contains two stale references:

```text
lib.blood: contracts.Direction.flip: warning: @param 'missing' is not declared
lib.blood: contracts.Direction.flip: warning: unresolved reference 'contracts.removed'
Checked 11 symbols: 2 warnings
```

Warnings go to stderr. A regular `check` exits successfully with warnings;
`--strict` turns them into a failed check. Neither writes an output file.

## JSON for tools

For a package index, export the same public symbols and parsed comments:

```sh
./blooddoc generate --json examples/folio api.json
```

`api.json` is an array. Each entry has a `symbol` object with `name`, `file`,
`sig`, `doc`, and `member_docs`, plus a `documentation` object with a summary
and ordered tags.

For a single comment, pass the compiler's `doc` text **without** the `///`
prefixes. This works outside a package:

```sh
./blooddoc --parse 'Find a book.
@param phrase - Literal substring.'
```

```json
{
  "summary": "Find a book.",
  "tags": [
    { "kind": "param", "subject": "phrase", "text": "Literal substring." }
  ]
}
```

The same parser is available in Blood as
[`blooddoc.parser.parse`](parser.blood).

## CLI and integration

| Command | Result |
| --- | --- |
| `blooddoc generate [DIR [OUTPUT]]` | Standalone HTML, default `index.html` |
| `blooddoc generate --json [DIR [OUTPUT]]` | Package JSON, default `api.json` |
| `blooddoc check [--strict] [DIR]` | Documentation diagnostics |
| `blooddoc --parse DOC_TEXT` | One parsed comment as JSON on stdout |
| `blooddoc DIR OUTPUT` | Shorthand for HTML generation |

`DIR` defaults to the current directory. Output paths are relative to the
directory where you run BloodDoc. Generation **replaces** an existing output
file. Exit codes: `0` success, `1` strict warnings or a compiler, metadata,
or I/O failure, `2` invalid arguments.

Run `blood test` from the repository root to exercise the parser, renderer,
and live package checks. See [Architecture](ARCHITECTURE.md) for compiler
compatibility details.
