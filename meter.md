# meter

<a id="meter.Counted"></a>

## meter.Counted

Source: `lib.blood`

```blood
pub trait Counted
```

A source of comparable, nonnegative counts.

### Remarks

Repeated reads of the same snapshot must agree.

### Members

- `count` — [`meter.Counted.count`](#meter.Counted.count)

<a id="meter.Fixed"></a>

## meter.Fixed

Source: `lib.blood`

```blood
pub layer Fixed: Sensor
```

A **deterministic sensor** for examples and tests.

### Remarks

Every read returns `50`. No external device is opened.

### Examples

```blood
provide { meter.Fixed } {
    let reading = meter.Reading<u64> { label: "Test & calibration", value: meter.sample()? }
    assert reading.value == 50
}
```

<a id="meter.Instruments"></a>

## meter.Instruments

Source: `lib.blood`

```blood
pub bundle Instruments
```

Services needed for a measurement session.

### Remarks

Includes [`meter.Sensor`](#meter.Sensor). Supply `Fixed` for offline tests.

<a id="meter.MAX"></a>

## meter.MAX

Source: `lib.blood`

```blood
pub const MAX: u64
```

Largest percentage accepted by [`meter.Percent`](#meter.Percent): `100`, inclusive.

### Since

0.1.0

<a id="meter.Observation"></a>

## meter.Observation

Source: `lib.blood`

```blood
pub enum Observation
```

Outcome of an optional measurement.

### Members

- `Absent` — The sensor did not produce a sample.
- `Present: { raw: u64 }` — `raw` is the unvalidated integer, even if it exceeds 100.

<a id="meter.OutOfRange"></a>

## meter.OutOfRange

Source: `lib.blood`

```blood
pub struct OutOfRange
```

A device returned a reading outside its calibrated range.

### Members

- `raw: u64` — The value reported by the device, before validation.

<a id="meter.OutOfRange.excess"></a>

## meter.OutOfRange.excess

Source: `lib.blood`

```blood
pub fn OutOfRange.excess(error: OutOfRange) -> u64
```

Return the excess above the valid range.

### Parameters

- `error` — An invalid reading, or a manually constructed error.

### Returns

Zero for a value already in range.

<a id="meter.Percent"></a>

## meter.Percent

Source: `lib.blood`

```blood
pub type Percent = u64 where self <= 100
```

A whole percentage between zero and one hundred.

### Remarks

Use `Percent.check` for untrusted input. Direct construction
outside the range traps.

### Examples

```blood
assert meter.Percent.check(101).is_none()
```

<a id="meter.Policy"></a>

## meter.Policy

Source: `lib.blood`

```blood
pub enum Policy
```

Which reading should replace a stored value?

### Members

- `Latest` — Always keep the latest sample.
- `Peak` — Keep a sample only if it exceeds the previous maximum.

<a id="meter.Reading"></a>

## meter.Reading

Source: `lib.blood`

```blood
pub struct Reading<T>
```

A reading paired with the label supplied by the device.

### Members

- `label: str` — Human-readable device name. An empty name means the device is anonymous.
- `value: T` — The original measurement, before rounding.

### Type parameters

- `T` — The measured value, in the device's own units.

<a id="meter.Sensor"></a>

## meter.Sensor

Source: `lib.blood`

```blood
pub service Sensor
```

A device that can supply one raw reading at a time.

### Members

- `read` — [`meter.Sensor.read`](#meter.Sensor.read)

<a id="meter.Ticket"></a>

## meter.Ticket

Source: `lib.blood`

```blood
pub linear struct Ticket
```

An observation that must be acknowledged exactly once.

### Members

- `id: u64` — Sequence number used to correlate the acknowledgement.

<a id="meter.acknowledge"></a>

## meter.acknowledge

Source: `lib.blood`

```blood
pub fn acknowledge(move ticket: Ticket) -> u64
```

Acknowledge one observation.

### Parameters

- `ticket` — Consumed. Do not retry with the same ticket.

### Returns

The sequence number of the acknowledged observation.

<a id="meter.basis_points"></a>

## meter.basis_points

Source: `lib.blood`

```blood
pub fn basis_points(percent: u64) -> u64 requires percent <= 100 ensures
```

Convert an already validated percentage to basis points.

### Remarks

A violated precondition is not a recoverable sensor failure.

### Parameters

- `percent` — Must be at most `100`. Validate external input first.

### Returns

An integer between 0 and 10,000, inclusive.

<a id="meter.label"></a>

## meter.label

Source: `lib.blood`

```blood
pub fn label(reading: Reading<u64>) -> view str from { reading }
```

Borrow the label of a count reading.

### Parameters

- `reading` — Keeps the returned text alive.

### Returns

A view into `reading`. Copy it to retain it independently.

<a id="meter.peak"></a>

## meter.peak

Source: `lib.blood`

```blood
pub fn peak(values: [u64], convert: u64 -> u64) -> u64
```

Convert each measurement and return the largest converted value.

### Parameters

- `values` — Counts in acquisition order. Empty input is allowed.
- `convert` — Called once per count, in order, even after a tie.

### Returns

The largest result, or `0` for an empty slice.

### Examples

```blood
assert meter.peak([2, 5]) { n => n * 2 } == 10
```

<a id="meter.ready"></a>

## meter.ready

Source: `lib.blood`

```blood
pub fn ready() -> bool needs { Instruments }
```

Check whether the next sample is in range, consuming that sample.

### Returns

`false` for an out-of-range sample.

### Needs

- `Instruments` — Reads the sensor once.

<a id="meter.record"></a>

## meter.record

Source: `lib.blood`

```blood
pub fn record(mut current: u64, sample: u64, policy: Policy)
```

Retain a sample according to the requested policy.

### Parameters

- `current` — Stored value, updated in place.
- `sample` — Incoming reading in the same units as `current`.
- `policy` — Whether a lower sample may replace the stored value.

### Examples

```blood
let value: u64 = 12
meter.record(mut value, 9, .Peak)
assert value == 12
```

<a id="meter.sample"></a>

## meter.sample

Source: `lib.blood`

```blood
pub fn sample() -> u64 needs { Sensor } fails { OutOfRange }
```

Read a sensor once and reject invalid percentages.

### Returns

The unchanged reading, in the inclusive range `0..=100`.

### Needs

- `Sensor` — Supplies one raw reading. Provide `Fixed` for a repeatable result.

### Fails

- `OutOfRange` — The reading exceeds 100. The failed sample is not retried.

### Examples

```blood
provide { meter.Fixed } {
    assert meter.sample()? == 50
}
```

### See also

[`meter.Sensor.read`](#meter.Sensor.read) Read the raw value without validation.

### Since

0.1.0

<a id="meter.sample_or_zero"></a>

## meter.sample_or_zero

Source: `lib.blood`

```blood
pub fn sample_or_zero() -> u64 needs { Sensor }
```

Read a percentage, substituting zero for invalid samples.

### Deprecated

Use [`meter.sample`](#meter.sample) to distinguish a real zero from a bad reading.

### Returns

A percentage or `0` on failure.

### Needs

- `Sensor` — Supplies the raw percentage.

<a id="meter.take"></a>

## meter.take

Source: `lib.blood`

```blood
pub fn take<T>(move reading: Reading<T>) -> T
```

Keep the measurement and discard its label.

### Type parameters

- `T` — The stored measurement type.

### Parameters

- `reading` — Consumed, including the label.

### Returns

The original value, transferred without cloning.

<a id="meter.Counted.count"></a>

## meter.Counted.count

Source: `lib.blood`

```blood
fn meter.Counted.count(snapshot: Self) -> u64
```

Read the number of samples in a snapshot.

### Parameters

- `snapshot` — Snapshot to inspect without consuming it.

### Returns

The number of samples, including duplicates.

<a id="meter.Sensor.read"></a>

## meter.Sensor.read

Source: `lib.blood`

```blood
fn meter.Sensor.read() -> u64
```

Read the current percentage before range checking.

### Returns

A raw value that may exceed [`meter.MAX`](#meter.MAX).

