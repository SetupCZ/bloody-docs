# bloody-docs CLI reference

```text
Publish and query Blood package documentation.

Usage: bloody-docs <COMMAND>

Commands:
  build   Generate docs. Without --format or -o, use bloody-docs.json if present.
  lint    Check documentation tags and links against compiler metadata.
  serve   Preview documentation on 127.0.0.1. Stop with Ctrl+C.
  guide   Read a guide. Omit the package for the installed handbook.
  map     List public signatures, optionally filtered by name.
  show    Read a signature, description, requirements, failures and examples.
  search  Search guide text, signatures and comments case-insensitively.

Options:
  -h, --help  Print help

Run bloody-docs COMMAND --help for options. Start with bloody-docs guide list.
```

## build

```text
Generate docs. Without --format or -o, use bloody-docs.json if present.

Usage: bloody-docs build [OPTIONS] [INPUT]

Arguments:
  [INPUT]  Package directory (default: .) or Markdown file for HTML.

Options:
      --format <FORMAT>      md, html, json, bundle or cli. Default: md for a single export.
  -o, --output <OUTPUT>      Destination file or CLI directory. Defaults: index.md, index.html,
                             api.json, docs.json, dist/.
      --template <TEMPLATE>  HTML layout for a Markdown guide.
      --watch                Watch for changes (default).
      --no-watch             Disable watching. Build and lint exit after one pass.
  -h, --help                 Print help
```

## lint

```text
Check documentation tags and links against compiler metadata.

Usage: bloody-docs lint [OPTIONS] [DIR]

Arguments:
  [DIR]  Package directory (default: .).

Options:
      --examples  Run trusted Blood examples as tests in a temporary workspace.
      --watch     Watch for changes (default).
      --no-watch  Disable watching. Build and lint exit after one pass.
  -h, --help      Print help
```

## serve

```text
Preview documentation on 127.0.0.1. Stop with Ctrl+C.

Usage: bloody-docs serve [OPTIONS] [INPUT]

Arguments:
  [INPUT]  Package directory (default: .) or Markdown file for HTML.

Options:
      --port <PORT>          HTTP port. [default: 8080]
      --template <TEMPLATE>  HTML layout for a Markdown guide.
      --watch                Watch for changes (default).
      --no-watch             Disable watching. Build and lint exit after one pass.
  -h, --help                 Print help
```

## guide

```text
Read a guide. Omit the package for the installed handbook.

Usage: bloody-docs guide [OPTIONS] [PACKAGE] [TOPIC]

Arguments:
  [PACKAGE]  Package name or JSON bundle path.
  [TOPIC]    Topic ID or list to see available topics.

Options:
      --json  Return structured JSON.
      --ansi  Format a single topic or symbol for the terminal.
  -h, --help  Print help
```

## map

```text
List public signatures, optionally filtered by name.

Usage: bloody-docs map [OPTIONS] [PACKAGE] [PREFIX]

Arguments:
  [PACKAGE]  Package name or JSON bundle path.
  [PREFIX]   Qualified name prefix.

Options:
      --json  Return structured JSON.
  -h, --help  Print help
```

## show

```text
Read a signature, description, requirements, failures and examples.

Usage: bloody-docs show [OPTIONS] <SYMBOL_OR_PACKAGE> [SYMBOL]

Arguments:
  <SYMBOL_OR_PACKAGE>  Qualified symbol or package name or bundle path.
  [SYMBOL]             Qualified symbol when a package was supplied.

Options:
      --json  Return structured JSON.
      --ansi  Format a single topic or symbol for the terminal.
  -h, --help  Print help
```

## search

```text
Search guide text, signatures and comments case-insensitively.

Usage: bloody-docs search [OPTIONS] <TEXT_OR_PACKAGE> [TEXT]

Arguments:
  <TEXT_OR_PACKAGE>  Search text or package name or bundle path.
  [TEXT]             Search text when a package was supplied.

Options:
      --json  Return structured JSON.
  -h, --help  Print help
```

