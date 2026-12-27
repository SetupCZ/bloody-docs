# Bloody Docs public API

Use the [CLI](#build) to publish a reference, [JSON](#read-the-json) to feed
another tool, or the [Blood parser](#parse-one-comment-in-blood) to inspect
one comment as a user types.

## Query published docs

Download [Meter](https://setupcz.github.io/bloody-docs/meter.docs.json) as `meter.docs.json`. Run the following in the download directory with just the Bloody Docs executable:

```sh
bloody-docs guide meter
bloody-docs guide meter list --json
bloody-docs guide meter sensors
bloody-docs map meter meter.sample
bloody-docs show meter.sample --json
bloody-docs search meter "invalid reading"
```

| Command | Result |
| --- | --- |
| `guide PACKAGE` | Version, overview, public symbol count and topic index |
| `guide PACKAGE list` | Topic index without the introductory text |
| `guide PACKAGE TOPIC` | One Markdown topic, using the exact ID from the index |
| `map PACKAGE [PREFIX]` | Public signatures matching a fully qualified name prefix |
| `show [PACKAGE] SYMBOL` | One exact definition, including member documentation and examples |
| `search PACKAGE TEXT` | Case-insensitive substring matches across topics, names, signatures, comments and members |

`PACKAGE` accepts a JSON path or a name. A name looks for `NAME.docs.json`, then a matching `docs.json` in the current directory. `show meter.sample` infers `meter` from the first name segment. Use `show ./release.json meter.sample` for a specific file. No network requests or compiler invocations are needed.

### Query from an agent

Append `--json` to any reader command. Start with `guide PACKAGE list` or `map PACKAGE` and fetch one result by ID. Listings contain `package`, `symbols` (the count), `overview` and `results`. Each hit has `kind`, `id` and `title`. A topic returns `id`, `file`, `title` and `text`.

`show --json` returns `package`, `symbol`, `documentation`, `parameters`, `services` and `failures`. The last three arrays contain names extracted from the signature. For example, `bloody-docs show meter.ready --json` reports `services` as `["Instruments"]` even with no tags. Use `symbol.sig` for types and ownership. `documentation.tags` contains only author-supplied descriptions.

An empty search returns an empty result list. Missing topics, symbols and invalid bundles exit with code 1. Invalid command syntax exits with code 2.

## Publish a bundle

Run `bloody-docs build --format bundle --no-watch` from one package root. The default output is `docs.json`. For a named download use `-o meter.docs.json`. The versioned JSON object contains `schema` (currently `1`), `package` with `name` and `version`, `topics` and `entries`. Each entry has the same shape as the package JSON below.

The README introduction becomes `overview`. A file like `docs/sensors.md` becomes `sensors` and its `## Calibration` section becomes `sensors/calibration`. Empty sections are skipped. The builder reads `README.md` and Markdown files directly inside `docs/`, skipping names that start with `.` or `_`. Nested directories are excluded. Review `guide docs.json list` before sharing.

## Try it on a package

With [Blood](https://github.com/anomalyco/blood#get-started) and
[Bloody Docs](https://github.com/SetupCZ/bloody-docs#install) on your `PATH`,
start in an empty directory:

```sh
blood new catalog --lib
cd catalog
bloody-docs build --no-watch
```

Open `index.md` and find `catalog.greet`. Put this line immediately above
`pub fn greet()` in `lib.blood`:

```blood
/// Greet the reader.
```

Run the examples below from `catalog`. In your own project, run them beside
`package.blood` or pass the package directory after the command.

## build

Generate a file for each consumer. These commands run once and replace
their output files.

```sh
bloody-docs build --no-watch -o reference.md
bloody-docs build reference.md --format html --no-watch -o reference.html
bloody-docs build --format json --no-watch
```

Open `reference.html` and search for `Greet the reader`. The HTML includes
any edits you made to `reference.md`. JSON comes from the package.

| Option | What it controls |
| --- | --- |
| `--format md` | Markdown reference, the default. Writes `index.md`. |
| `--format html` | Searchable HTML from a package or saved reference. Writes `index.html`. |
| `--format json` | Public symbols and parsed comments. Writes `api.json`. |
| `-o FILE` or `--output FILE` | Choose the output path relative to the current directory. Create parent directories first. |
| `--template FILE` | Render a Markdown guide with an HTML layout. Also works with `serve`. |

### Render a guide

For prose such as a tutorial, save this layout as `layout.html`:

```html
<!doctype html>
<meta charset="utf-8">
<title>{{title}}</title>
<nav>{{toc}}</nav>
<main><h1>{{title}}</h1>{{body}}</main>
{{syntax}}
```

```sh
printf '# Catalog\n\n## Greeting\n\nCall `catalog.greet()`.\n' > guide.md
bloody-docs build guide.md --format html --template layout.html --no-watch
```

Open `index.html`. `{{body}}` is required. The other placeholders insert the
`#` title, navigation for `##` and `###` headings, and syntax highlighting.
Rendering saved Markdown works without Blood installed.

## lint

```sh
bloody-docs lint --no-watch
```

Expect `Checked 1 symbols: 0 errors` for the starter library. To try a
failure, add `/// @param name - Reader name.` below the greeting comment.
Run lint again. It points to `name` because `greet()` takes no arguments.
Remove that line before continuing.

Use lint as your CI gate. A build can still produce output with documentation
warnings. Lint checks supplied tags and links; undocumented symbols are allowed.

## serve

```sh
bloody-docs serve --port 8080
```

Open [127.0.0.1:8080](http://127.0.0.1:8080/). Edit the greeting and save.
The browser reloads after a successful rebuild. If an edit fails, the last
working page stays available. Press Ctrl+C to stop.

To preview a saved reference, run `bloody-docs serve reference.md`. For the
guide above, run `bloody-docs serve guide.md --template layout.html`.

## Automate the CLI

`build`, `lint` and `serve` watch by default. `--no-watch` makes `build` and `lint` exit
after one pass. With `serve` it keeps the server running with a fixed page.

| Exit code | Meaning |
| --- | --- |
| `0` | Successful build or clean lint pass |
| `1` | Lint findings, compiler failure, invalid metadata or file error |
| `2` | Invalid arguments or unsafe output path |

Read diagnostics from stderr and the lint summary from stdout. For structured
data, read the JSON file instead of parsing console messages.

## Read the JSON

Run this with [jq](https://jqlang.org/) on the `api.json` from `build`:

```sh
jq -r '.[] | select(.symbol.name == "catalog.greet") | .documentation.summary' api.json
```

Expected output: `Greet the reader.`

The root is an array. Look up entries by `symbol.name`, not by position.

| Field | Value |
| --- | --- |
| `symbol.name` | Fully qualified name, such as `catalog.greet` |
| `symbol.file` | Compiler-reported source path |
| `symbol.sig` | Signature with declared services and failures |
| `symbol.doc` | Comment text without `///` prefixes |
| `symbol.member_docs` | Array of `{name, ty, doc}` records. `ty` can be `null`. |
| `documentation.summary` | Prose before the first recognized tag |
| `documentation.tags` | Ordered array of `{kind, subject, text}` records |

Use `symbol.sig` to see which failures a function declares. Use tags with
`kind` equal to `fails` to explain when they occur. An absent tag doesn't
mean a call can't fail.

## Parse one comment in Blood

For an editor preview, pass the comment text directly to
`bloody_docs.parser.parse(raw: str) -> Doc`. The parser needs no filesystem,
network or compiler services. The CLI installer supplies the executable.
To use the parser in Blood, copy the standalone module into the starter library:

```sh
curl -fsSL https://raw.githubusercontent.com/SetupCZ/bloody-docs/v0.2.0/parser.blood -o parser.blood
```

Append this test to `lib.blood` and run `blood test`:

```blood
test "read a parameter" {
    let doc = bloody_docs.parser.parse("Find a book.\n@param phrase - Literal substring.")
    assert doc.summary == "Find a book."
    assert doc.tags[0].kind == "param"
    assert doc.tags[0].subject == "phrase"
    assert doc.tags[0].text == "Literal substring."
}
```

Pass `symbol.doc` as `raw`, without `///` prefixes. `Doc.summary` is a string
and `Doc.tags` is a `Vec<Tag>` in source order. Keep repeated examples and
references in that order.

| Tag field | How to read it |
| --- | --- |
| `kind` | Name without `@`. Both `@return` and `@returns` become `returns`. |
| `subject` | Name after `@param`, `@typeParam`, `@needs`, `@fails` or `@see`. Otherwise an empty string. |
| `text` | Description including continuation lines, with the optional separator after the subject removed. |

Empty input produces an empty summary and no tags. Unknown tags stay in the
current text. Triple-backtick fences protect lines that look like tags.
Use `lint` when you need to check names against a package.
