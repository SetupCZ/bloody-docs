# Bloody Docs

<a id="bloody_docs.main"></a>

## bloody_docs.main

Source: `cli.blood`

```blood
pub fn main() -> u8
```

Build, lint or preview a Blood package. Each command watches for edits by default.

### Remarks

Use `--no-watch` for a single build or lint pass. The preview
server keeps serving the last successful page when a rebuild fails.

### Returns

`0` on success, `1` for lint or processing errors, `2` for invalid arguments.

### Examples

```sh
bloody-docs build --no-watch
bloody-docs lint --no-watch
bloody-docs serve --port 8080
```

### See also

[`bloody_docs.parser.parse`](#bloody_docs.parser.parse) Parse one comment directly in Blood.

<a id="bloody_docs.parser.Doc"></a>

## bloody_docs.parser.Doc

Source: `parser.blood`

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

Source: `parser.blood`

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

Source: `parser.blood`

```blood
pub fn parse(raw: str) -> Doc
```

Split one compiler comment into a summary and tags.

### Remarks

A recognized tag starts a block at the beginning of a trimmed line.
Unknown tags stay in the current block. Triple-backtick fences protect
lines that would otherwise start a tag. Parsing requires no package or I/O.

### Parameters

- `raw` — The compiler's `doc` string, without `///` prefixes.

### Returns

A [`bloody_docs.parser.Doc`](#bloody_docs.parser.Doc) with tags in source order.

### Examples

```blood
let doc = bloody_docs.parser.parse("Read a page.\n@param index - Zero-based page number.")
assert doc.summary == "Read a page."
assert doc.tags[0].subject == "index"
```

### See also

[`bloody_docs.parser.Tag`](#bloody_docs.parser.Tag) How to interpret a tag's fields.

### Since

0.1.0

