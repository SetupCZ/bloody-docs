# Handle an invalid reading

`meter.sample` accepts 0 through 100 inclusive. A larger value raises
`meter.OutOfRange` without a retry. Inspect `raw` for the original value or
call `excess()` for the amount above 100.

Zero is a valid reading. Use `meter.sample` rather than the deprecated
`meter.sample_or_zero` to distinguish a broken sensor from a real zero.
