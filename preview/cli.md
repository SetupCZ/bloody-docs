# bloody-docs CLI reference

Publish Blood packages and Markdown guides.

```usage
bloody-docs <COMMAND>
```

| Command | Description |
| --- | --- |
| [`build`](#build) | Build documentation once from a Blood package or Markdown. |
| [`lint`](#lint) | Check documentation tags and links against compiler metadata. |
| [`serve`](#serve) | Open a local preview and reload on changes. Stop with Ctrl+C. |

| Option | Description |
| --- | --- |
| `-h, --help` | Print help |

Run bloody-docs COMMAND --help for options. Read documentation with bloody-reader guide list.

## build

Build documentation once from a Blood package or Markdown.

```usage
bloody-docs build [OPTIONS] [INPUT]
```

| Argument | Description |
| --- | --- |
| `[INPUT]` | Package, Markdown directory (default: .), or Markdown file. |

| Option | Description |
| --- | --- |
| `--target <TARGET>` | Select api, cli, both or guides. Default: auto-detect. |
| `--format <FORMAT>` | Select md, html or json. Directory builds always include JSON and the offline bundle. |
| `--bundle` | Export a portable offline bundle (docs.json). |
| `--reader` | Export a standalone documentation reader and bundle (dist/). |
| `-o, --output <OUTPUT>` | Destination directory (default: docs/site) or single output file. |
| `--template <TEMPLATE>` | HTML layout for a Markdown guide. |
| `--watch` | Rebuild on changes until Ctrl+C. |
| `-h, --help` | Print help |

Run 'bloody-docs build --help-all' to include hidden options.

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
| `-h, --help` | Print help |

Run 'bloody-docs lint --help-all' to include hidden options.

## serve

Open a local preview and reload on changes. Stop with Ctrl+C.

```usage
bloody-docs serve [OPTIONS] [INPUT]
```

| Argument | Description |
| --- | --- |
| `[INPUT]` | Package or Markdown directory (default: .), Markdown file or HTML file. |

| Option | Description |
| --- | --- |
| `--port <PORT>` | HTTP port. Default: `8080` |
| `--auto-open <AUTO_OPEN>` | Open the preview in the default browser. Use --auto-open=disable to skip. Default: `enable` |
| `--template <TEMPLATE>` | HTML layout for a Markdown guide. |
| `-h, --help` | Print help |

Run 'bloody-docs serve --help-all' to include hidden options.

