# Executed performance comparison

Both systems use the unchanged 25 MHz system clock, the same 256×256 deterministic
noise input, signed custom kernel `-1,2,-1 / 2,5,2 / -1,2,-1`, shift 3 and threshold
128. The uploaded folded design was rerun from its original RTL/C/ELF. Only
simulation observation counters were added to that baseline bench. No timing
expected values or pixel outputs were generated from the DUT.

| Measurement | Uploaded folded baseline | Streaming delivery |
|---|---:|---:|
| Accelerator BUSY cycles | 776,232 | **65,802** |
| Accelerator at 25 MHz | 31.04928 ms | **2.63208 ms** |
| Custom software filter cycles | 4,787,195 | **4,787,195** |
| Accelerator path cycles, before configure to observed DONE | 776,298 | 65,883 |
| Completion STATUS samples after START | 110,892 | 2,123 |
| Software/hardware mismatches | 0 | 0 |
| Upload command through acknowledgement | 142,289,507 cycles | 142,289,507 cycles |
| Run command through both final image downloads | 291,970,917 cycles | 291,260,591 cycles |
| Upload start through final download, including coefficient setup | 434,290,814 cycles | 433,580,488 cycles |
| That measured end-to-end interval | 17.37163256 s | 17.34321952 s |

Accelerator speedup is **11.7965×**, with
**91.5229% fewer accelerator clocks**. The measured
serial demonstration improves by **28.41304 ms**, only
**0.1636%** end to end. It still transfers one upload
and two returned images at the same UART rate and executes the same software
filter. Async API availability by itself does not speed up this blocking benchmark.
Serial times include actual firmware/handshake overhead, not just ideal baud math.

## Throughput, fill and drain

Across 71 full-frame stress runs, every real input is read once and exactly
65,536 outputs are written in ascending address order. First output writes on
clock edge **267** after accepted START (edge 0); final output writes on **65,802**.
Every output between those edges is consecutive: initiation/output interval
**one clock**, including row transitions and copied borders. Generic duration
is `N + WIDTH + 10`. At 25 MHz, first-output latency is 10.68 microseconds.

Two synchronous row memories hold 512 bytes plus shift registers/tags. The
controller supplies `WIDTH+1 = 257` zero drain tokens after the actual image.
Window formation uses two registers, then arithmetic uses six registered stages.
For a window accepted at edge t, its output is consumed at t+6. Border copying
allows top-row output during initial row buffering; the first interior output
(row 1, column 1) writes at edge 524. See `STREAMING_ARCHITECTURE.md` for exact
edge conventions. These are measured RTL cycles, not routed maximum frequency.

## CPU checking and useful work

The production blocking wrapper's measured waiting-loop span is **65,836 cycles**.
It performs **2,123 polls**. The sum of counter intervals directly around STATUS
sampling is **4,246 cycles**. That sampling span excludes function overhead,
bookkeeping and loop branches; it must not be interpreted as total CPU cost.
The blocking processor remains occupied for essentially the whole waiting span.
The baseline STATUS sample count is reported, but its old code had no equivalent
check/wait instrumentation, so no invented old check_cycles value is given.

The separate real-CPU async example measured:

| Field | Measured value |
|---|---:|
| Independent 64-word DMEM work batches | 150 |
| Work-progress writes while hardware still BUSY | 149 |
| Retired CPU instructions during BUSY | 44,616 |
| Accelerator clocks | 65,802 |
| Observed path clocks | 66,168 |
| STATUS polls | 150 |
| STATUS-sampling counter span | 300 clocks |

Every expected Gaussian output byte matched, and the bench observed no CPU
access to the locked input/HW-output banks while busy. This demonstrates real
CPU progress, not an application throughput claim. Polling less frequently
naturally delays observation/collection of a completed frame.

## Evidence and limits

`reports/streaming/measurements.json`, `baseline_system.log`, the annotated
baseline simulation bench, and current `reports/executed/{system,async,stream}.log`
contain the actual measurements. Complete validation: **70/70** batches/
configurations, **65 HDL runs and 32,279,007 HDL checks**, all passing. Native
C adds 191 retained plus 94 lifecycle checks; host adds 21 tests with no skips;
independent reference reproduction checks 1,585,666 records; Tcl-path mocks
pass 9 cases. These counts measure different levels and are not interchangeable.

No Vivado/XSim, synthesis, routed timing, resource utilization, generated
bitstream or physical-board execution is claimed for this architecture.
The longer/wider arithmetic and inferred line memories require a new target
build. Old uploaded Vivado reports do not validate them. The clock remains
25 MHz by design; achieving that constraint physically is still to be verified.
