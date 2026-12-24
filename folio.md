# folio

<a id="folio.Shelf"></a>

## folio.Shelf

Source: `lib.blood`

```blood
pub struct Shelf
```

A reading list in display order.

### Members

- `titles: std.Vec<str>` — Book titles, oldest addition first.

<a id="folio.bullet"></a>

## folio.bullet

Source: `lib.blood`

```blood
pub fn bullet(title: str) -> str
```

Format a title for a plain-text reading list.

### Deprecated

Use `folio.print_list` for complete lists.

### Parameters

- `title` — Book title without a list marker.

### Returns

A single bullet with no trailing newline.

### Examples

```blood
assert folio.bullet("A < B") == "• A < B"
```

<a id="folio.find"></a>

## folio.find

Source: `lib.blood`

```blood
pub fn find(shelf: Shelf, phrase: str) -> str fails { NotFound }
```

Find the first title containing a phrase.

### Remarks

Matching is case-sensitive. An empty phrase selects the first book.
See [`folio.Shelf`](#folio.Shelf) for the **display order**.

### Parameters

- `shelf` — The collection to search.
- `phrase` — A literal substring, such as "Sea".

### Returns

The matching title, including its original punctuation.

### Fails

- `NotFound` — No title matches, or the shelf is empty.

### Examples

```blood
let books = folio.Shelf { titles: ["Land & Sea", "Clouds"] }
assert folio.find(books, "Sea")? == "Land & Sea"
```

### See also

[`folio.print_list`](#folio.print_list) Print the entire shelf.

### Since

0.1.0

<a id="folio.first"></a>

## folio.first

Source: `lib.blood`

```blood
pub fn first<T: Copy>(items: Vec<T>, fallback: T) -> T
```

Take the first item from a nonempty collection, or use a fallback.

### Type parameters

- `T` — A copyable item type.

### Parameters

- `items` — Items in display order.
- `fallback` — Value to use for an empty collection.

### Returns

The first item or `fallback`.

### Examples

```blood
assert folio.first<u64>([1, 2], 0) == 1
```

<a id="folio.print_list"></a>

## folio.print_list

Source: `lib.blood`

```blood
pub fn print_list(shelf: Shelf) needs { std.sys.Stdio } fails { std.sys.IoError }
```

Print one book per line, in shelf order.

### Parameters

- `shelf` — Books to send to standard output.

### Needs

- `std.sys.Stdio` — Writes the formatted list.

### Fails

- `std.sys.IoError` — The output stream refused a write.

### Examples

```blood
folio.print_list(folio.Shelf { titles: ["Dune", "Emma"] })?
```

