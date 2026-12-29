# Bloody Docs architecture

## Constraints and strategy

Blood 0.0.25 owns syntax, visibility, types and effect declarations. The CLI
invokes it in the target directory with argument vectors. The parser needs
neither a store nor a process, so other tools can use it independently.

## Components and runtime

Source files live in `src/`. The package manifest is `package.blood` at the repository root.

```text
cli.blood → watch.blood → main.blood → compiler.blood → blood map/show
                                    ↘ reference.blood → Markdown → HTML
                                    ↘ JSON entries → bundle → native reader
cli.blood → resolve.blood → reader.blood → text or JSON
```

1. `compiler.blood` reads public symbols from `map --docs`, excluding `impl`
   records. The map contains abbreviated summaries. `show --docs` returns
   complete comments and members in batches of 64, unwrapping singletons.
   Trait and service declarations supply extra operation names.
2. `parser.blood` preserves tag order and protects fenced code. `contract.blood`
   scans signature groups, tracking nesting so callback arguments and their
   failure rows stay separate from the enclosing function.
3. `main.blood` selects the output from one typed target. `reference.blood`
   writes Markdown with symbol anchors, signatures and documented effects.
   `links.blood` resolves references against the public symbol list and
   skips literal code. Lint and JSON exports scan comments directly.
   `examples.blood` runs opt-in examples in a separate consumer package
   beside a temporary copy of the documented library.
   `html.blood` reads this Markdown from memory or a saved `.md` file,
   using level-two headings for symbols and level-three headings for sections.
   With `--template`, `guide.blood` renders section navigation and fills the
   supplied HTML layout. Blood's `md` package renders safe HTML and ANSI.
   Its block events supply heading offsets for guides and offline topics,
   and unescaped code for the `syntax` lexer. `syntax.blood` emits escaped
   spans at build time. `docs/build.sh` builds this handbook and its examples.
   The [Documentation workflow](.github/workflows/pages.yml) tests and builds
   the site on pull requests and publishes `docs/site/` from `main` to GitHub Pages.
4. `cli.blood` uses Blood’s `cli.Command` and `cli.parse` for author and reader
   arguments, then checks command-specific rules and output paths. `watch.blood` runs
   author commands and detects source, template and guide changes.
   `diagnostics.blood` matches compiler comments to source lines for caret
   diagnostics. `server.blood` serves the last successful HTML in memory over
   loopback using Blood’s `std.sys.Net` and a revision endpoint for reloads.
5. The CLI writes after collection and rendering. A failed compiler query
   aborts generation. See the [CLI contract](README.md#cli-and-integration)
   for exit codes and outputs.

## Offline readers

`bundle.blood` splits the README and public Markdown files into topics outside
code fences. `compiler.blood` uses `blood --json check` and `pkg info` to identify
the package and version. `main.blood` serializes topics and public entries together.
`resolve.blood` selects and validates the bundle. `reader.blood` queries it
without filesystem or process access. `show` uses the same Markdown
renderer and signature parser as the author commands. Keep the existing JSON
array export independent of the versioned bundle format.

`discovery.blood` derives a companion index from the same in-memory bundle.
Queries use the sibling JSON filename or the dedicated reader. A trailing
marker identifies generated files by bundle filename so subsequent builds
can refresh them while preserving author-owned indexes.

For `--format cli`, `distribution.blood` copies the executable and writes `NAME.docs.json`
using the package name. A named reader resolves the bundle beside its executable,
independently of the working directory. The standard installer uses the same
layout for `bloody-docs` and its own handbook. Explicit bundle queries on the
standard CLI still read files from the caller’s working directory.

## Compatibility boundaries

`md` and `syntax` come from Blood 0.0.25 via `.Blood` dependencies. Run `blood pkg fetch` after cloning. Compiler
maps include dependencies under `.blood/pkgs/`; exclude these from the public
reference and use `pkg info` to identify the workspace root.

The compiler's JSON lacks per-field visibility. `public_item` checks the
formatted `priv` markers; `operations` uses compiler-rendered `fn` lines
to recover undocumented operations. Recheck both against `fixtures/contracts`
when upgrading Blood. Signature validation compares spelling, not semantic
type equivalence. Blood 0.0.25 requires a `where` rule for `type` declarations;
the fixture exercises a refined type. Each run holds the package in memory.

`blood test` exercises parser boundaries, nested signatures, HTML escaping,
Markdown, live compiler discovery and lint diagnostics. Keep the two
intentional warnings in the contract fixture synchronized with its tests.
