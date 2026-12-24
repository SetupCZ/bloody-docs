## Documenting Blood features

**All ten tags have a use. They do not describe every language feature on
their own.** A parameter name can be checked against a signature. A promise
that a callback runs exactly once, or that a borrowed value stays valid until
the next write, needs words and usually a test.

This guide covers the public API features and caller-visible behavior in the
Blood 0.0.20 compiler guides. It distinguishes what Bloody Docs 0.1.0 extracts
from what you have to explain. The examples follow one package,
[meter](https://github.com/SetupCZ/bloody-docs/blob/main/examples/meter/lib.blood),
from a raw sensor reading to a validated percentage.

### Start with one decision

What must the caller decide before using this API? Put the answer next to the
declaration. For `sample`, the caller needs to supply a sensor and decide
what to do with an out-of-range value:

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

`Sensor` and `OutOfRange` come from the signature. **One read, no retry,
inclusive bounds** come from the comment. The function takes no arguments,
so `@param` would be a mistake. Put `///` on every line; Blood 0.0.20
rejects `/** ... */` blocks.

### Which tags are worth writing?

| Tag | Use it when… | What lint checks |
| --- | --- | --- |
| `@param name - text` | A value has units, a valid range, a mutation or a consumption rule. | Name and duplicates. Use `current`, not `mut current`. |
| `@typeParam T - text` | Readers need to know what a generic placeholder represents. | Name and duplicates, not trait satisfaction. |
| `@returns text` | The return type leaves choices open: which item, which unit, which sentinel? | Duplicates, including the `@return` alias. Skip it on unit functions and types. |
| `@needs Service - text` | A caller must provide a service or bundle. Explain why and how often it is used. | Exact outer signature name and duplicates. |
| `@fails Error - text` | A declared failure has a trigger, recovery action or partial effect. | Exact outer error type and duplicates. |
| `@remarks text` | A guarantee spans several inputs, calls or effects. | Duplicates. Use one block with paragraphs. |
| `@example` | A call is easier to show than explain. Include setup and the expected outcome. | Repeatable. Examples are displayed, not compiled or run. |
| `@see package.symbol - text` | A related API solves a different problem. Say when to choose it. | Repeatable. Target must be a public symbol in the same reference. |
| `@deprecated text` | Existing callers need a replacement and a reason to migrate. | Duplicates. No compiler deprecation or migration check. |
| `@since version` | Users support several releases and need a minimum version. | Duplicates. Version syntax and release history are not checked. |

Use the **summary** for the ordinary case. Use `{@link meter.Sensor}` in a
sentence and `@see` for a separate recommendation. For other packages use an
ordinary HTTPS link. A short summary is enough for a self-explanatory item.
No tag is mandatory.

## Declarations and data

### Packages, namespaces and visibility

| Blood feature | Where to document it | Example of useful wording |
| --- | --- | --- |
| `package.blood`, `workspace.blood`, dependencies, grants, capabilities | Package README. Show installation, version, required grants and a minimal app. | “The host grants filesystem access to the recorder. In-memory readings need none.” |
| `namespace`, qualified names, prelude | README for the module map; `@example` for exact usage. | “Call `meter.sample()` from another package.” |
| `pub`, `priv`, construction restrictions | Public type or constructor. Private declarations and private fields do not get public entries. | “Construct with `open`; the cache is initialized there.” |
| `pub const` | Summary, including the literal value if part of the contract, units and inclusivity. | “`MAX` is 100 percent, inclusive.” The generated signature only says `pub const MAX: u64`. |
| Refined `type ... where` | State the accepted interval, checked conversion, and trap behavior. | “Use `Percent.check(n)` for external input; 101 yields `.None`.” |
| Entry points and tests | Document a public `main` with exit codes and effects. Put invocation, flags and test commands in the README. | “Exit 1 means invalid input. Diagnostics go to stderr.” |

### Structs, defaults and fields

Put the invariant on the type. Put a bare `///` description above each
field. Field comments become **Members**, not separate function-style tag
blocks. Describe defaults and whether an omitted value differs from an
explicit zero. Explain struct update syntax (`..old`) if it transfers data
the caller might reuse.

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

For recursive structures using `Box` or `Vec`, describe the base case,
whether cycles are possible and any depth limit. For a tuple, name each
position in `@returns`, for example “`.0` is the count; `.1` is the number
of dropped samples.”

### Enums, payloads and patterns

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

Use variant prose for unit, positional and named payloads. Name the payload
fields in that prose. Use an `@example` on the enum or the function returning
it to demonstrate an exhaustive `match`, a guard, `if ... is`, or
`let ... else`. Explain whether `.Absent` differs from `.Present { raw: 0 }`.
Patterns and guards are not independent reference entries.

### Methods, constructors and traits

`meter.OutOfRange.excess` is a method. Document the first argument by its
declared name (`@param error`), even when the example uses `error.excess()`.
For `new`, `open` and `from_*`, describe initial state, acquired resources,
failure cleanup and the matching release operation.

```blood
/// A source of comparable, nonnegative counts.
/// @remarks Repeated reads of the same snapshot must agree.
pub trait Counted {
    /// Read the number of samples in a snapshot.
    /// @param snapshot - Snapshot to inspect without consuming it.
    /// @returns The number of samples, including duplicates.
    fn count(snapshot: Self) -> u64;
}
```

State implementer obligations on the trait. Each operation gets its own
entry, here `meter.Counted.count`. `impl` records are excluded. Put
implementation-specific behavior on the concrete type or its public methods.
For derived `Eq`, `Ord`, `Copy`, JSON or other implementations, explain
observable equality, ordering, copy cost or wire format. A derive attribute
is not a separate documentation page.

## Functions and ownership

### Arguments, generics and callbacks

| Feature | How to document it |
| --- | --- |
| Integers, floats, booleans | `@param` names the unit, range and boundary. State rounding, NaN handling or what `true` enables where relevant. |
| Generic parameters and bounds | Use `@typeParam T` for the role of `T`. Explain the consequence of `Copy`, `Discard`, `?Discard` or a trait bound. Show explicit type arguments when inference needs help. |
| Inline closures and function parameters | Use `@param` for the callback. State invocation count, ordering, mutation, short-circuiting and how a callback failure reaches the caller. |
| `Option`, `Result`, tuples and unit | Explain `.None`, `.Err` or each tuple position in `@returns`. A returned `.Err` is data, not a declared `fails` effect. For `()`, describe the change in the summary. |
| `if`, `match`, ranges, `for`, `while`, `loop`, `break`, `continue` | Describe the visible selection rule, traversal order, empty input, tie-breaking or termination. Keep local variable and control-flow explanations in `//` comments. |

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

### Borrowing, mutation and transfer

| Signature feature | What the caller needs to know | Example |
| --- | --- | --- |
| Read borrow `x: T` | Whether the result depends on the input's storage. | `@param reading - Keeps the returned text alive.` |
| Exclusive borrow `mut x: T` | What changes and what stays changed on failure. | `@param current - Stored value, updated in place.` |
| Transfer `move x: T` | What is consumed, including on early exits. | `@param reading - Consumed, including the label.` |
| Returned `view`, `from { ... }` | Which input lends the storage and how to keep a copy. | `@returns A view into reading. Copy it to retain it independently.` |
| Linear resources | Who must close, join, consume or release exactly once. | `@param ticket - Consumed. Do not retry with the same ticket.` |
| Affine values, `.clone()`, `Copy` | Whether a result is borrowed, copied or moved; cost if important. | `@returns The original value, transferred without cloning.` |
| Arena and other scoped storage | Describe the enclosing `provide` scope and what must be copied before leaving. | `@remarks Copy the bytes before leaving the arena.` |

```blood
/// Borrow the label of a count reading.
/// @param reading - Keeps the returned text alive.
/// @returns A view into `reading`. Copy it to retain it independently.
pub fn label(reading: Reading<u64>) -> view str from { reading } {
    reading.label
}
```

In an `@example`, use `meter.record(mut value, 9, .Peak)` and
`meter.take(move reading)` so readers see the call-site syntax. For dot
calls, describe mutations even when the receiver's `mut` is implicit.

### Text, buffers and collections

| Feature | Details worth recording |
| --- | --- |
| `str`, interpolation, raw strings, byte literals | Encoding, escaping, normalization, case sensitivity and whether offsets count bytes or characters. Show exact input and output in `@example`. |
| `[T]`, `[T; N]`, slices and `view str` | Required length, inclusive or exclusive end, index origin, UTF-8 boundaries and whether storage is borrowed. |
| `buf`, `Vec`, `Bytes`, readers and writers | Whether calls append or overwrite, allocation and copy behavior, short reads, EOF, framing and bytes left after an error. |
| `Map`, `Set`, iterators and traversal | Key equality, duplicates, iteration order, whether values are moved or borrowed, and whether an early exit consumes the rest. |

For example, “`@returns` The number of **bytes appended**, excluding the
delimiter; zero means EOF” answers three questions that `-> u64` cannot.

## Effects, errors and contracts

### Services, layers and bundles

| Construct | Where the explanation goes |
| --- | --- |
| `service`, default or shareable service | Describe the capability, state and concurrency guarantees on the service. Document each operation inside it. |
| `needs { Sensor }` | `@needs Sensor` explains why the caller must supply it. Match the exact name in the declaration, including qualification. |
| `layer Fixed: Sensor` | Put configuration, lifetime, defaults and observable differences on the layer. The service operation owns the common contract. |
| `bundle Instruments = { Sensor }` | List the included capabilities in `@remarks`. In `ready`, write `@needs Instruments`, not `@needs Sensor`. |
| `provide`, wrapping layers and root wiring | Show a minimal working provider in `@example`. State setup order or teardown order if it affects the result. |

```blood
/// Services needed for a measurement session.
/// @remarks Includes {@link meter.Sensor}. Supply `Fixed` for offline tests.
pub bundle Instruments = { Sensor }

/// Check whether the next sample is in range, consuming that sample.
/// @needs Instruments - Reads the sensor once.
/// @returns `false` for an out-of-range sample.
pub fn ready() -> bool needs { Instruments } {
    Sensor.read() <= MAX
}
```

### Failures, fallbacks and cleanup

Use one `@fails` per declared **error type**. If the error is an enum, list
the variants and their payloads on the enum. Explain the subset this call
can raise in that type's single `@fails` block.

| Construct | Example of useful wording |
| --- | --- |
| `fail`, propagation with `?` | “`OutOfRange` carries the original reading. The rejected sample has already been consumed.” |
| `??`, `try`, `catch`, guarded recovery | “Invalid readings become zero. Use `sample` to distinguish failure from a real zero.” Document handled errors as behavior, not as outgoing failures. |
| Callback `fails` | “Stops at the first callback failure. Earlier writes remain.” Use `@fails` only if the enclosing function declares the error. |
| `defer`, `errdefer` | “On failure the temporary file is removed. On success the caller owns the returned handle.” State cleanup failure precedence if relevant. |
| Traps | Describe the condition in `@param` or `@remarks`. A trap is not a catchable failure and can skip deferred cleanup. |

### Preconditions and postconditions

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

The compiler signature in this example ends at `ensures`. Write the actual
guarantee in `@returns`. Put relations between arguments, such as “both
slices must have the same length,” in `@remarks`. There are no dedicated
`@requires`, `@ensures` or `@traps` tags.

## Runtime and integration

These are documentation patterns for APIs that use the features below.
They are not additional `meter` declarations.

### Concurrency and time

| Feature | What to write beside the public function |
| --- | --- |
| `scope`, `fork`, `Task`, `join` | `@needs` for the declared task service. `@returns` names who must join or cancel a returned task. State when child work finishes. |
| `all`, `race`, `race_ok` | `@remarks` states first result versus first success, what happens to siblings, and whether partial effects survive. |
| Timeouts, cancellation tokens, sleep | `@param` states time units, clock and zero behavior. `@fails` names a timeout only if it escapes. Describe cancellation points and cleanup. |
| Channels, sinks, semaphores, latches | Explain capacity, blocking, close behavior and what happens to an unsent value. Show shutdown in `@example`. |
| Mutexes, atomics, shared state | State synchronization, memory ordering, reentrancy, poisoning and release duties where the caller must act on them. |
| Parallel maps and chunks | Distinguish input order, execution order and output order. Document concurrent callbacks and whether workers can share services. |

For a function that really makes these promises, the comment could read:

```blood
/// @param timeout - Milliseconds for the whole batch, not per worker.
/// @remarks Results follow input order. Callbacks may overlap.
/// Cancellation waits for workers to finish cleanup.
```

### FFI, representation and portability

| Feature | What to document |
| --- | --- |
| `extern service`, `@export`, `@c_fn` | Blood name, external symbol, calling convention, supported targets, callback lifetime and error translation. Put build and grant instructions in the README. |
| `@ptr`, pointers, `CStr`, slices and unsafe access | State nullability, alignment, length unit, terminators, aliasing, ownership and deallocator. Use `@remarks` for obligations spanning arguments. |
| `@repr(C)`, unions, payload layout, `abi.C`, `bind.Pack` | State active member, tag representation, byte order, padding and versioning guarantees. Show a byte-level example when interoperability depends on it. |
| WebAssembly, native linking and platform-specific APIs | List required host imports, target availability, allocation boundaries and unsupported operations. Place platform setup outside symbol comments. |

### Numeric behavior and performance

| Feature | What to document |
| --- | --- |
| `@overflow`, numeric conversions and arithmetic | State wrapping, trapping, precision loss and rounding. Give the boundary case as an example. |
| `@budget`, benchmarks, allocation and copying | Separate guaranteed limits from measurements. Give input size, target and compiler version for measurements. A budget trap is not an `@fails` entry. |
| `simd`, alignment, layout, `@inline`, `@cold` | Describe required lane count, alignment and fallback behavior. Omit implementation hints unless they impose a caller obligation. |
| `test`, `assert`, `dbg`, test providers | Put a short successful call in `@example`. Keep executable assertions, failure cases and deterministic service setup in real tests. |

## Check the coverage yourself

From a checkout with `blood` and `bloody-docs` on `PATH`:

```sh
(cd examples/meter && blood check && blood test)
bloody-docs lint examples/meter --no-watch
bloody-docs build examples/meter --no-watch -o meter.md
bloody-docs build meter.md --format html --no-watch -o meter.html
bloody-docs build examples/meter --format json --no-watch -o meter.json
```

Compare `meter.md` with `meter.json`. The `symbol.sig` field is what the
compiler reported. `documentation.tags` contains the tags the author wrote.
HTML is rendered from Markdown. The JSON is useful for checking exactly which
details reached Bloody Docs.

### What the audit found

| Probe on Blood 0.0.20 | Observed result | Author action |
| --- | --- | --- |
| `meter.MAX` and `meter.Instruments` | Signatures omit the constant value and bundle members. | State those facts in the summary or remarks. |
| `meter.basis_points` | `requires` survives, but the postcondition expression is absent. | State the result bounds explicitly. |
| `meter.label`, `meter.take`, `meter.Ticket` | The view origin, `move` and `linear` appear in the signatures. | Explain the lifetime or release obligation. |
| `meter.Counted.count` and `meter.Sensor.read` | Operations have separate entries; a standalone `impl` in a separate probe did not. | Document operations at the declaration. |
| `@params` instead of `@param` | Unknown text remains in the summary or preceding tag. | Check spelling and inspect the rendered page. |
| `@returns` on a struct, `@since banana`, invalid example code | These probes passed tag validation. | Review relevance, verify versions and run matching tests. |

For a failing example, run `bloody-docs lint fixtures/contracts --no-watch`.
It reports the stale `@param missing` and the broken `@see contracts.removed`.
Those are errors the tool can identify precisely.

**Where support could improve:** first check tag placement and spelling,
then expose complete contracts and make examples testable. Ownership,
invariants and safety are candidates for dedicated sections if readers need
to search them separately. Today, use the existing tags and prose. Invented
tags will not create new sections.

The compiler is the version-specific reference. Run `blood guide list`, then
`blood guide language`, `ownership`, `effects`, `bytes`, `packages`,
`concurrency`, `testing`, `ffi` or `perf` with the same `blood guide` prefix.
