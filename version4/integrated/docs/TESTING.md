# Current verification

Run from `integrated/`: `python3 scripts/run_all.py`. This runs 65 HDL
configurations plus native C, host, independent-golden, headless Tcl-path and
documentation batches (70 summarized runs). An execution error, missing HDL
summary, mismatch or timeout fails. Source/clock/provenance audits also run.
Compiler warnings are retained in compile logs for review.

| Test | Coverage |
|---|---|
| `muldiv` | Retained one-cycle MUL/MULH/MULHSU/MULHU and unchanged DIV/REM, signed extremes, kills, reset, back-to-back and busy-input changes |
| `cpu` | 27 original programs × wait states 0/3 = 54 architectural trace/data/fault configurations |
| `filter` | Retained independent window/postprocessor vectors; all sums/outputs; one new window each clock, per-window configuration, border bypass, gaps and reset |
| `window` | W=8 row-buffer test: all centres/interior neighborhoods, all borders, irregular input-valid gaps, fresh frames and stale RAM after partial reset |
| `stream` | 71 complete 256×256 frames: flat zero/255, ramp, checkerboard, impulse, edge, deterministic random; all modes, negative/extreme coefficients, shifts 0/1/31, Sobel 0/128/2040/65535; every pixel against direct integer convolution |
| `stream` control | Exactly 65536 ordered reads/writes, all borders/corners/transitions, first/last pixel, no duplicates/extras, continuous writes, 267 first-write edge and 65802 final-write edge, reset during output and restart |
| `neighbors` | Retained reusable legacy 64×64 vectors plus every production 256×256 coordinate/tap; no longer the production scheduler |
| `fabric` | Real bus/BRAM/registers/UART, three image-bank isolation, every 4 KiB page, byte strobes, four full frames, busy config/START errors, locked-image wait, reset/recovery |
| `async` | Real separate C example on actual CPU: progress/DMEM work while busy, no locked-buffer access, all Gaussian outputs and collected timing |
| `system` | Real production firmware on actual CPU, startup three filters/M check, UART commands/errors, full 65536-byte upload and 131072-byte download, independent custom golden, profiling/transport markers |
| `board`, `soc_fault` | Board clock/reset/LED behavior and real SoC instruction/data bound faults; portable clock models only for Verilator |
| Native C | Retained 15 image cases/protocol/startup; additional 94 lifecycle assertions for prompt calls, busy, invalid/sticky config, ownership, repeated operations, timeout units/wrap/recovery, late result, error/reset and blocking wrapper |
| Host | Retained serial fragmentation, image conversion, protocol/errors and output-file checks; mock timing is never used for speed claims |
| Golden reproduction | Independent ISA/math models reproduce old arithmetic goldens; new expected cycle count does not regenerate pixel values from RTL |
| Tcl paths | 9 tests using real headless Tcl with mocked Vivado APIs: spaces, fresh/partial/reopened projects, idempotence, missing source and production memory staging |
| Source/docs audit | CPU and preserved files hashed to upload; comment-only primitives compared without comments; both ELF/init/source provenance checked; explicit legacy-reference inventory |

No downstream ready/backpressure exists on the new pipeline: the dedicated
output BRAM accepts every write. Therefore no imaginary backpressure support
is claimed. Input-valid gap and reset tests check the implemented interface.
The native MMIO model is not a timing oracle or proof of real CPU progress;
`tb_async` provides the latter on the actual CPU/fabric RTL.

The full compiled firmware UART run can take several minutes. `+VERBOSE`
restores individual HDL PASS lines; normal logs print failures, measurements
and summaries. `--vcd` enables portable tracing when requested.

Current executed counts/versions/measurements are in `../reports/streaming/`
and `PERFORMANCE.md`. The uploaded folded accelerator was separately rerun
with simulation-only counters on the same custom image/settings/25 MHz clock.
Vivado/XSim, GCC cross-build, synthesis, routed timing, resource use, bitstream
programming and physical observation were **not executed** for the new design.
Use the exact Tcl and CMD commands in `../README.md` for those remaining steps.
