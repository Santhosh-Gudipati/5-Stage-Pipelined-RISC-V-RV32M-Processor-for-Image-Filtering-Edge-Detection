# Upgrade explanation and Git commit guide

The complete project and both change archives are based on the exact uploaded
`RV32IM_Image_System_Integrated.zip`. No GitHub repository was contacted or
changed. You can review and commit the supplied changes yourself.

## 1. How MUL originally worked and what is faster

The uploaded `cpu_muldiv.v` **did not take 32 cycles for MUL**. It already used
a parallel signed 33x33-bit multiplication, with three registered steps:

| Accepting clock edge | Original action | New action |
|---|---|---|
| First | Capture extended operands and high/low selection | Register the selected product word, assert `done` |
| Second | Register the 66-bit product | Already complete |
| Third | Select/register result, assert `done` | Already complete |

In the old code these were `S_IDLE -> S_MUL -> S_MUL_WB -> S_IDLE`. The new
multiplier remains in `S_IDLE` and completes on the accepting edge. A signed
33-bit wire for each operand and a signed 66-bit product preserve the exact
arithmetic; `op` chooses the low 32 bits for MUL and bits 63:32 otherwise.

| Instruction | A extension | B extension | Output |
|---|---|---|---|
| MUL | Zero | Zero | Product low word; also the correct signed low word |
| MULH | Sign | Sign | Signed x signed high word |
| MULHSU | Sign | Zero | Signed A x unsigned B high word |
| MULHU | Zero | Zero | Unsigned x unsigned high word |

For example, `0xffffffff * 2` gives `MUL=0xfffffffe`,
`MULH=MULHSU=0xffffffff`, and `MULHU=0x00000001`.
These remain the standard RV32M encodings and semantics; no new instruction is
added and no compiler intrinsic/custom opcode is required.

The original **divider** performs 32 restoring steps, plus acceptance and final
sign/result steps: 34 clocks. Divide-by-zero and signed overflow still complete
in one clock. Divider state logic is hash-checked against the uploaded file.

The EX-stage `start/done/result/kill` interface is unchanged. One-cycle means
one registered multiplier operation, **not total instruction CPI=1**: the core
still issues, observes `done`, forwards, retires and handles memory stalls using
its original pipeline. The MAC is a separate module (`rtl/Abhishek/filter_mac.v`)
and is byte-identical. Kernels, post-processing, filtering math and MAC tap
scheduling are unchanged.

A single larger combinational path replaces two intermediate register steps.
Synthesis may map `*` into DSPs/logic, but the exact area, DSP count and maximum
frequency depend on implementation. The new design must pass routed timing
at the existing 25 MHz clock; old timing slack cannot be reused as evidence.

Measured on the SAME 64x64 firmware/image/custom kernel:

| Measurement | Before | MUL upgrade only |
|---|---:|---:|
| Software clocks | 357,319 | 288,127 |
| Accelerator body clocks | 46,632 | 46,632 |
| Accelerator path clocks | 46,695 | 46,695 |
| Mismatches | 0 | 0 |

The reduction is **69,192 clocks = 19.36%**, or about **1.24x** software speedup.
This custom filter has 3,844 interior pixels and nine multiplies each:
`3844 * 9 * 2 = 69,192` saved clocks, agreeing with the measured difference.
The overall program cannot speed up threefold because loads, additions,
branches and bus accesses still take time.

## 2. How 64x64 becomes 256x256

Each grayscale pixel is still one unsigned byte. Pixel addressing remains
row-major. The geometry change needs these coordinated updates:

| Area | Change | Preserved behavior |
|---|---|---|
| Shared constants | Width/height 256, pixels 65,536, contract v1.1 | Same ISA, filter modes and register offsets |
| Image BRAM | `ADDR_BITS=16`, 16,384 32-bit words per image | Same byte enables, synchronous read and BUSY lock |
| Coordinate logic | `COORD_BITS=8`; pixel index `row*256+col` | Same nine taps and copied outer border |
| Frame controller | Wider counters and terminal coordinate 255 | Same state transitions and tap/result timing |
| SoC fabric | Wider pixel wires, 16-bit byte-offset slices, larger software RAM | Same modules and handshakes |
| Firmware | Recompile against the new contract | Same C algorithms, driver and linker |
| Host | Resize/save/validate 256x256 frames, 30-second default timeout | Same commands, headers, filter settings and UART |
| Tests/data | Full-size fixtures and arrays; high-address isolation tests | Existing CPU/window vectors and algorithms retained |

The integrated image memory map necessarily changes to prevent overlap:

| Image | Old base/size | New base/size |
|---|---|---|
| Input | `0x00020000`, 4 KiB | `0x00020000`, 64 KiB |
| Hardware output | `0x00021000`, 4 KiB | `0x00030000`, 64 KiB |
| Software output | `0x00022000`, 4 KiB | `0x00040000`, 64 KiB |

