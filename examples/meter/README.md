# Meter

Read and validate a sensor percentage. Start with `meter.sample` for the
value or `meter.ready` for a check that consumes one reading.

```blood
provide { meter.Fixed } {
    assert meter.sample()? == 50
}
```
