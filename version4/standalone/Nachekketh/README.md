> **LEGACY SUBSYSTEM PACKAGE.** This README describes the retained independent
> fixture, generally 64×64 / contract v1.0. It is not the current production
> streaming system. See `../README.md` and `../../integrated/README.md`.

# Nachekketh_UART_Board_Host – UART, board support and laptop utility

Group 18 – FPGA RISC-V Image Filtering and Edge Detection
Owner: **Ambati N Nachekketh** · Interface contract: **G18-IF v1.0** (`contracts/`)

UART hardware, the Nexys A7-100T board top/constraints and the laptop
program. Everything is tested on its own; the future SoC is replaced by a
clearly marked simulation model.

---

## 1. Responsibilities and implemented features

Hardware (`rtl/`):

| File | What it does |
|---|---|
| `uart_tx.v` | 8N1 transmitter, `CLKS_PER_BIT` = 217 at 25 MHz (115200 baud) |
| `uart_rx.v` | 8N1 receiver: two-flip-flop synchroniser, 3 samples per bit with majority vote, glitch/false-start rejection, framing error, waits for an idle line after an error (recovery) |
| `uart_fifo.v` | 16-entry receive FIFO, drop + flag when full, flush |
| `uart_periph.v` | Slave-port peripheral: TXDATA (waits while busy), STATUS, RXDATA (waits while empty), CTRL (clear errors / flush), sticky overflow and framing flags |
| `board/reset_sync.v` | Reset: asynchronous assert, release after 3 clock edges |
| `board/nexys_a7_top.v` | MMCM 100 → 25 MHz, BUFG, reset from CPU_RESETN and MMCM lock, heartbeat LED, LED mapping, instance of the future `g18_soc` |
| `constraints/nexys_a7_100t.xdc` | Pins (checked against Digilent's master XDC), 100 MHz clock, false paths for asynchronous I/O |

Laptop (`host/`):

| File | What it does |
|---|---|
| `g18_host.py` | Command line tool: `ping`, `tests`, `run` (upload image, custom coefficients, run filters, save and show results) |
| `g18_protocol.py` | Protocol client (contract 8): exact reads, boot banner, ERR1 codes, timeouts, signed coefficient encoding |
| `g18_image.py` | PGM/raw reading without extra packages, PNG/JPG via Pillow, area-average resize to 64x64, side-by-side comparison image, text preview |
| `sim_endpoint.py` | **Simulated** FPGA for tests and `--simulate` (returns the inverted image, not filtering) |

## 2. Tools and versions used

| Tool | Version used | Needed for |
|---|---|---|
| Python | 3.13.16 (3.8 or newer should work) | runner, host program, tests |
| Icarus Verilog | 12.0 (stable) | simulations |
| Pillow | 12.3.0 (optional) | PNG/JPG input and PNG output (PGM works without it) |
| pyserial | 3.5 | only for a real board (`--port`) |
| Yosys | 0.33 | only `--synth` |

## 3. How to run

```
python scripts/run_tests.py             # contract + all tests
python scripts/run_tests.py --synth     # also Yosys unit synthesis
python host/tests/run_host_tests.py     # only the laptop tests
```

Laptop program (after integration, with the board on COM5):

```
python -m pip install pyserial pillow
python host/g18_host.py --port COM5 ping
python host/g18_host.py --port COM5 tests
python host/g18_host.py --port COM5 run --image photo.png --mode all --show
python host/g18_host.py --port COM5 run --image photo.png --mode sobel --threshold 200
python host/g18_host.py --port COM5 run --mode custom --coeffs "0,-1,0,-1,5,-1,0,-1,0"
python host/g18_host.py --simulate run --mode all       # no board needed (placeholder data)
```

Results go to `results/`: `input`, `<filter>_software`, `<filter>_accelerator`,
`<filter>_comparison` (input | software | accelerator) as .pgm and .png, and
`results.json` with cycles and mismatch counts. Exit code 3 = the software
and accelerator images differ.

## 4. Expected successful output

```
PASS contract: G18-IF v1.0 files match SHA256SUMS
PASS  tb_uart_loopback
PASS  tb_uart_rx_serial
PASS  tb_uart_fifo
PASS  tb_uart_periph
PASS  tb_board_top
PASS  check_pins
PASS  host_tests
PASS  mutation_check
OVERALL PASS: 8 tests passed. Summary: reports/test_summary.md
```

## 5. Actual results (run on 19 Oct 2026)

| Test | What it checks | Result |
|---|---|---|
| `tb_uart_loopback` | TX → RX at the board divider (300 bytes incl. 0x00/0xFF/0x55/0xAA; frame measured = 2,170 clocks = 10 x 217) and 3,000 back-to-back bytes at a fast divider | PASS |
| `tb_uart_rx_serial` | real-time serial stimulus: all 256 values at exact, +2.5 % and −2.5 % baud; 192 one-clock noise spikes on data-bit sample points; idle glitch; short false start; bad stop bit + break → framing error then recovery; reset mid-frame (834 bytes) | PASS |
| `tb_uart_fifo` | full at exactly 16, push when full dropped, push+pop when full, pop when empty, flush, reset, 20,000 random cycles vs a queue model | PASS |
| `tb_uart_periph` | at 217 clocks/bit: 20 TX bytes in order with write waits, RX order, 17th byte → overflow, empty read waits for data, framing flag, CTRL clear/flush, read-only writes ignored, reset during TX | PASS |
| `tb_board_top` | with simulation models: 40 ns system clock, reset held until MMCM lock, LEDs, heartbeat, 65 bytes echoed at 115200 baud through the board pins, reset button | PASS |
| `check_pins` | all 20 pins and IO standards equal Digilent's `Nexys-A7-100T-Master.xdc` (copy in `reference/`) | PASS |
| `host_tests` | 21 unit tests: coefficient encoding (−128 → 0x80 …), run packet little-endian, full session with boot banner, fragmented replies (1–7 bytes per read), truncated payload (exact byte count reported), no answer, wrong tag, ERR1 codes 1 and 2, wrong upload size, PGM P5/P2, area resize, PNG colour → gray, montage, CLI run | PASS (0 skipped) |
| `mutation_check` | 7 broken RTL copies (MSB-first receive, 9-bit frame, stop bit not checked, no majority vote, FIFO overfill, RX read does not wait, overflow not sticky) – all detected | PASS |

## 6. Interface assumptions and external models

* UART registers and protocol: contract sections 7 and 8; board ports and
  `g18_soc` ports: contract section 9.
* `sim/models/MMCME2_BASE.v`, `sim/models/BUFG.v` – **simulation only**
  stand-ins for the Xilinx primitives (Vivado uses the real ones).
* `sim/models/g18_soc_model.v` – **simulation only** stand-in for the future
  SoC: a small state machine that echoes bytes through the real
  `uart_periph`. It has no processor.
* `scripts/synth/g18_soc_blackbox.v` – empty black box, only so the board top
  can be synthesis-checked before the SoC exists.
* `host/sim_endpoint.py` – **simulated** FPGA for the laptop tests.

## 7. Limitations and work left for integration

* The board top needs the real `g18_soc` (written at integration). Until
  then no bitstream can be built.
* Not tested on a physical board yet; no Vivado timing or utilisation yet.
* The laptop tool checks that the software and accelerator images agree and
  that the FPGA's mismatch count is right; it does not compute filters itself.
* `--simulate` numbers are placeholders and are labelled as such.

## 8. Unit synthesis (Yosys 0.33 `synth_xilinx`, not Vivado)

| Module | LUTs | FFs | DSP48E1 | BRAM |
|---|---|---|---|---|
| `uart_periph` (TX, RX, 16-byte FIFO) | 176 | 210 | 0 | 0 |
| `nexys_a7_top` (SoC as black box) | 1 | 27 | 0 | 0 |

## Using the files in Vivado

Design sources: `rtl/*.v`, `rtl/board/*.v` (+ `contracts/` as include
directory), constraints: `constraints/nexys_a7_100t.xdc`, top module
`nexys_a7_top`, part `xc7a100tcsg324-1`. Never add `sim/models/` to the
design sources (they would replace the real MMCM/BUFG).

## Folder layout

```
rtl/               uart_tx.v, uart_rx.v, uart_fifo.v, uart_periph.v
rtl/board/         nexys_a7_top.v, reset_sync.v
constraints/       nexys_a7_100t.xdc
sim/               UART and board testbenches
sim/models/        MMCME2_BASE.v, BUFG.v, g18_soc_model.v   (simulation only)
host/              g18_host.py, g18_protocol.py, g18_image.py, sim_endpoint.py
host/tests/        test_host.py, run_host_tests.py
reference/         Digilent Nexys-A7-100T-Master.xdc (pin reference)
scripts/           run_tests.py, check_pins.py, mutation_check.py, synth/
contracts/         shared interface contract G18-IF v1.0
reports/           test_summary.md, logs/, synth_*.log
```
