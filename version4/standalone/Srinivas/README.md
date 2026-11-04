> **LEGACY SUBSYSTEM PACKAGE.** This README describes the retained independent
> fixture, generally 64×64 / contract v1.0. It is not the current production
> streaming system. See `../README.md` and `../../integrated/README.md`.

# Srinivas_MMIO_Firmware – interconnect, registers, counters and firmware

Group 18 – FPGA RISC-V Image Filtering and Edge Detection
Owner: **Tadi Lakshmi Sai Srinivas** · Interface contract: **G18-IF v1.0** (`contracts/`)

Hardware is tested with a small bus master and peripheral models. The
firmware is (1) compiled for RV32IM and checked, and (2) tested **natively
on the laptop** with mocked hardware. It has **not** run on our RISC-V
processor yet – that happens at integration.

---

## 1. Responsibilities and implemented features

Hardware (`rtl/`):

| File | What it does |
|---|---|
| `soc_interconnect.v` | Address decoding for the whole memory map, `dbus_err` for unmapped / IMEM / partial MMIO accesses, ready = selected slave's ready, registered response routing |
| `accel_regs.v` | Accelerator register bank: CTRL, STATUS, MODE, SHIFT, THRESHOLD, CYCLES, WIDTH, HEIGHT, COEFF[0..8]; START/BUSY/DONE, sticky DONE/ERROR, configuration lock while busy, range checks, `cfg_*` outputs |
| `perf_counters.v` | CYCLE, INSTRET, STALL counters (read-only) |
| `scratch_regs.v` | 16 firmware status words; word 0 bit 0 = "firmware ready" LED |

Firmware (`firmware/`):

| File | What it does |
|---|---|
| `start.S`, `link.ld` | Reset entry at 0, stack at the top of DMEM, `.bss` cleared; `.data` is forbidden (no loader after reset) |
| `include/platform.h` | Register access (`MMIO_READ/WRITE`), image buffer pointers; native build uses the mock |
| `src/workloads.c` | The five workloads: signed dot product (MUL), image mean with a runtime divisor (DIV), Gaussian, sharpening and Sobel (+ custom kernel) with the contract arithmetic |
| `src/accel_driver.c` | Configure, START, poll DONE with a poll limit, read CYCLES; error codes BUSY / CONFIG / TIMEOUT |
| `src/measure.c` | Software vs hardware: times both with the CYCLE counter, counts differing pixels |
| `src/m_check.c` | Runs all 8 RV32M instructions (inline assembly) on spec corner cases |
| `src/startup.c` | Start-up self-check on the stored image; results to scratch registers |
| `src/protocol.c` | Laptop protocol P / T / U / F / R / ERR1 (contract 8) |
| `src/uart.c` | Polling UART driver (STATUS checked before TXDATA/RXDATA) |
| `src/main.c` | Start-up checks, "OK18", command loop |

## 2. Tools and versions used

| Tool | Version used | Needed for |
|---|---|---|
| Python | 3.13.16 (3.8 or newer should work) | runner, reference |
| Icarus Verilog | 12.0 (stable) | hardware simulations |
| RISC-V GCC | riscv64-unknown-elf-gcc 13.2.0 | `build_firmware` (RV32IM build) |
| Host C compiler | gcc 13.3.0 (Windows: MinGW-w64 gcc) | `native_tests` |
| Yosys | 0.33 | only `--synth` |

If a compiler is missing, that test prints `ERROR … NOT run` and the
overall result is FAIL – nothing is faked.

## 3. How to run

```
python scripts/run_tests.py             # contract + all tests
python scripts/run_tests.py --synth     # also Yosys unit synthesis
python scripts/build_firmware.py        # only the RV32IM build
python scripts/native_tests.py          # only the native firmware tests
```

The firmware build writes `build/firmware/imem.hex`, `dmem.hex`,
`stored_image.hex`, `firmware.elf`, `firmware.dis`.

## 4. Expected successful output

```
PASS contract: G18-IF v1.0 files match SHA256SUMS
PASS  tb_soc_interconnect
PASS  tb_accel_regs
PASS  tb_counters_scratch
PASS  build_firmware
PASS  native_tests
PASS  check_vectors
PASS  mutation_check
OVERALL PASS: 7 tests passed. Summary: reports/test_summary.md
```

## 5. Actual results (run on 19 Oct 2026)

