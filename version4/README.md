# RISC-V Image Filtering and Edge Detection — streaming upgrade

Production: **256×256 unsigned 8-bit grayscale**, five-stage **RV32IM**, existing
one-cycle CPU multiplication, Nexys A7-100T at **25 MHz**. The uploaded ZIP is the
baseline; its RTL already had these dimensions and CPU multiplier.

This delivery adds a nonblocking C accelerator driver and a Verilog streaming
filter. No CPU instruction, pipeline, multiplier/divider, UART command, image
address, kernel arithmetic or border rule changes. C is required for software
executed by the CPU; all new hardware and HDL tests are Verilog-2005.

| Item | Uploaded baseline | This delivery |
|---|---|---|
| Accelerator input reads | Nine per interior output, one per border | Each of 65,536 input bytes exactly once |
| Arithmetic | Two serial MAC lanes, nine taps/window | Parallel products and six registered arithmetic stages |
| Frame BUSY duration | 776,232 cycles | **65,802 cycles** |
| Output rate | Interior output every 12 clocks | **One output every clock**, including borders, after filling |
| Driver | Blocking polling loop | `accel_start`, `accel_poll`, `accel_collect`; compatible `accel_run` wrapper |
| Timeout argument | Number of polls | Elapsed cycle budget; ownership retained until safely collected |

At the unchanged 25 MHz clock, accelerator time changes from 31.04928 ms to
2.63208 ms: **11.80×**. These are executed RTL cycle measurements, not timing
closure or a claim of equivalent UART-demo speedup. See the complete measured
comparison in [PERFORMANCE.md](integrated/docs/PERFORMANCE.md).

Start with [integrated/README.md](integrated/README.md) for exact commands.
[Architecture](integrated/docs/STREAMING_ARCHITECTURE.md),
[driver lifecycle](integrated/docs/ASYNC_DRIVER.md),
[testing](integrated/docs/TESTING.md), and
[changed files / commits](integrated/docs/CHANGED_FILES.md) describe the delivery.

`integrated/` is the current complete system. `standalone/` contains explicitly
legacy subsystem fixtures, generally 64×64; their separate interfaces are not
production replacements. [The documentation audit](integrated/docs/DOCUMENTATION_AUDIT.md)
classifies retained legacy references and historical reports.

The ZIP contains sources, tests, both rebuilt ELF/initialization sets, original
input data, host tools, current docs and validation logs. Git metadata and tool
build caches are excluded. Vivado/XSim, routed timing, utilization, bitstream
creation and physical board operation were not executed for this architecture.
