# Workflows and JSON

Run `bloody-docs build` in a Blood package to publish its API, commands and guides together. Run `bloody-reader guide cli` for the [complete command reference](./cli.html), or `bloody-reader guide cli/build` for just the build flags.

| Task | Command |
| --- | --- |
| [Preview changes](#serve) | `bloody-docs serve` |
| [Check documentation](#lint) | `bloody-docs lint` |
| [Build once](#build) | `bloody-docs build` |
| [Publish offline docs](#publish-a-bundle) | `bloody-docs build --bundle` |
| [Ship a reader](#publish-a-docs-command) | `bloody-docs build --reader` |

To [read published docs](#query-published-docs), use `bloody-reader` and a bundle. If you used `bloody-docs guide`, `map`, `show` or `search` in 0.6, change the executable to `bloody-reader` and keep the arguments.

## Query published docs

The installed handbook works offline. Start with a whole guide when learning a workflow. For a specific task, append the section ID:

```sh
bloody-reader guide list
bloody-reader guide api
bloody-reader guide api/build
bloody-reader guide cli/serve --format=tty
bloody-reader guide api --format=md > workflows.md
```

`guide`, `map`, `show` and `search` default to `--format=tty` for terminal reading. Choose `--format=md` when saving or piping Markdown, and `--format=json` or `--json` for scripts. Standalone readers accept the same formats.

`guide` takes one topic, never a package name. To read another handbook, pass its file with `--bundle`. For example, `bloody-reader guide validation --bundle ./meter.docs.json` explains how to distinguish a failed sensor reading from a valid zero.

| Command | Result |
| --- | --- |
| `guide` | Version, introduction and all guide and section IDs |
| `guide list` | Top-level guides |
| `guide ID` | Complete guide, including examples and subsections |
| `guide ID/SECTION` | Just that section, including its subsections |
| `map [NAME] [PREFIX]` | Guide paths, commands and public signatures. A guide ID expands its sections. |
| `show [NAME] ID` | Exact guide, section, command or symbol. Structured commands and symbols take precedence. |
| `search [NAME] TEXT` | Case-insensitive matches in guides, commands and symbols |

For `map`, `show` and `search`, `NAME` looks for `NAME.docs.json`, then a matching `docs.json` in the current directory. You can also pass a JSON file path.

### Tab completion

Run the line for your shell after enabling shell completion. To keep it across sessions, add it to `~/.zshrc` after `compinit` or to `~/.bashrc`.

```sh
eval "$(bloody-reader completion zsh)"   # zsh
eval "$(bloody-reader completion bash)"  # Bash
```

For a library reader on `PATH`, replace `bloody-reader` with its command name. Try `meter show meter.sam` and press Tab. `guide` suggests topics; `map` and `show` also suggest commands and symbols. The reader loads the current bundle on each request. To complete an external bundle, put its path before the ID, as in `bloody-reader show ./meter.docs.json meter.sam`.

### Query from an agent

Add `--json` to any reader command. Download the [Meter example bundle](./meter.docs.json) and run these commands from its directory to find a sensor function and check its requirements:

```sh
bloody-reader search ./meter.docs.json sensor --json
bloody-reader show ./meter.docs.json meter.sample --json
bloody-reader guide validation --bundle ./meter.docs.json --json
```

`meter.sample` needs `Sensor` and can fail with `OutOfRange`. Look for those names in `services` and `failures`.

| Query | Fields |
| --- | --- |
| List, map or search | `package`, `symbols` and `commands` (counts), `overview`, `results` with `kind`, `id`, `title` |
| Command | `package`, `command` (the matching `cli.json` record) |
| Topic | `id`, `file`, `title`, `text`, plus `guide` for nested files |
| Symbol | `package`, `symbol`, `documentation`, `parameters`, `services`, `failures`, `links` |

`show` extracts names from the signature. Match them to `documentation.tags` by `subject` for the author’s explanation. An empty search returns `[]` in `results`.

## Build a workspace

Run `bloody-docs build` beside `workspace.blood` to build every declared member. Open `docs/site/index.html` to browse the packages.

```sh
bloody-docs build --package core  # Update docs/site/core/
bloody-docs build packages/core   # Write to packages/core/docs/site/
bloody-docs lint                  # Check all members
bloody-docs serve --package core  # Preview one member
```

Each member uses its own `bloody-docs.json` and gets a separate reference and bundle, such as `docs/site/core/core.docs.json`. Output paths replace underscores in package names with hyphens.

Use `--package NAME` (the manifest name) or a member directory for `serve`, `--bundle`, `--reader` or a single output file. `lint` also accepts `--package NAME`.

With `-o DIR`, a full build writes the overview and package directories to `DIR`. A selected build writes the package files directly to `DIR`.

## Build from Markdown

Start with a directory of Markdown files. The directory name becomes the command name.

```sh
mkdir -p manual/setup
printf '# Manual\n\nStart here.\n' > manual/README.md
printf '# Install\n\n## Linux\n\nDownload the archive.\n' > manual/setup/install.md
bloody-docs build manual --reader
./dist/manual guide list
./dist/manual map setup
./dist/manual map setup/install
./dist/manual show setup/install/linux
./dist/manual guide setup/install
./dist/manual guide setup/install/linux --format=md
./dist/manual search archive --json
```

`README.md` becomes `overview`. Other IDs follow relative paths without `.md`, so `Setup/First Run.md` becomes `setup/first-run`. Each `##` adds a section. A file wins a conflicting ID; the section gets `-2`, then `-3`. Rename files that normalize to the same ID. `list` is reserved.

The scan skips empty files, names starting with `.` or `_`, `node_modules` and the output directory. At a root with `package.json`, it selects `README.md` and the `docs/` tree. Pass another directory directly, for example `bloody-docs build build/docs` for generated TypeDoc pages. In a Blood package or workspace, use `--target guides` to select Markdown. Set `name` and `version` in `bloody-docs.json` to override the directory name and empty version.

```sh
bloody-docs build manual
bloody-docs serve manual
bloody-docs build manual/setup/install.md --bundle
```

The directory build writes `guides.md`, `index.html`, `guides.json`, the bundle and discovery indexes to `manual/docs/site/`. The HTML combines pages into one handbook. Relative links and image paths retain their original destinations. The last command exports one file as `docs.json`.

## Publish a docs command

From a library root, run:

```sh
bloody-docs build --reader
```

`--reader` copies the prebuilt `bloody-reader` beside `bloody-docs` into `dist/NAME`. Ship it with `dist/NAME.docs.json`. `NAME` comes from `package.blood`. Use `-o DIR` to choose another directory. Build once per target platform.

Readers put the directory on `PATH` and run `NAME guide`, `NAME guide list`, `NAME guide TOPIC`, `NAME map [PREFIX]`, `NAME show SYMBOL` or `NAME search TEXT`. Each accepts `--json`. Neither Blood nor a separate Bloody Docs installation is required.

This creates a separate executable. If your application already uses that command name, publish a bundle instead.

## Publish a bundle

```sh
bloody-docs build --bundle
bloody-reader guide list --bundle docs.json
```

Share `docs.json`. It contains `schema` (1), `package` (name and version), `topics`, [entries](#read-the-json) and `commands`. Older schema-1 bundles without `commands` read as API-only.

| Source | Topic ID |
| --- | --- |
| Complete README | `overview` |
| `docs/api.md` | `api` |
| `## Build` in that file | `api/build` |

Use `#` for the guide title, `##` for independently readable sections and `###` for details that belong with a section. For example, `## First build` becomes `api/first-build` in `docs/api.md`. A repeated heading gets `-2`. Headings in fenced examples stay in the example. Blood package discovery skips empty sections, nested directories and files in `docs/` starting with `.` or `_`.

### Agent index

Bundle and reader builds write `llms.txt` beside `docs.json` or the executable. A custom bundle such as `-o meter.docs.json` gets `meter.docs.llms.txt` so multiple packages can share a directory. Publish the index and bundle together. Run the example commands from their directory.

The index uses the first short README paragraph and shows queries for the published version. Builds refresh files with the generated footer. Remove that final comment to maintain your own index, or put your own file at the output path before building.

## Try it on a package

With [Blood](https://github.com/anomalyco/blood#get-started) and Bloody Docs on `PATH`, run this in a fresh directory. It creates a library, checks the example against the actual function and reads the generated guide offline.

```sh
mkdir -p catalog/docs
cd catalog
cat > package.blood <<'EOF'
Package { name: "catalog", version: "1.0.0" }
EOF
cat > lib.blood <<'EOF'
namespace catalog

/// Greet the reader.
/// @param name - Display name, without punctuation.
/// @example
/// assert catalog.greet("Ada") == "Hello, Ada!"
pub fn greet(name: str) -> str { "Hello, $name!" }
EOF
cat > docs/start.md <<'EOF'
# Greetings

## First call

Call `catalog.greet("Ada")` to get `Hello, Ada!`.

## Empty names

An empty name returns `Hello, !`. Supply a fallback before calling.
EOF
bloody-docs lint --examples
bloody-docs build
bloody-reader guide start --bundle docs/site/catalog.docs.json
bloody-reader guide start/first-call --bundle docs/site/catalog.docs.json
bloody-reader show docs/site/catalog.docs.json catalog.greet --json
```

The first guide query returns both sections. The second stops before **Empty names**. The symbol query returns `parameters: ["name"]` and the checked example. Rename `name` in the signature but leave `@param name` unchanged to see the lint diagnostic.

## build

Run `bloody-docs build` beside `package.blood`. It writes Markdown, HTML, JSON, an offline bundle and `llms.txt` to `docs/site/`. Use `--watch` to rebuild on save.

| Package contains | References |
| --- | --- |
| Public API | `reference.md`, `reference.html`, `reference.json` |
| A `cli.Command` implementation | `cli.md`, `cli.html`, `cli.json` |
| Both | Both sets of files, one bundle and one discovery index |

`--target` selects what to document. `--format` selects how to write it. Both are optional.

```sh
bloody-docs build
bloody-docs build --format html
bloody-docs build --target cli --format json
bloody-docs build --target api -o reference.md
```

Use `-o DIR` to change the destination. Directory builds always include JSON references, the named `.docs.json` bundle and `llms.txt`. `--format=html` adds HTML, `--format=md` adds Markdown and `--format=json` skips both. Omit the filter to get both presentations and the configured project extras.

`bloody-reader` reads the bundle for `guide`, `map`, `show` and `search`. A single reference JSON array lacks the package metadata and guides. `--bundle` and `--reader` are separate export modes: they write a portable `docs.json` or a standalone reader with its bundle in `dist/`, respectively, plus a discovery index. Run `build` separately for the site. To export just one file, specify its name with `-o FILE.md`, `-o FILE.html` or `-o FILE.json`.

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

Run `bloody-docs build`. Open `docs/site/cli.html` or read `cli.md` for a linked command index, usage lines and tables of arguments and options. Hidden options and commands are omitted.

Each `cli.json` record includes the command `id`, `path` as an array, `usage`, `description`, `sections`, `notes` and the original native `help` text. Each section has a `title` and `rows` of `label` and `description`.

Automatic discovery excludes the CLI root type and package entry point when looking for a library API. Other public declarations produce an API reference alongside the commands. Override discovery with `--target api`, `--target cli` or `--target both`, or set `"target"` in the project file. The same selection applies to bundles and readers.

Use dotted names for symbols and slash-separated IDs for commands. `show cli` reads the root command. Place `--` before a flag you want to search for.

```sh
bloody-reader guide cli/find --bundle docs/site/catalog.docs.json
bloody-reader map docs/site/catalog.docs.json cli/
bloody-reader show docs/site/catalog.docs.json cli/find --json
bloody-reader search docs/site/catalog.docs.json -- --limit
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
bloody-docs build guide.md --format html --template layout.html
```

`#` sets the title. `##` and `###` populate the contents. Default pages use Blood UI’s light and dark themes. Label code fences with a language such as `blood`, `ts`, `sh`, `json`, `python` or `sql`. Blood’s `syntax` lexer highlights recognized languages at build time; unlabelled and unknown fences stay plain. Custom layouts can use `{{syntax}}` for a standalone palette or supply their own CSS.

## lint

`bloody-docs lint [DIR]` checks names, duplicate tags and links. Missing comments are allowed. If a link is ambiguous, qualify the symbol: use `[[catalog.greet]]` instead of `[[greet]]`. If a tag names a missing parameter, compare it with the current signature before changing the prose.

Add `--examples` to run plain and `blood`-fenced `@example` blocks as separate Blood tests. Other fenced languages are skipped. The temporary workspace copies Blood sources and the lockfile, including declared workspace members for local dependencies. Run it on trusted code.

## serve

`bloody-docs serve [DIR] --port 8080` opens [127.0.0.1:8080](http://127.0.0.1:8080/) in your default browser once at startup. Use `bloody-docs serve --auto-open=disable` to keep live reload without opening a browser. For a guide, run `bloody-docs serve guide.md --template layout.html`.

Use `bloody-docs serve page.html` to preview a self-contained HTML file. The server serves one page from memory at `/` and `/index.html`.

Save a source file to rebuild. A failed rebuild keeps the last working page visible; check stderr if the page seems stale. Use `--port 8081` if another preview is already running.

## Automate the CLI

Use `bloody-docs lint` and `bloody-docs build` as-is in CI. Both run once and exit. During editing, `lint --watch` and `build --watch` rerun on changes until Ctrl+C.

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