Leaving output bases at their old addresses would put them inside the expanded
input image. This is a **platform memory-map change**, not an ISA change.
IMEM and DMEM stay 32 KiB each. The 32-bit bus, accelerator/UART/counter/scratch
register bases, clock, reset, pin constraints and UART implementation stay intact.

The modified memory/controller modules retain their original 64x64 defaults;
the integrated fabric explicitly selects 256x256. The preserved standalone
packages continue to test their original 64x64 environments. Use the integrated
v1.1 host, firmware and bitstream together. There is no on-wire size negotiation:
commands/tags are unchanged, but upload is 65,536 bytes and run returns two
65,536-byte images. Old and new host/firmware must not be mixed.

There are 64,516 interior pixels at 12 clocks each and 1,020 border pixels at
two clocks each. Therefore the unchanged controller schedule yields
`64516*12 + 1020*2 = 776,232` accelerator clocks, **31.04928 ms at 25 MHz**.
The actual full-system simulation measured that exact count with zero output
mismatches. The custom software workload took 4,787,195 clocks and total
accelerator path 776,298 clocks. These measurements exclude serial transfers.

Three 64 KiB image buffers require 192 KiB; IMEM+DMEM add 64 KiB, for 256 KiB
logical RAM total. BRAM packing and utilization must be measured by Vivado.
The original stored image is enlarged 4x with nearest-neighbor replication;
you can upload a true 256x256 grayscale image through the updated host.

## 3. What to commit

The change archives mirror repository-relative paths. Extract each archive's
`files/` contents into your existing repository root, preserving folders.
`commit-files.txt` lists that archive's exact files; `changes.patch` is a
review-only text diff. For binary firmware and full file content, use `files/`.
Do not apply both the copied files and a patch for the same stage.

Start with a clean working tree or preserve your own uncommitted work first:

```sh
git status --short
git switch -c feat/fast-mul-256-gray
```

### Commit 1 — multiplier only

Copy `01_MUL_OneCycle_Changes/files/` into the repository root, then:

```sh
git add --pathspec-from-file=/path/to/01_MUL_OneCycle_Changes/commit-files.txt
git diff --cached --stat
git diff --cached
git commit -m "Optimize RV32M multiply to one registered cycle"
```

This changes both multiplier copies, both multiplier benches, the standalone
CPU README, the intermediate source-audit allowlist and `MUL_UPGRADE.md`.
It leaves the running system at 64x64. Its intermediate audit permits the MUL
change without expecting the later geometry changes. You can validate this
stage from `integrated/` with `python3 scripts/run_all.py`.

### Commit 2 — 256x256 system, fixtures and documentation

Copy `02_Image_256x256_Changes/files/` into the same repository root after
Commit 1, then:

```sh
git add --pathspec-from-file=/path/to/02_Image_256x256_Changes/commit-files.txt
git diff --cached --stat
git diff --cached
git commit -m "Upgrade grayscale frames to 256x256 with synchronized firmware and tests"
```

Use your real extracted paths; forward slashes also work in Git for Windows.
The complete per-file inventory is in `CHANGED_FILES.md`. The substantive groups
are three contracts; three geometry-parameterized modules and fabric wiring;
host image/CLI code; resized native/integration tests; generated pixel goldens;
rebuilt ELF/memory initializers; reproduction/audit scripts; documentation and
current test reports. The driver, C filter math, CPU pipeline/decoder, MAC,
UART and counter logic are unchanged.

The ELF and memory files are intentional deliverables: skipping them would
leave the board/simulator running old addresses and payload sizes. Current
verification reports are included for review; do not substitute their recorded
results for running the tests after your own changes.

Alternatively, use the full project ZIP as a clean project directory. It has
no `.git` directory or build cache and does not overwrite/push your repository.
Do not copy the full ZIP's root on top of unrelated personal changes blindly.

## 4. Tests and remaining board work

See `TESTING.md` and `../README.md` for executable commands. The new complete
project passed 65 regression runs, all 4,056,536 HDL checks, 190 native checks
and 21 host tests. The original architectural goldens, MAC tests and all 15
native full-frame filter configurations are retained. The larger-frame tests
cover high address bits, every row/column/tap, last pixels, all three banks,
full serial upload/download, signed coefficients, CPU hazards and faults.

Vivado/XSim and physical-board validation were unavailable. The timing-gated
`scripts/build_fpga.tcl` is included unchanged; use it to build and inspect new
timing/resource reports before programming. No new bitstream is supplied.

## Primary reference

[RV32M specification](https://docs.riscv.org/reference/isa/v20240411/unpriv/m-st-ext.html):
MUL low word, signed/unsigned high words, and division corner cases. The change
is an implementation latency optimization, with standard architectural results.
