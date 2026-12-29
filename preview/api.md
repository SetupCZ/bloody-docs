# Bloody Docs public API

Read [published docs](#query-published-docs) or [build a reference](#build) from a Blood package.

## Query published docs

The installer includes the Bloody Docs handbook. List its topics and open this page’s `build` section offline:

```sh
bloody-docs guide list
bloody-docs guide api/build
```

Use `bloody-docs guide api/build --ansi` or `bloody-docs show bloody_docs.parser.parse --ansi` for formatted terminal output. The default is plain Markdown.

For another library, pass its bundle name or JSON path.

| Command | Result |
| --- | --- |
| `guide NAME` | Version, overview and topics |
| `guide NAME list` | Topic IDs and titles |
| `guide NAME ID` | One topic |
| `map NAME [PREFIX]` | Public signatures matching the prefix |
| `show [NAME] SYMBOL` | Signature, comments, members and examples |
| `search NAME TEXT` | Case-insensitive matches in guides and symbols |

`NAME` looks for `NAME.docs.json`, then a matching `docs.json` in the current directory. You can also pass a JSON file path.

### Query from an agent

Add `--json` to any reader command. In the Bloody Docs bundle, find the parser’s public symbols and inspect `parse`:

```sh
bloody-docs map --json
bloody-docs show bloody_docs.parser.parse --json
```

| Query | Fields |
| --- | --- |
| List, map or search | `package`, `symbols` (count), `overview`, `results` with `kind`, `id`, `title` |
| Topic | `id`, `file`, `title`, `text` |
| Symbol | `package`, `symbol`, `documentation`, `parameters`, `services`, `failures`, `links` |

`show` extracts names from the signature. Match them to `documentation.tags` by `subject` for the author’s explanation. An empty search returns `[]` in `results`.

## Publish a docs command

From a library root, run:

```sh
bloody-docs build --format cli --no-watch
```

Ship `dist/NAME` and `dist/NAME.docs.json` together. `NAME` comes from `package.blood`. Use `-o DIR` to choose another directory. Build once per target platform.

Readers put the directory on `PATH` and run `NAME guide`, `NAME guide list`, `NAME guide TOPIC`, `NAME map [PREFIX]`, `NAME show SYMBOL` or `NAME search TEXT`. Each accepts `--json`. Neither Blood nor a separate Bloody Docs installation is required.

This creates a separate executable. If your application already uses that command name, publish a bundle instead.

## Publish a bundle

```sh
bloody-docs build --format bundle --no-watch
bloody-docs guide docs.json list
```

Share `docs.json`. It contains `schema` (1), `package` (name and version), `topics` and [entries](#read-the-json).

| Source | Topic ID |
| --- | --- |
| README introduction | `overview` |
| `docs/api.md` | `api` |
| `## Build` in that file | `api/build` |

The builder skips empty sections, nested directories and files in `docs/` starting with `.` or `_`.

### Agent index

Bundle and CLI builds write `llms.txt` beside `docs.json` or the executable. A custom bundle such as `-o meter.docs.json` gets `meter.docs.llms.txt` so multiple packages can share a directory. Publish the index and bundle together. Run the example commands from their directory.

The index uses the first short README paragraph and shows queries for the published version. Builds refresh files with the generated footer. Remove that final comment to maintain your own index, or put your own file at the output path before building.

## Try it on a package

With [Blood](https://github.com/anomalyco/blood#get-started) installed:

```sh
blood new catalog --lib
cd catalog
```

Add `/// Greet the reader.` above `pub fn greet()` in `lib.blood`.

## build

```sh
bloody-docs build --no-watch -o reference.md
bloody-docs build reference.md --format html --no-watch
bloody-docs build --format json --no-watch
```

`bloody-docs build [DIR]` reads `bloody-docs.json` in the package directory when present. Without a build definition it writes Markdown. Pass `--format` or `-o FILE` to build one format instead. Create parent directories first for single files.

| Format | Default output | Contents |
| --- | --- | --- |
| `md` (default) | `index.md` | API reference |
| `html` | `index.html` | Searchable reference from source or saved Markdown |
| `json` | `api.json` | Public symbols and parsed comments |
| `bundle` | `docs.json` | Versioned API and guides for offline queries |
| `cli` | `dist/` | Native reader and matching bundle |

### Project build

Save `bloody-docs.json` beside `package.blood` and run `bloody-docs build`. Only `output` is required. Paths are relative to the package directory.

```json
{
  "title": "Catalog",
  "output": "docs/site",
  "template": "docs/layout.html",
  "guides": [{ "source": "docs/guide.md", "output": "index.html" }],
  "introduction": "docs/_llms.md",
  "assets": ["docs/logo.png"],
  "archive": "catalog.zip"
}
```

The build checks comments and writes `reference.md`, `reference.html`, `reference.json`, a named bundle, its query index and `llms.txt`. Add installation instructions, agent guidance or examples to the Markdown `introduction` file. Bloody Docs inserts it between the generated summary and bundle links. Remove the generated footer to own the whole index.

Guides share a template. Alongside `{{title}}` (the guide heading), use `{{package}}`, `{{version}}` and `{{blood}}` for the package name, package version and compiler version. Assets keep their filenames. List additional package directories in `examples` to include references and bundles named after each package. Use distinct filenames in a dedicated output directory. The ZIP includes only this build's files.

### Render a guide

Save this as `layout.html`. Only `{{body}}` is required.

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

`#` sets the title. `##` and `###` populate the contents. Bloody Docs highlights fenced code at build time. Use `{{syntax}}` for the default colors or supply your own CSS.

## lint

`bloody-docs lint [DIR] --no-watch` checks names, duplicate tags and links. Missing comments are allowed. Use lint in CI: builds can succeed with warnings.

Add `--examples` to run plain and `blood`-fenced `@example` blocks as separate Blood tests. Other fenced languages are skipped. The temporary workspace copies the package’s Blood sources and lockfile, not sibling packages or data files. Run it on trusted code.

## serve

`bloody-docs serve [DIR] --port 8080` previews at [127.0.0.1:8080](http://127.0.0.1:8080/). For a guide, run `bloody-docs serve guide.md --template layout.html`.

## Automate the CLI

Readers run once. `build`, `lint` and `serve` watch until Ctrl+C. `--no-watch` runs `build` or `lint` once and keeps `serve` on a fixed page.

| Exit | Meaning |
| --- | --- |
| `0` | Success, including empty search results |
| `1` | Missing topic or symbol, invalid bundle, lint findings, compiler or file error |
| `2` | Invalid arguments or unsafe output path |

Diagnostics go to stderr. The lint summary goes to stdout.

## Read the JSON

`api.json` and bundle `entries` use the same array format. Look up symbols by name:

```sh
jq -r '.[] | select(.symbol.name == "catalog.greet") | .documentation.summary' api.json
```

Expected: `Greet the reader.`

| Field | Value |
| --- | --- |
| `symbol.name`, `symbol.file` | Qualified name and source path |
| `symbol.sig` | Signature, including declared services and failures |
| `symbol.doc` | Comment without `///` prefixes |
| `symbol.member_docs` | `{name, ty, doc}` records. `ty` can be `null`. |
| `documentation.summary` | Prose before the first recognized tag |
| `documentation.tags` | Ordered `{kind, subject, text}` records |
| `links` | `{label, target, status}` records. Only `resolved` links have a target. Other statuses: `missing`, `ambiguous`, `external`. |

## Parse one comment in Blood

Download the standalone module into `catalog`:

```sh
curl -fsSL https://raw.githubusercontent.com/SetupCZ/bloody-docs/v0.5.0/src/parser.blood -o parser.blood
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

`parse(raw: str) -> Doc` accepts `symbol.doc`. It returns `summary: str` and `tags: Vec<Tag>` in source order.

- `kind`: tag without `@`. Both return spellings become `returns`.
- `subject`: name for `param`, `typeParam`, `needs`, `fails` or `see`; otherwise empty.
- `text`: description and continuation lines, without the optional separator.

Empty input gives an empty summary and no tags. Unknown tags and fenced lines remain text.
