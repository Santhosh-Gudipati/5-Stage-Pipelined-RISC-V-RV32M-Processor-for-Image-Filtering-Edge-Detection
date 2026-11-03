# Current upgrade verification

All commands here run from `integrated/`. Python 3, native GCC/G++, make and
`verilator==5.48.0` are required for the portable full suite; Pillow enables
the PNG host test. The wheel's bundled development executable identifies as
Verilator 5.49. Firmware was rebuilt using Zig 0.13.0 Clang for RV32IM/ILP32.

```sh
python3 -m pip install verilator==5.48.0 pillow
python3 scripts/run_all.py
```

Executed for this delivery: **65 regression runs passed, 0 failed**.
The HDL portion is **62 configurations, 4,056,536 individual checks**.
Native C contains **190 checks over 15 full-frame cases**; host contains
**21 tests, none skipped**. These nested checks are not extra top-level runs.
Source/clock audit and upgrade consistency also pass.

| Regression | Coverage |
|---|---|
| `muldiv` | 4,768 existing vectors, all eight M operations; precise 1/34/1 latency; signed high words, limits, zero/overflow; input changes, kill, reset, consecutive operations, start while busy |
| `filter` | Original independent window/postprocessor vectors; signed MAC, Gaussian, sharpen, Sobel, custom coefficients, saturation and shifts |
| `cpu` | All 27 original instruction/fault/hazard programs at 0 and 3 memory-wait cycles; exact retirement traces/register writes and final RAM; 54 runs |
| `neighbors` | All 64x64 legacy coordinate/tap vectors plus every 256x256 coordinate and all nine taps, including corners and row transitions |
| `fabric` | Real memories/interconnect/filter/UART; all byte-enable masks; every 4 KiB page and last word of all three 64 KiB banks, bank isolation and unmapped upper boundary; all 65,536 output pixels in four modes; lock/backpressure/reset/status/errors |
| `system` | Real rebuilt C on actual CPU RTL; boot and three filters; ping/test/error commands; 65,536-byte upload, signed custom kernel, and two complete 65,536-byte UART downloads; no CPU fault or UART overflow |
| `board` | Clock/reset/LED wrapper with simulation-only MMCM/BUFG models |
| `soc_fault` | Instruction/data boundary faults; 2 runs |
| Native C | 15 256x256 frame cases; software filters, driver, comparison, injected mismatches, timeout/busy/configuration errors, startup and protocol, with explicit hardware mocks |
| Host | Conversion, raw/PGM/PNG, full and fragmented 65,536-byte packets, bad/truncated replies, errors, output saving and CLI; simulated endpoint only |
| Golden reproduction | Independent Python ISA and mathematical reference, with no RTL output used as expected values |
| Upgrade consistency | 33 protected source hashes, unchanged divider state logic, duplicate multiplier agreement, synchronized contract values, ELF vs imem/dmem, stored-image length |

The retained standalone CPU multiplier bench was additionally executed:
4,768 vectors, exact latency, ignored busy requests, cancellation and reset pass.
Its report is `reports/upgrade/standalone_muldiv.log`; it is not added to the
65-run count. Historical standalone resource/test logs are not new executions.

## Targeted commands

```sh
python3 scripts/run_tests.py muldiv
python3 scripts/run_tests.py filter neighbors fabric
python3 scripts/run_tests.py cpu
python3 scripts/run_tests.py system
python3 scripts/run_tests.py board soc_fault
python3 scripts/native_tests.py
python3 host/tests/run_host_tests.py
python3 scripts/verify_goldens.py
python3 scripts/check_upgrade.py
python3 scripts/audit_sources.py
```

`run_tests.py` validates memory-file existence, exact lengths and hex format
before compiling. Simulator failures, absent summaries, zero-check runs or any
failed check result in a failing exit status. `+VERBOSE` enables per-check PASS
logs for direct simulator runs; failures always print. Use `--vcd` only for
a small selected bench: the full UART test produces a very large waveform.

The complete `system` run took about 245 seconds of wall time here and simulated
about 18 seconds of board time. Its global testbench budget is 40 simulated
seconds; each portable simulator process has a 600-second wall-time timeout.
A much slower machine may need a higher wall-time timeout in `run_tests.py`.
Neither a native mock nor a host simulation is a substitute for this test.

## Before/after evidence

The original uploaded 64x64 version and the one-cycle-MUL 64x64 intermediate
version each passed 56 configurations (M unit, 54 CPU runs and real-UART system).
The recorded same-workload software/accelerator cycle comparison is in
`reports/upgrade/performance.json` and the accompanying logs.

At 256x256, the real firmware custom case measured:

| Interval | Cycles |
|---|---:|
| Software | 4,787,195 |
| Accelerator body | 776,232 |
| Accelerator path | 776,298 |
| Pixel mismatches | 0 |

These are simulation measurements, excluding host upload/download from filter
timing. The larger image is a different workload; compare MUL speed at the same
64x64 resolution using the recorded before/after data.

## XSim and physical verification

On Windows, use the preserved `scripts/run_xsim_fixed.tcl` launcher from the
current README. It handles batch-file argument passing and UNISIM `glbl`.
XSim was not available here. Verilator does not provide the same four-state
X-propagation coverage as XSim; the independent vectors and full system tests
are bounded functional evidence, not a formal correctness proof.

Vivado synthesis/implementation, FPGA timing/resources and a new physical-board
run remain unexecuted. Use a clean build, current firmware initializers and
`scripts/build_fpga.tcl`; do not reuse the old bitstream or old timing reports.
