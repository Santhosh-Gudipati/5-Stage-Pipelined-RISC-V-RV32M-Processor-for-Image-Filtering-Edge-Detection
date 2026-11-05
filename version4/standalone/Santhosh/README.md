> **LEGACY SUBSYSTEM PACKAGE.** This README describes the retained independent
> fixture, generally 64×64 / contract v1.0. It is not the current production
> streaming system. See `../README.md` and `../../integrated/README.md`.

> 3 Nov 2026 update: MUL-family latency is now one registered operation cycle.
> The integrated project README documents current verification; old resource/cycle reports below are historical.

# Santhosh_CPU – five-stage RV32IM processor

Group 18 – FPGA RISC-V Image Filtering and Edge Detection
Owner: **Gudipati Santhosh** · Interface contract: **G18-IF v1.0** (`contracts/`)

This package contains only the processor. It is tested on its own with
behavioural memories; the real accelerator, UART and interconnect are
**not** included and are not needed.

---

## 1. Responsibilities and implemented features

| File | What it does |
|---|---|
| `rtl/rv32im_core.v` | Top of the processor: IF, ID, EX, MEM, WB pipeline registers, stall/flush control, faults |
| `rtl/cpu_decoder.v` | RV32I + RV32M decoder; everything else is illegal (CSR, FENCE.I, reserved funct3/funct7) |
| `rtl/cpu_regfile.v` | 32 x 32-bit register file, x0 = 0, write-through bypass (WB → ID) |
| `rtl/cpu_alu.v` | ADD … AND, shifts, SLT/SLTU, pass-through for LUI |
| `rtl/cpu_branch_unit.v` | Branch condition, jump target (JALR clears bit 0), misaligned target check |
| `rtl/cpu_load_store.v` | Byte enables, store data lanes, alignment check, load sign/zero extension |
| `rtl/cpu_muldiv.v` | MUL, MULH, MULHSU, MULHU, DIV, DIVU, REM, REMU with start/busy/done/kill handshake |
| `rtl/cpu_hazard_unit.v` | Load-use detection and forwarding selection |
| `rtl/cpu_defs.vh` | Constants used only inside the processor |

Features:

* Genuine five stages. The instruction memory has one cycle of latency; if
  ID stalls, the instruction word is kept in a hold register (the contract
  says the memory output is only valid for one cycle).
* Forwarding EX/MEM → EX and MEM/WB → EX for both operands (youngest wins),
  WB → ID bypass in the register file.
* Load-use: one bubble. Store data, branches, JALR and MUL/DIV operands
  are covered.
* MUL/DIV: multiply 1 registered operation cycle (parallel signed 33 x 33 product), divide 34 cycles (restoring division), divide by
  zero and signed overflow in 1 cycle with the results required by the
  RISC-V specification.
* Branches and jumps resolve in EX; the two younger instructions are flushed.
* Memory wait states (`dbus_ready = 0`) hold the pipeline; every request is
  kept stable until accepted and happens exactly once. While EX is held, its
  forwarded operands are refreshed every cycle.
* Faults (contract 2.3): illegal 1, misaligned target 2, misaligned data 3,
  bus error 4, ECALL 5, EBREAK 6. Older instructions finish, the faulting
  and younger instructions have no effect. A bus error (older) wins over
  an EX fault in the same cycle. `cpu_halted` stays 1 until reset.
* Reset: asynchronous, active low; PC = 0, pipeline empty, no bus request.
  The register file contents are **not** cleared by reset (they start at 0
  after FPGA configuration); software must initialise registers before use.
* Outputs `cpu_retire` and `cpu_stall` for the performance counters, and a
  retirement trace for testbenches.

## 2. Tools and versions used

| Tool | Version used | Needed for |
|---|---|---|
| Python | 3.13.16 (3.8 or newer should work) | test runner, reference model |
| Icarus Verilog | 12.0 (stable) | all simulations |
| RISC-V GCC | riscv64-unknown-elf-gcc 13.2.0 | only `check_vectors` (re-assembles the test programs) |
| Yosys | 0.33 | only `--synth` (unit synthesis estimate) |

The assembled programs are included, so the simulations run without GCC.
On Windows, install Icarus Verilog (e.g. bleyer.org/icarus) and Python and
make sure `iverilog` and `vvp` are on PATH.

## 3. How to run

```
python scripts/run_tests.py            # contract check + all tests
python scripts/run_tests.py --synth    # also Yosys unit synthesis
python scripts/run_tests.py --list     # names of the tests
python scripts/run_tests.py tb_cpu_muldiv
```

Run one program by hand (from a folder that contains the program files):

```
iverilog -g2012 -I contracts -I rtl -s tb_core_programs -o core.vvp rtl/*.v sim/models/*.v sim/tb_core_programs.v
cd sim/programs
vvp -n ../../core.vvp +PROG=random +WAIT=2
```

## 4. Expected successful output

```
PASS contract: G18-IF v1.0 files match SHA256SUMS
PASS  tb_cpu_muldiv
PASS  tb_core_programs
PASS  tb_core_resets
PASS  iss_selfcheck
PASS  check_vectors
PASS  mutation_check
OVERALL PASS: 6 tests passed. Summary: reports/test_summary.md
```

Any mismatch, timeout or missing tool gives `FAIL`/`ERROR` and a nonzero
exit code. Takes about 30 s (without `--synth`).

