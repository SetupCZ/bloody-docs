# BloodDoc 0.1.0

BloodDoc turns a Blood package's public API and `///` comments into a searchable,
offline HTML reference. Package authors can check documentation in CI, and tools
can consume the same parsed tags as JSON.

## Build and try it

Install Blood 0.0.20 with its native build prerequisites. Keep `blood` on
`PATH` when running the executable. From the repository root:

```sh
blood test
blood build -o blooddoc
./blooddoc check --strict examples/folio
./blooddoc generate examples/folio sample.html
./blooddoc generate --json examples/folio api.json
```

Open `sample.html` in a browser (`open sample.html` on macOS). Search for
`case-sensitive` to isolate `folio.find`, then follow its `folio.Shelf` link.
The [sample package](examples/folio/lib.blood) exercises every supported tag.

## Write documentation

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

Start with prose. Start each tag on a new line; subsequent lines belong to it
until the next recognized tag. Use the names in the compiler's signature.

| Tag | Meaning |
|---|---|
| `@param name - text` | Argument's role, constraints or units |
| `@typeParam T - text` | Generic parameter's purpose |
| `@returns text` | Result semantics (`@return` also works) |
| `@needs Service - text` | Why the service is required |
| `@fails Error - text` | When this failure occurs |
| `@remarks text` | Additional behavior or limitations |
| `@example code` | Literal usage example; can span lines |
| `@see package.symbol - text` | Related public symbol in this package |
| `@deprecated text` | Migration advice |
| `@since version` | First available version |

Use one entry per named subject. Examples and related links can repeat.
Describe fields and variants directly with `///`. Blood 0.0.20 rejects
`/** ... */`. Examples are displayed, not run.

Prose supports paragraphs, `**bold**`, `*italic*`, inline backticks, triple-backtick
fences, flat ordered and unordered lists, HTTP(S) Markdown links and
`{@link folio.Shelf}`. Raw HTML is escaped. Use fully qualified names for
symbol links. Unknown tags stay in the surrounding text.

## CLI and integration

```text
blooddoc generate [--json] [DIR [OUTPUT]]
blooddoc check [--strict] [DIR]
blooddoc --parse DOC_TEXT
blooddoc DIR OUTPUT
```

`DIR` defaults to the current package. Generation replaces `index.html` or
`api.json` in the caller's working directory unless given another path.
The last form is shorthand for HTML generation. Delete generated files to clean up.

`check` reports undeclared named subjects, duplicate singleton tags or subjects,
and unresolved symbol links. Missing descriptions are allowed. Warnings go to
stderr; `--strict` makes them exit 1. Compiler, I/O and metadata errors also
exit 1; invalid arguments exit 2. Try `./blooddoc check --strict fixtures/contracts`
to see two deliberate warnings.

Package JSON is an array of `{symbol, documentation}` entries. `symbol` carries
`name`, `file`, `sig`, `doc` and `member_docs`. `documentation` has the same
shape as this standalone parser call (pass compiler text without `///`):

```sh
./blooddoc --parse $'Read.\n@param key - Identifier.'
```

```json
{"summary":"Read.","tags":[{"kind":"param","subject":"key","text":"Identifier."}]}
```

## Verification

Local macOS checks on 2026-12-24 with Blood 0.0.20 covered the example,
strict-mode errors, JSON export and Chrome search/navigation. Run `blood test`
from this directory so the integration tests can open both fixture packages.
See [Architecture](ARCHITECTURE.md) for compiler dependencies and limitations.
