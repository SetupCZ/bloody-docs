# Workflows and JSON

See the [generated CLI reference](./cli.html) for flags and defaults. From a Blood package directory:

| Task | Command |
| --- | --- |
| [Preview changes](#serve) | `bloody-docs serve` |
| [Check documentation](#lint) | `bloody-docs lint --no-watch` |
| [Build once](#build) | `bloody-docs build --no-watch` |
| [Publish offline docs](#publish-a-bundle) | `bloody-docs build --bundle --no-watch` |
| [Ship a reader](#publish-a-docs-command) | `bloody-docs build --reader --no-watch` |

To [read published docs](#query-published-docs), you only need the CLI and a bundle.

## Query published docs

The installer includes the Bloody Docs handbook. List its topics and open this page’s `build` section offline:

```sh
bloody-docs guide list
bloody-docs guide api/build
```

Add `--ansi` to `guide TOPIC` or `show SYMBOL` for terminal formatting. The default is plain Markdown.

For another library, pass its bundle name or JSON path.

| Command | Result |
| --- | --- |
| `guide NAME` | Version, overview and topics |
| `guide NAME list` | Topic IDs and titles |
| `guide NAME ID` | One topic |
| `map NAME [PREFIX]` | Public signatures and commands matching the ID prefix |
| `show [NAME] ID` | Symbol contract or command usage, arguments and options |
| `search NAME TEXT` | Case-insensitive matches in guides, commands and symbols |

`NAME` looks for `NAME.docs.json`, then a matching `docs.json` in the current directory. You can also pass a JSON file path.

### Query from an agent

Add `--json` to any reader command. Download the [Meter example bundle](./meter.docs.json) and run these commands from its directory to find a sensor function and check its requirements:

```sh
bloody-docs search ./meter.docs.json sensor --json
bloody-docs show ./meter.docs.json meter.sample --json
```

`meter.sample` needs `Sensor` and can fail with `OutOfRange`. Look for those names in `services` and `failures`.

| Query | Fields |
| --- | --- |
| List, map or search | `package`, `symbols` and `commands` (counts), `overview`, `results` with `kind`, `id`, `title` |
| Command | `package`, `command` (the matching `cli.json` record) |
| Topic | `id`, `file`, `title`, `text` |
| Symbol | `package`, `symbol`, `documentation`, `parameters`, `services`, `failures`, `links` |

`show` extracts names from the signature. Match them to `documentation.tags` by `subject` for the author’s explanation. An empty search returns `[]` in `results`.

## Publish a docs command

From a library root, run:

```sh
bloody-docs build --reader --no-watch
```

Ship `dist/NAME` and `dist/NAME.docs.json` together. `NAME` comes from `package.blood`. Use `-o DIR` to choose another directory. Build once per target platform.

Readers put the directory on `PATH` and run `NAME guide`, `NAME guide list`, `NAME guide TOPIC`, `NAME map [PREFIX]`, `NAME show SYMBOL` or `NAME search TEXT`. Each accepts `--json`. Neither Blood nor a separate Bloody Docs installation is required.

This creates a separate executable. If your application already uses that command name, publish a bundle instead.

## Publish a bundle

```sh
bloody-docs build --bundle --no-watch
bloody-docs guide docs.json list
```

Share `docs.json`. It contains `schema` (1), `package` (name and version), `topics`, [entries](#read-the-json) and `commands`. Older schema-1 bundles without `commands` read as API-only.

| Source | Topic ID |
| --- | --- |
| README introduction | `overview` |
| `docs/api.md` | `api` |
| `## Build` in that file | `api/build` |

The builder skips empty sections, nested directories and files in `docs/` starting with `.` or `_`.

### Agent index

Bundle and reader builds write `llms.txt` beside `docs.json` or the executable. A custom bundle such as `-o meter.docs.json` gets `meter.docs.llms.txt` so multiple packages can share a directory. Publish the index and bundle together. Run the example commands from their directory.

The index uses the first short README paragraph and shows queries for the published version. Builds refresh files with the generated footer. Remove that final comment to maintain your own index, or put your own file at the output path before building.

## Try it on a package

With [Blood](https://github.com/anomalyco/blood#get-started) installed:

```sh
blood new catalog --lib
cd catalog
```

Add `/// Greet the reader.` above `pub fn greet()` in `lib.blood`.

## build

Run `bloody-docs build` beside `package.blood`. It watches for changes and writes Markdown, HTML, JSON, an offline bundle and `llms.txt` to `docs/site/`. Use `--no-watch` for a single build.

| Package contains | References |
| --- | --- |
| Public API | `reference.md`, `reference.html`, `reference.json` |
| A `cli.Command` implementation | `cli.md`, `cli.html`, `cli.json` |
| Both | Both sets of files, one bundle and one discovery index |

`--target` selects what to document. `--format` selects how to write it. Both are optional.

```sh
bloody-docs build --no-watch
bloody-docs build --format html --no-watch
bloody-docs build --target cli --format json --no-watch
bloody-docs build --target api -o reference.md --no-watch
```

Use `-o DIR` to change the destination, or `-o FILE.md`, `-o FILE.html` or `-o FILE.json` for a single reference. A format filter writes just the selected reference files. Use `--bundle` for a portable `docs.json` or `--reader` for a standalone reader in `dist/`.

### Project build

To customize the build, save `bloody-docs.json` beside `package.blood`. All fields are optional. Paths are relative to the package directory.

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

Add installation instructions, agent guidance or examples to the Markdown `introduction` file. Bloody Docs inserts it between the generated summary and bundle links. Remove the generated footer to own the whole index.

`llms.txt` links each published reference and includes runnable queries for each. Set `queryTopics` to guide IDs such as `["overview", "guide/install"]` to feature specific guides alongside those queries. The build checks that each topic exists.

Guides share a template. Alongside `{{title}}` (the guide heading), use `{{package}}`, `{{version}}` and `{{blood}}` for the package name, package version and compiler version. Assets keep their filenames. List additional package directories in `examples` to include references and bundles named after each package. Use distinct filenames in a dedicated output directory. The ZIP includes only this build's files.

### Generate a CLI reference

Bloody Docs finds `@derive(cli.Command)` through the compiler, including private structs and enums. For example:

```blood
namespace catalog

/// Manage a catalog.
@derive(cli.Command)
@cli.Command(name: "catalog")
priv enum Commands {
    /// Find a book by title.
    Find {
        /// Title to search for.
        @cli.Command(positional: true)
        title: str,
        /// Maximum results.
        @cli.Command(short: "n", default: "10")
        limit: u64,
    },
}
```

With one command type, no configuration is needed. If multiple types implement `cli.Command`, select the root in `bloody-docs.json`:

```json
{ "cli": "catalog.Commands" }
```

Run `bloody-docs build --no-watch`. Open `docs/site/cli.html` or read `cli.md` for a linked command index, usage lines and tables of arguments and options. Hidden options and commands are omitted.

Each `cli.json` record includes the command `id`, `path` as an array, `usage`, `description`, `sections`, `notes` and the original native `help` text. Each section has a `title` and `rows` of `label` and `description`.

Automatic discovery excludes the CLI root type and package entry point when looking for a library API. Other public declarations produce an API reference alongside the commands. Override discovery with `--target api`, `--target cli` or `--target both`, or set `"target"` in the project file. The same selection applies to bundles and readers.

Use dotted names for symbols and slash-separated IDs for commands. `show cli` reads the root command. Place `--` before a flag you want to search for.

```sh
bloody-docs guide docs/site/catalog.docs.json cli/find
bloody-docs map docs/site/catalog.docs.json cli/
bloody-docs show docs/site/catalog.docs.json cli/find --json
bloody-docs search docs/site/catalog.docs.json -- --limit
```

The root topic is `cli`. Both `--bundle` and `--reader` include these topics. Reserve `docs/cli.md` for the generator.

Bloody Docs compiles and runs a helper in a temporary copy of the package to inspect `cli.describe`. The helper calls the command specification, not your application's entry point. Use trusted packages with self-contained Blood sources and a lockfile for external dependencies.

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

`reference.json` and bundle `entries` use the same array format. Look up symbols by name:

```sh
jq -r '.[] | select(.symbol.name == "catalog.greet") | .documentation.summary' docs/site/reference.json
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