## 5. Actual results (this package, run on 19 Oct 2026)

Full logs: `reports/logs/`, summary: `reports/test_summary.md`.

| Test | What it checks | Result |
|---|---|---|
| `tb_cpu_muldiv` | 4,768 vectors (596 per op: all corner pairs + random), exact latency (1 / 34 / 1), one-cycle done, result held, start-while-busy ignored, kill, reset | PASS |
| `tb_core_programs` | 27 programs x wait modes = **87 runs**; every retirement, the stop fault/PC and the whole 64 KiB data memory compared with the reference | PASS |
| `tb_core_resets` | 4 programs, each reset 3 times (during MUL/DIV, during a bus wait, at a random point) and then run to the end | PASS |
| `iss_selfcheck` | reference model against the division table of the RISC-V spec | PASS |
| `check_vectors` | shipped programs/vectors are byte-identical to a fresh run of the generators | PASS |
| `mutation_check` | 13 deliberately broken copies of the RTL; all 13 detected | PASS |

Programs (`sim/programs/`): `arith`, `memory`, `branches`, `muldiv`
(all 8 ops on corner values incl. divide by zero and −2^31/−1, dependent
chains), `hazards` (every forwarding path, load-use on rs1/rs2/store data/
branch/JALR/MUL, producer-in-WB while MEM waits, x0), `random` (3,000
random instructions, 4,120 retirements) and 21 fault programs (7 illegal
encodings, ECALL, EBREAK, misaligned LW/LH/SW/SH/JALR/branch/JAL, bus
error on load/store, bus error after a DIV, illegal after a load).
Wait modes: 0 none, 1 30 % random, 2 75 % random, 3 every access waits 3 cycles.

Coverage example, `random` with 75 % wait states: 4,120 retirements,
332 EX/MEM forwards, 415 MEM/WB forwards, 1,004 load-use stall cycles,
5,653 MUL/DIV wait cycles, 2,845 bus wait cycles, 168 redirects, 983
instruction-hold captures, every RV32M op started 50–60 times.

## 6. Interface assumptions and external models

* Ports follow contract section 2 exactly (`ibus_*`, `dbus_*`, `cpu_*`).
* `sim/models/imem_model.v` – **simulation only**: 32 KiB instruction memory,
  one-cycle latency, returns a *random word* when there was no request
  (catches any use of stale data).
* `sim/models/dbus_mem_model.v` – **simulation only**: 64 KiB RAM at
  0x0001_0000; any other address answers `dbus_err` (to test bus faults);
  programmable wait states; stops the simulation if a request changes while
  waiting or the byte enables do not fit the address.
* `reference/rv32im_iss.py` – independent instruction-set simulator written
  from the RISC-V Unprivileged ISA (RV32I + M), never from the Verilog.
* Test memory map (only for these tests): RAM 0x10000–0x1FFFF. The real map
  is decided by the interconnect (contract section 3).

## 7. Limitations and work left for integration

* No interrupts, CSRs, privileged mode or compressed instructions (not in
  the project scope). ECALL/EBREAK halt the processor with a fault code.
* Branches are resolved in EX (2-cycle penalty for a taken branch, no
  branch prediction).
* Load-use always costs one bubble; store data is not forwarded from a load
  in WB to a store in MEM.
* Not yet run: the real firmware on the real SoC. At integration:
  connect `ibus_*` to `word_ram` (IMEM, `s_we = 0`, force 0 for addresses
  ≥ 0x8000), `dbus_*` to `soc_interconnect`, `cpu_retire`/`cpu_stall` to
  `perf_counters`, and `cpu_halted`/`cpu_fault_code` to the LEDs.
* No Vivado timing results yet (Vivado was not available here).

## 8. Unit synthesis (Yosys 0.33 `synth_xilinx`, not Vivado, no place and route)

| Module | LUTs | FFs | DSP48E1 | LUTRAM (RAM32M) |
|---|---|---|---|---|
| `rv32im_core` (whole processor) | 1,679 | 904 | 4 | 12 (register file) |
| `cpu_muldiv` alone | 386 | 272 | 4 | 0 |

These are estimates only; timing at 25 MHz must be confirmed in Vivado.

## Using the files in Vivado

* Design sources: everything in `rtl/` plus `contracts/g18_contract.vh`
  (add `contracts/` and `rtl/` as include directories).
* Simulation sources only: `sim/` (never add `sim/models/` to synthesis).
* For a simulation, copy the files of one program (`<name>.hex`,
  `<name>_trace.txt`, `<name>_mem.txt`, `<name>_end.txt`) into the
  simulation folder and add `+PROG=<name>` (xsim: `-testplusarg PROG=<name>`).

## Folder layout

```
rtl/          processor RTL (synthesisable)
sim/          tb_core_programs.v, tb_cpu_muldiv.v
sim/models/   imem_model.v, dbus_mem_model.v   (simulation only)
sim/programs/ assembled test programs and expected results
sim/vectors/  muldiv_vectors.txt
reference/    rv32im_iss.py, gen_programs.py, gen_muldiv_vectors.py
scripts/      run_tests.py, check_vectors.py, mutation_check.py
contracts/    shared interface contract G18-IF v1.0 (identical in all packages)
reports/      test_summary.md, logs/, synth_*.log
```
