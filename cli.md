# bloody-docs CLI reference

Publish and query Blood package documentation.

```usage
bloody-docs <COMMAND>
```

| Command | Description |
| --- | --- |
| [`build`](#build) | Discover and document the package's CLI, public API or both. |
| [`lint`](#lint) | Check documentation tags and links against compiler metadata. |
| [`serve`](#serve) | Preview documentation on 127.0.0.1. Stop with Ctrl+C. |
| [`guide`](#guide) | Read a complete guide or one section of the installed handbook. |
| [`map`](#map) | List API signatures and CLI commands, optionally filtered by ID prefix. |
| [`show`](#show) | Read a symbol contract or a command's usage, arguments and options. |
| [`search`](#search) | Search guides, commands and API docs. Use -- before a flag name. |

| Option | Description |
| --- | --- |
| `-h, --help` | Print help |

Run bloody-docs COMMAND --help for options. Start with bloody-docs guide list.

## build

Discover and document the package's CLI, public API or both.

```usage
bloody-docs build [OPTIONS] [INPUT]
```

| Argument | Description |
| --- | --- |
| `[INPUT]` | Package directory (default: .) or Markdown file for HTML. |

| Option | Description |
| --- | --- |
| `--target <TARGET>` | Select api, cli or both. Default: auto-detect. |
| `--format <FORMAT>` | Select md, html or json. Directory builds always include JSON and the offline bundle. |
| `--bundle` | Export a portable offline bundle (docs.json). |
| `--reader` | Export a standalone documentation reader and bundle (dist/). |
| `-o, --output <OUTPUT>` | Destination directory (default: docs/site) or single output file. |
| `--template <TEMPLATE>` | HTML layout for a Markdown guide. |
| `--watch` | Rebuild on changes until Ctrl+C. |
| `--no-watch` | Build once and exit (default). |
| `-h, --help` | Print help |

## lint

Check documentation tags and links against compiler metadata.

```usage
bloody-docs lint [OPTIONS] [DIR]
```

| Argument | Description |
| --- | --- |
| `[DIR]` | Package directory (default: .). |

| Option | Description |
| --- | --- |
| `--examples` | Run trusted Blood examples as tests in a temporary workspace. |
| `--watch` | Check again on changes until Ctrl+C. |
| `--no-watch` | Check once and exit (default). |
| `-h, --help` | Print help |

## serve

Preview documentation on 127.0.0.1. Stop with Ctrl+C.

```usage
bloody-docs serve [OPTIONS] [INPUT]
```

| Argument | Description |
| --- | --- |
| `[INPUT]` | Package directory (default: .) or Markdown file for HTML. |

| Option | Description |
| --- | --- |
| `--port <PORT>` | HTTP port. Default: `8080` |
| `--template <TEMPLATE>` | HTML layout for a Markdown guide. |
| `--watch` | Watch for changes (default). |
| `--no-watch` | Serve a fixed preview without live reload. |
| `-h, --help` | Print help |

## guide

Read a complete guide or one section of the installed handbook.

```usage
bloody-docs guide [OPTIONS] [TOPIC]
```

| Argument | Description |
| --- | --- |
| `[TOPIC]` | Guide ID (api), section (api/build), or list. Omit for the full topic index. |

| Option | Description |
| --- | --- |
| `--bundle <BUNDLE>` | Read a JSON bundle file instead of the installed handbook. |
| `--format <FORMAT>` | Output: tty (default), md or json. |
| `--json` | Shorthand for --format=json. |
| `-h, --help` | Print help |

## map

List API signatures and CLI commands, optionally filtered by ID prefix.

```usage
bloody-docs map [OPTIONS] [PACKAGE] [PREFIX]
```

| Argument | Description |
| --- | --- |
| `[PACKAGE]` | Package name or JSON bundle path. |
| `[PREFIX]` | Symbol prefix or command prefix such as cli/. |

| Option | Description |
| --- | --- |
| `--format <FORMAT>` | Output: tty (default), md or json. |
| `--json` | Shorthand for --format=json. |
| `-h, --help` | Print help |

## show

Read a symbol contract or a command's usage, arguments and options.

```usage
bloody-docs show [OPTIONS] <SYMBOL_OR_PACKAGE> [SYMBOL]
```

| Argument | Description |
| --- | --- |
| `<SYMBOL_OR_PACKAGE>` | Symbol, command ID (cli/build), package name or bundle path. |
| `[SYMBOL]` | Symbol or command ID when a package was supplied. |

| Option | Description |
| --- | --- |
| `--format <FORMAT>` | Output: tty (default), md or json. |
| `--json` | Shorthand for --format=json. |
| `-h, --help` | Print help |

## search

Search guides, commands and API docs. Use -- before a flag name.

```usage
bloody-docs search [OPTIONS] <TEXT_OR_PACKAGE> [TEXT]
```

| Argument | Description |
| --- | --- |
| `<TEXT_OR_PACKAGE>` | Search text or package name or bundle path. |
| `[TEXT]` | Search text when a package was supplied. |

| Option | Description |
| --- | --- |
| `--format <FORMAT>` | Output: tty (default), md or json. |
| `--json` | Shorthand for --format=json. |
| `-h, --help` | Print help |

