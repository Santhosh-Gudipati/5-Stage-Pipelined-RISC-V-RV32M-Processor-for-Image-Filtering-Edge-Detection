# Executed RGB extension verification

**Watchdog hotfix:** the 69-run portable results below predate the XSim time-zero timeout correction. The user confirmed XSim RGB fabric PASS; full XSim CPU/UART verification remains pending a retry. See `docs/XSIM_WATCHDOG_FIX.md`. No synthesizable RTL or firmware changed.

**Total tests: 69, Passed: 69, Failed: 0.** The 64 HDL runs contain **2,828,007 checks**.

| Verification | Scope | Result |
|---|---|---|
| Original HDL regressions | 62 runs, including 54 CPU programs/wait variants | PASS |
| RGB fabric | 16 image/filter cases; 1,131,117 checks | PASS |
| RGB real CPU/firmware/UART | 529,020 checks; one upload, five RGB runs, then gray | PASS |
| Original native C | 190 checks, platform mock explicitly separate | PASS |
| Host Python | 29 protocol/display tests, labelled endpoint mock | PASS |
| Original golden reproduction | 541,186 independent values/records | PASS |
| RGB native C and golden reproduction | 196,608 output samples across 16 cases | PASS |
| Contract and source audit | hashes, cross-language map, clock/pins, source list | PASS |

## Real C-on-CPU simulation measurements

25 MHz system clock, actual UART divider **217**. No accelerated divider. One deterministic 64×64 RGB test image; these are simulation results, not board measurements.

| Filter | CPU cycles | Accelerator BUSY cycles | Configuration/start/polling path | Pixel/sample mismatches |
|---|---:|---:|---:|---|
| Gaussian | 1072469 | 139899 | 139940 | 0 / 0 |
| Sharpen | 1068957 | 139899 | 139940 | 0 / 0 |
| Luminance Sobel | 419526 | 156283 | 156327 | 0 / 0 |
| Signed custom (shift 3) | 1071400 | 139899 | 139965 | 0 / 0 |
| Identity custom | 1072436 | 139899 | 139965 | 0 / 0 |

CPU/accelerator timing excludes serial image transfer and output comparison. Python separately records observed upload, image-download and command durations when run against a board. At 115200 8N1 the image payload alone needs at least 3.2 seconds to upload RGB and download both outputs.

## Evidence and limits

The full integration executes the rebuilt production ELF on the actual CPU RTL, using actual interconnect, RAM, accelerator and UART hardware. It checks every returned software/hardware sample against an independent reference. `examples/simulation` contains images reconstructed from the verified serial output bytes, not host-filtered substitutes.

Tools: Verilator wheel 5.38.0 and Zig/Clang 0.13.0; see rgb_tools.json and firmware_provenance.json. The initial development-wheel 5.48 trial was rejected due to instrumentation-dependent output. Published logs are a fresh single-process 5.38 regression with diagnostic probes removed.

**NOT RUN:** Vivado/XSim, synthesis, actual inferred BRAM/DSP/LUT utilization, routed static timing, bitstream generation and physical board testing. Logical RAM payload is 104 KiB; this is not a synthesized utilization claim. No bitstream or physical PASS is supplied. Run the documented Vivado and board checks.
