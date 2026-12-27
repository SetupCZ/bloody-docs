# Read a sensor

Use `meter.Fixed` in tests. It provides `meter.Sensor` and always returns 50.
In an application, provide a layer that reads your device.

Call `meter.sample` directly if you need the value. Checking `meter.ready`
first consumes a separate reading and can't guarantee that the next one
will be valid.
