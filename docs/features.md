# Blood feature guide

## Documenting Blood features

[Meter](https://github.com/SetupCZ/bloody-docs/blob/main/examples/meter/lib.blood) is a sample Blood library that reads sensor data. Compare its comments with the generated [HTML](https://setupcz.github.io/bloody-docs/meter.html), [Markdown](https://setupcz.github.io/bloody-docs/meter.md), [JSON](https://setupcz.github.io/bloody-docs/meter.json) or [offline bundle](https://setupcz.github.io/bloody-docs/meter.docs.json).

### Start with one decision

Should a caller retry a failed reading?

```blood
/// Read a sensor once and reject invalid percentages.
/// @needs Sensor - Supplies one raw reading. Provide `Fixed` for a repeatable result.
/// @returns The unchanged reading, in the inclusive range `0..=100`.
/// @fails OutOfRange - The reading exceeds 100. The failed sample is not retried.
/// @example
/// provide { meter.Fixed } {
///     assert meter.sample()? == 50
/// }
/// @see meter.Sensor.read - Read the raw value without validation.
/// @since 0.1.0
pub fn sample() -> u64 needs { Sensor } fails { OutOfRange } {
    let raw = Sensor.read()
    if raw > MAX { fail OutOfRange { raw } }
    raw
}
```

The signature names `OutOfRange`. The comment says the function reads once and never retries.

### Which tags are worth writing?

Use `@needs` for the reason a service is required, `@fails` for the trigger and partial effects, and `@example` for setup. See [all ten tags](https://setupcz.github.io/bloody-docs/#tag-reference).

## Declarations and data

### Packages, namespaces and visibility

| Declaration | Document |
| --- | --- |
| Package or workspace | Installation, dependencies, grants, namespaces and supported versions in the README |
| Public constructor with private fields | How to create a valid value and release it |
| Constant | Value, units and inclusive limits. `meter.MAX` is 100 percent. |
| Refined type | Accepted range and safe conversion. `Percent.check(101)` returns `.None`. |
| `main` | Arguments, output streams and exit codes |

### Structs, defaults and fields

Put shared rules on the type. Describe defaults and units on each field.

```blood
/// A reading paired with the label supplied by the device.
/// @typeParam T - The measured value, in the device's own units.
pub struct Reading<T> {
    /// Human-readable device name. An empty name means the device is anonymous.
    pub label: str,
    /// The original measurement, before rounding.
    pub value: T,
}
```

### Enums, payloads and patterns

Explain how absence differs from a zero reading:

```blood
/// Outcome of an optional measurement.
@derive(Copy)
pub enum Observation {
    /// The sensor did not produce a sample.
    Absent,
    /// `raw` is the unvalidated integer, even if it exceeds 100.
    Present { raw: u64 },
}
```

Name payload fields in the variant comment. Show matching in `@example`.

### Methods, constructors and traits

Use the receiver’s declared name: `@param error` for `error.excess()`. Put implementer obligations on the trait and caller guidance on each operation. Document concrete behavior on the type; `impl` records have no separate entry.

## Functions and ownership

### Arguments, generics and callbacks

State units, valid ranges and defaults. For generics, explain what `T` represents. For callbacks, specify order, call count and early exits.

```blood
/// Convert each measurement and return the largest converted value.
/// @param values - Counts in acquisition order. Empty input is allowed.
/// @param convert - Called once per count, in order, even after a tie.
/// @returns The largest result, or `0` for an empty slice.
/// @example assert meter.peak([2, 5]) { n => n * 2 } == 10
pub fn peak(values: [u64], convert: u64 -> u64) -> u64 {
    let best: u64 = 0
    for n in values {
        let next = convert(n)
        if next > best { best = next }
    }
    best
}
```

Explain `.None`, `.Err` and tuple positions in `@returns`. A returned `.Err` is data, not a `fails` declaration.

### Borrowing, mutation and transfer

| Signature | What callers need to know |
| --- | --- |
| `reading: Reading<T>` | What must stay alive |
| `mut current: u64` | What changes, including on failure |
| `move reading: Reading<T>` | What gets consumed or transferred |
| `view str from { reading }` | How long the view lasts and when to copy it |
| `linear` | Who must release or consume the value exactly once |
| `Copy`, `.clone()`, arena storage | Copy cost and what must outlive the scope |

```blood
/// Borrow the label of a count reading.
/// @param reading - Keeps the returned text alive.
/// @returns A view into `reading`. Copy it to retain it independently.
pub fn label(reading: Reading<u64>) -> view str from { reading } {
    reading.label
}
```

Show call-site syntax: `meter.record(mut value, 9, .Peak)` or `meter.take(move reading)`.

### Text, buffers and collections

| Type | Specify |
| --- | --- |
| `str`, bytes | Encoding, normalization, case sensitivity, byte vs character offsets |
| Slices and views | Length, index origin, end bounds and UTF-8 boundaries |
| Buffers and streams | Append vs overwrite, short reads, EOF and partial writes |
| Maps and iterators | Key equality, duplicates, traversal order and early exit |

## Effects, errors and contracts

### Services, layers and bundles

Use the exact service or bundle name from `needs`. Explain provider setup in `@example`. Describe defaults, lifetime and concurrency on the layer.

```blood
/// Services needed for a measurement session.
/// @remarks Includes {@link meter.Sensor}. Supply `Fixed` for offline tests.
pub bundle Instruments = { Sensor }

/// Read the sensor once and return `false` if the sample exceeds 100.
/// This consumes the sample, so a later call to `sample` reads a new value.
pub fn ready() -> bool needs { Instruments } {
    Sensor.read() <= MAX
}
```

`ready` consumes a reading. A later `sample()` reads again.

### Failures, fallbacks and cleanup

| Case | What to explain |
| --- | --- |
| Declared failure | One `@fails` per error type. Include triggers, recovery and partial effects. |
| Fallback | Explain when zero means failure. Link to the call that preserves the error. |
| Callback failure | Whether processing stops and earlier writes remain |
| `defer`, `errdefer` | What gets cleaned up and who owns the result |
| Trap | State the condition in `@param` or `@remarks`. Callers cannot catch it. |

### Preconditions and postconditions

Blood 0.0.20 omits the postcondition expression from this signature. State the bounds explicitly:

```blood
/// Convert an already validated percentage to basis points.
/// @param percent - Must be at most `100`. Validate external input first.
/// @returns An integer between 0 and 10,000, inclusive.
/// @remarks A violated precondition is not a recoverable sensor failure.
pub fn basis_points(percent: u64) -> u64
    requires percent <= 100
    ensures { result => result <= 10000 } {
    percent * 100
}
```

## Runtime and integration

### Concurrency and time

For tasks, name who joins or cancels them. For races, specify first completion vs first success. For channels and locks, describe blocking, capacity, shutdown and release duties.

```blood
/// @param timeout - Milliseconds for the whole batch, not per worker.
/// @remarks Results follow input order. Callbacks may overlap.
/// Cancellation waits for workers to finish cleanup.
```

### FFI, representation and portability

| Boundary | Specify |
| --- | --- |
| External functions | Symbol, calling convention, supported targets, callback lifetime and error translation |
| Pointers and slices | Nullability, alignment, length units, terminators, aliasing and deallocator |
| Shared layouts | Active union member, tags, byte order, padding and version guarantees |
| WebAssembly | Host imports and allocation ownership |

### Numeric behavior and performance

State rounding, overflow, precision loss and SIMD alignment requirements. Separate guaranteed budgets from benchmarks. Include input size, target and compiler version with measurements.

## Check the coverage yourself

From the Bloody Docs checkout:

```sh
(cd examples/meter && blood check && blood test)
bloody-docs lint examples/meter --no-watch
bloody-docs build examples/meter --format json --no-watch -o meter.json
```

### What the audit found

On Blood 0.0.20, `symbol.sig` omits constant values, bundle members and some postconditions. Ownership modes and view origins remain visible.

Lint checks names, duplicates and links. Review spelling, tag placement and versions yourself. Run examples as Blood tests.

To see two intentional errors, run `bloody-docs lint fixtures/contracts --no-watch`.