| Test | What it checks | Result |
|---|---|---|
| `tb_soc_interconnect` | 4,055 transactions: start/end/neighbour addresses of every region, holes, IMEM data access, partial MMIO accesses, byte/half accesses to RAM, random traffic with random wait states; each mapped access reaches exactly one slave exactly once and its read data comes back | PASS |
| `tb_accel_regs` | reset values, RW registers, coefficient sign extension, every range error, read-only/unused offsets, CTRL reads 0, START→BUSY→DONE, exact CYCLES, sticky DONE/ERROR, START while busy, configuration lock, clears while busy, DONE and CLEAR_DONE in the same cycle, combined CTRL bits, reset (72 register checks, 4 frames) | PASS |
| `tb_counters_scratch` | CYCLE advances exactly, INSTRET/STALL count 5,000 random cycles exactly, writes ignored, 16 scratch words with byte enables, `firmware_ready`, reset | PASS |
| `build_firmware` | RV32IM ELF (3,388 bytes code), no compressed instructions, all 8 RV32M instructions present, `_start` at 0, no `.data` | PASS |
| `native_tests` | 190 checks on the laptop: dot product, mean with 4 divisors, 15 filter cases (incl. custom −128/127, shift 31, thresholds 0/2040) vs the Python reference, driver register sequence and sign-extended coefficients, timeout/busy/config errors, injected mismatches, protocol bytes for P/T/U/F/R and ERR1 codes, start-up check | PASS |
| `check_vectors` | test data byte-identical to a fresh reference run | PASS |
| `mutation_check` | 8 broken RTL copies (region size off by one, partial MMIO allowed, wrong read routing, START while busy, no lock, no coefficient range check, DONE not sticky, STALL miscounted) – all detected | PASS |

## 6. Interface assumptions and external models

* CPU side: contract 2.2. Slave side: contract 3.1 (each slave registers
  its read data; this block routes it one cycle later).
* `sim/models/slave_model.v` – **simulation only**: generic slave with random
  wait states; stops if the master changes a waiting request.
* `sim/models/accel_ctrl_model.v` – **simulation only**: stand-in for
  Gowtham's controller handshake (busy for 60 cycles, DONE pulse). Not the
  real controller.
* `firmware/tests/native_platform.c` – **native test mock**: replaces UART,
  accelerator, counters and scratch registers on the laptop. The mock
  accelerator returns the reference image; it does not filter.
* `reference/sw_reference.py` – independent Python expected values.

## 7. Limitations and work left for integration

* The firmware has not executed on the real processor; cycle counts and the
  speed-up can only be measured after integration.
* The UART driver polls; a read of RXDATA without data would wait (the
  driver always checks STATUS first).
* At integration: connect `dbus_*` to the CPU, the slave ports to
  `word_ram` (DMEM, IMG_SW), `image_buffer` (IMG_IN, IMG_HW), `accel_regs`,
  `uart_periph`, `perf_counters`, `scratch_regs`; `acc_*` to
  `frame_controller`; `cfg_*` to `filter_datapath`; use
  `build/firmware/imem.hex`, `dmem.hex` and `stored_image.hex` as memory
  init files.
* No Vivado timing yet.

## 8. Unit synthesis (Yosys 0.33 `synth_xilinx`, not Vivado)

| Module | LUTs | FFs | DSP48E1 | BRAM |
|---|---|---|---|---|
| `soc_interconnect` | 277 | 8 | 0 | 0 |
| `accel_regs` | 179 | 161 | 0 | 0 |
| `perf_counters` | 65 | 128 | 0 | 0 |
| `scratch_regs` | 226 | 544 | 0 | 0 |

## Using the files in Vivado

Design sources: `rtl/*.v` (+ `contracts/` as include directory). Simulation
sources: `sim/*.v` and `sim/models/*.v` (simulation only). The firmware hex
files are memory initialisation files for the integrated system.

## Folder layout

```
rtl/                interconnect, register bank, counters, scratch (synthesisable)
sim/                tb_soc_interconnect.v, tb_accel_regs.v, tb_counters_scratch.v
sim/models/         slave_model.v, accel_ctrl_model.v   (simulation only)
firmware/           start.S, link.ld, include/, src/
firmware/tests/     native mock, native tests, data/ (expected values)
reference/          sw_reference.py
scripts/            run_tests.py, build_firmware.py, native_tests.py, check_vectors.py, mutation_check.py
contracts/          shared interface contract G18-IF v1.0
reports/            test_summary.md, logs/, synth_*.log
```
