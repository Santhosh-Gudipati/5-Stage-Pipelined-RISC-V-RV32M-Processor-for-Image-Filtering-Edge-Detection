# RV32IM image filtering: one-cycle MUL and 256x256 grayscale

This is the upgraded version of the uploaded `RV32IM_Image_System_Integrated`
project. The production design is in **`integrated/`**. It retains the five-stage
RV32IM CPU, Gaussian/sharpen/Sobel/custom filters, signed filter MAC, UART,
performance counters and Nexys A7-100T board interface.

The CPU's four multiplication instructions complete in **one registered
operation cycle**. The integrated image size is **256x256, 8-bit grayscale**.
The CPU instruction set, instruction encodings, divider algorithm, filter
arithmetic and peripheral register addresses have not changed.

**Start here:** [Upgrade explanation and Git commits](integrated/docs/UPGRADE_GUIDE.md),
[run/build instructions](integrated/README.md), and
[test coverage](integrated/docs/TESTING.md).

## What changed

| Item | Uploaded project | Upgraded project |
|---|---|---|
| MUL, MULH, MULHSU, MULHU | 3 registered operation cycles | 1 registered operation cycle |
| Ordinary DIV, DIVU, REM, REMU | 34 cycles including acceptance and final sign/result step | Unchanged |
| Divide-by-zero / signed-overflow cases | 1 cycle | Unchanged |
| Image | 64x64 = 4,096 bytes | 256x256 = 65,536 bytes |
| Image coordinate / pixel-address width | 6 / 12 bits | 8 / 16 bits |
| Each input/HW/SW buffer | 4 KiB | 64 KiB |
| Filter MAC and post-processing | Original signed arithmetic | Byte-identical RTL |
| CPU pipeline and decoder | Original RV32IM | Byte-identical RTL |
| System clock / UART | 25 MHz / 115200 8N1 (217 clocks/bit) | Unchanged |

The original uploaded multiplier was already a parallel multiplier with three
registered steps. Its 32-iteration loop was in the **divider**, not MUL.
“One cycle” describes the multiplier handshake; CPU pipeline fetch, issue,
writeback and bus waits still exist. It does not mean every instruction has CPI=1.

## Compatibility

The production platform contract is G18-IF **v1.1**. All three image buffers
must fit independently; their byte-address ranges are now:

| Buffer | Start | Last byte |
|---|---|---|
| Input | `0x00020000` | `0x0002FFFF` |
| Hardware output | `0x00030000` | `0x0003FFFF` |
| Software output | `0x00040000` | `0x0004FFFF` |

The CPU's 32-bit addresses and peripheral register offsets are unchanged.
Firmware, memory images and host tool must be upgraded together. UART tags and
command/header fields stay the same, but upload is now 65,536 bytes and a run
returns two 65,536-byte images. The old host cannot negotiate the new size.

The `standalone/` packages are retained as independent 64x64 subsystem test
fixtures; only Santhosh's multiplier, its latency expectations and its README
are synchronized with this upgrade. Use `integrated/` to build the 256x256 board.

## Measured before/after at the same 64x64 workload

Measured by real C firmware executing on CPU RTL with the same original image,
firmware and custom kernel; these are simulation clocks, not physical-board results.

| Interval | Uploaded MUL | One-cycle MUL |
|---|---:|---:|
| Software custom filter | 357,319 | 288,127 |
| Accelerator body | 46,632 | 46,632 |
| Accelerator path | 46,695 | 46,695 |
| Pixel mismatches | 0 | 0 |

The software filter uses 69,192 fewer clocks (19.36% reduction, about 1.24x).
Removing two multiplier register steps increases the combinational path length;
physical clock speed/resource usage require a new Vivado synthesis and route.

## Verification and physical limits

Current executed results are in `integrated/reports/upgrade/` and
`integrated/reports/executed/`. The test guide distinguishes native mocks from
real CPU/accelerator/UART simulation. Old `reports/vivado`, `reports/xsim`,
`results/` and older contribution/integration documents are historical 64x64
artifacts, not timing or board evidence for this upgrade.

Vivado/XSim, synthesis, place-and-route, timing closure and physical FPGA operation
have **not** been run for this upgrade. No new bitstream is supplied. Rebuild
with the included timing-gated FPGA script before programming the board.
