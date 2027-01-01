# Bloody Docs architecture

## Constraints and strategy

Blood owns syntax, visibility, types and effect declarations. The CLI
invokes it in the target directory with argument vectors. The parser needs
neither a store nor a process, so other tools can use it independently.

## Components and runtime

Source files live in `src/`. The package manifest is `package.blood` at the repository root.

```text
blood_source.blood    → compiler metadata + package guides ─┐
markdown_source.blood → documents → guide_index.blood ─────┴→ Publication
Publication → render.blood → Markdown → HTML
            → structured records → JSON + offline bundle
project.blood → artifacts.blood → files + optional ZIP
watch.blood → rendered page or existing HTML → server.blood
reader_main.blood → reader_cli.blood → resolve.blood → reader.blood → text or JSON
```

`main.blood` selects the source. A source returns a `Publication`: a schema-1
bundle plus the Markdown inputs needed for rendering. To add a source, supply
documents with unique IDs, relative filenames and Markdown to `index_guides`.
The renderer needs no filesystem or process access. JSON comes directly from
the records to retain signatures, link status and topic ownership.

At a [workspace](docs/api.md#build-a-workspace), `workspace_source.blood`
uses `blood check` and `pkg info` to find declared members. It partitions one
compiler map by the deepest matching member directory before CLI detection
and API collection. Each member goes through the single-package pipeline
with its own metadata and configuration. The workspace overview links to
member sites after all builds succeed.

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
   spans at build time. `theme.blood` converts `ui.tokens` surfaces, inks,
   spacing and radii to inline CSS for both default layouts. Custom templates
   own their styles. `bloody-docs.json` describes the handbook and its examples.
   The [CI workflow](.github/workflows/pages.yml) tests and builds
   the site on pull requests and publishes `docs/site/` from `main` to GitHub Pages.
4. `cli.blood` and `reader_cli.blood` each define a `cli.Command` root.
   `bloody_docs.main` parses author commands and checks output paths. `watch.blood` runs
   `build` and `lint` once unless `--watch` is set. `serve` watches by default. After binding,
   `watch.blood` opens the loopback URL once unless `--auto-open=disable` is set.
   `diagnostics.blood` matches compiler comments to source lines for caret
   diagnostics. `server.blood` serves the last successful HTML in memory over
   loopback using Blood’s `std.sys.Net` and a revision endpoint for reloads.
5. The CLI writes after collection and rendering. A failed compiler query
   aborts generation. See the [CLI contract](README.md#cli-and-integration)
   for exit codes and outputs.

## Offline readers

`guide_index.blood` splits the README and public Markdown files into topics outside
code fences. A root keeps the title and introduction, even when the introduction
is empty. `guide ID` joins its sections in source order at read time, so search
indexes each passage once. `guide list` lists roots; `guide` lists every topic.
Nested files store their full root ID in `Topic.guide`. Older topics use the
first path segment. A recursive scan reserves file IDs before naming sections.
The installed handbook is the default. `guide --bundle FILE` selects an external
file explicitly, so a package in the working directory cannot shadow a guide.
`compiler.blood` uses `blood --json check` and `pkg info` to identify
the package and version. `blood_publication` builds the same schema-1 bundle for project,
bundle and reader exports. The compiler map supplies local `impl cli.Command for` records and public symbols.
Auto mode skips the CLI root and package entry when deciding whether to publish an API.
`target` overrides discovery; `cli` disambiguates multiple command roots.
`--format` selects presentations independently of that selection. Directory
builds keep JSON, the bundle and discovery indexes. Single-file exports
skip companions. The same output selection drives generated index links.
The optional `commands` array defaults to empty for older bundles. `show` resolves
command IDs such as `cli/find` separately from dotted symbols. `search` skips the
generated guide copies so a command appears once.
`map` lists guide roots and expands sections when the prefix reaches a guide ID.
`show` tries commands and symbols before falling back to an exact topic.
`completion.blood` registers a shell function that requests IDs from the current
bundle at completion time. The shell filters and quotes candidates as data.
`resolve.blood` selects and validates the bundle. `reader.blood` queries it
without filesystem or process access. Readers render Markdown through `md.to_ansi`
by default. `--format=md` returns the Markdown directly; `--format=json` and
`--json` serialize the query result instead. `show` uses the same Markdown
renderer and signature parser as the author commands. Keep the existing JSON
array export independent of the versioned bundle format.

`discovery.blood` derives a companion index from the same in-memory bundle.
Queries use the sibling JSON filename or the dedicated reader. A trailing
marker identifies generated files by bundle filename so subsequent builds
can refresh them while preserving author-owned indexes.

`bloody_reader.main` is a separate build root. Size optimization and full
link-time optimization keep authoring, HTML, ZIP and server code out of the
reader. `distribution.blood` copies this prebuilt sibling for `--reader`, so a
Markdown export works without a compiler. Installed as `bloody-reader`, it
defaults to the sibling `bloody-docs.docs.json` and accepts external bundles.
Installed as `NAME`, it requires a matching `NAME.docs.json` beside the executable.

## Project builds

`commands.blood` looks up the configured `cli.Command` declaration with
`blood show --docs`. It copies the sources and lockfile, exposes the type's
`cli.describe` result from its own namespace, and runs an alternate entry
point with standard output. It walks visible command paths with `find_child`
and records `cli.usage` and `cli.help(.Long)`. A second rendering with wrapping
disabled supplies descriptions and table rows independently of terminal width.
The original help remains in JSON. The structured records feed Markdown,
the guide renderer and `cli` bundle topics. The reader needs no compiler.
This executes the package's specification code and requires a trusted input.

`blood_source.blood` collects each package once and checks comments before publishing.
`project.blood` combines rendered pages, indexes and configured assets.
The same entries feed Markdown, HTML, JSON and the offline bundle. Guides get
package and compiler metadata from Blood. The root index combines the generated
queries with an optional author introduction. The native `zip` writer uses the
validated list of outputs, excluding unrelated files in the destination.
`watch.blood` tracks the definition, packages, guides, template and assets.

## Release and deployment

The [CI workflow](.github/workflows/pages.yml) checks, lints and tests Blood
code, builds the handbook, validates examples and exercises offline queries.
It compares `blood --json pkg info bloody_docs` with `package.blood` at the
PR base or pre-push commit. An unchanged version deploys the handbook on
`main`. A higher stable version also runs the [binary matrix](.github/workflows/binaries.yml)
for macOS ARM64 and Linux ARM64 and x86-64.

The packaging job checks the six binaries, bundles, discovery indexes, CLI
references and ZIP, generates `SHA256SUMS`, and runs the installer against the
staged files. Only a version bump pushed to `main` can tag the tested commit
and publish a GitHub Release with generated notes. CI downloads the release,
checks every file and tests the public installer before deploying Pages.
The site root tracks `main`; `/versions/vX.Y.Z/` comes from each release’s
checksummed handbook ZIP, starting at v0.6.0.

To rehearse packaging, run **Check, deploy and release** manually on a branch.
Manual runs never publish a release. To retry a failed publication, rerun
the failed jobs on the original push. An existing tag must match the commit
and published checksums. A failed post-publication check leaves the release
published and the Pages deployment blocked.

## Compatibility boundaries

`md`, `syntax`, `ui.tokens` and `zip` follow the toolchain pinned in `package.blood` via `.Blood` dependencies. Run `blood pkg fetch` after cloning. Compiler
maps identify dependencies by a `.blood/pkgs/` module prefix even when files
have absolute cache paths. Exclude these modules from the public
reference and use `pkg info` to identify the workspace root.

The compiler's JSON lacks per-field visibility. `public_item` checks the
formatted `priv` markers; `operations` uses compiler-rendered `fn` lines
to recover undocumented operations. Recheck both against `fixtures/contracts`
when upgrading Blood. Signature validation compares spelling, not semantic
type equivalence. Blood requires a `where` rule for `type` declarations;
the fixture exercises a refined type. Each run holds the package in memory.

`blood test` exercises parser boundaries, nested signatures, HTML escaping,
Markdown, live compiler discovery and lint diagnostics. Keep the two
intentional warnings in the contract fixture synchronized with its tests.
