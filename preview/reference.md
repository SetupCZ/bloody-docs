# Bloody Docs

<a id="bloody_docs.main"></a>

## bloody_docs.main

Source: `src/cli.blood`

```blood
pub fn main() -> u8
```

Command-line entry point for `bloody-docs`. Run the executable to build or query a package.

### Remarks

For a Blood program that needs to read a single comment, call [`bloody_docs.parser.parse`](#bloody_docs.parser.parse).
For a package index, run `bloody-docs build --format json --no-watch` and read `api.json`.

### Returns

`0` on success, `1` for lint or processing errors, `2` for invalid arguments.

### Examples

```sh
bloody-docs guide list
bloody-docs show bloody_docs.parser.parse --json
```

### See also

[`bloody_docs.parser.parse`](#bloody_docs.parser.parse) Parse one comment directly in Blood.

<a id="bloody_docs.parser.Doc"></a>

## bloody_docs.parser.Doc

Source: `src/parser.blood`

```blood
pub struct Doc
```

A comment split into prose and an ordered list of documentation tags.

### Remarks

An empty comment produces an empty summary and no tags.

### Members

- `summary: str` — All prose before the first recognized tag, with outer whitespace removed.
- `tags: std.Vec<Tag>` — Tags in source order, including repeated examples and references.

### See also

[`bloody_docs.parser.parse`](#bloody_docs.parser.parse) Parse a comment from compiler metadata.

### Since

0.1.0

<a id="bloody_docs.parser.Tag"></a>

## bloody_docs.parser.Tag

Source: `src/parser.blood`

```blood
pub struct Tag
```

One documentation tag, including any continuation lines.

### Remarks

A parameter tag such as `@param limit - Maximum rows.` has kind
`param`, subject `limit`, and text `Maximum rows.`.

### Members

- `kind: str` — Tag name without the leading `@`. Both return spellings become `returns`.
- `subject: str` — Name after `@param`, `@typeParam`, `@needs`, `@fails` or `@see`. Empty otherwise.
- `text: str` — Remaining text, with the optional separator after the subject removed.

### See also

[`bloody_docs.parser.Doc`](#bloody_docs.parser.Doc) The enclosing comment.

### Since

0.1.0

<a id="bloody_docs.parser.parse"></a>

## bloody_docs.parser.parse

Source: `src/parser.blood`

```blood
pub fn parse(raw: str) -> Doc
```

Extract a summary and ordered tags from one raw `doc` string returned by `blood --json show --docs`.

### Remarks

Copy `src/parser.blood` into your Blood package to use this function offline.
If you already have Bloody Docs JSON, read `documentation.summary` and `documentation.tags` directly.

A recognized tag starts a block at the beginning of a trimmed line.
Unknown tags stay in the current block. Triple-backtick fences protect
lines that would otherwise start a tag. Parsing requires no package or I/O.

### Parameters

- `raw` — The compiler's `doc` string, without `///` prefixes.

### Returns

A [`Doc`](#bloody_docs.parser.Doc) with tags in source order.

### Examples

```blood
let raw = "Read a page.\n@param index - Zero-based page number.\n@returns The page title."
let doc = bloody_docs.parser.parse(raw)
assert doc.summary == "Read a page."
let help = for tag in doc.tags {
    if tag.kind == "param" && tag.subject == "index" { break tag.text.clone() }
} else { "" }
assert help == "Zero-based page number."
```

### See also

[`bloody_docs.parser.Tag`](#bloody_docs.parser.Tag) How to interpret a tag's fields.

### Since

0.1.0

