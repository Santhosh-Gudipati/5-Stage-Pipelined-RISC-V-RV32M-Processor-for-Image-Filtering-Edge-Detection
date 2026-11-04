> **LEGACY SUBSYSTEM PACKAGE.** This README describes the retained independent
> fixture, generally 64×64 / contract v1.0. It is not the current production
> streaming system. See `../README.md` and `../../integrated/README.md`.

# Gowtham_Memory_Controller – image memories and processing controller

Group 18 – FPGA RISC-V Image Filtering and Edge Detection
Owner: **Thotakura Gowtham Vijay Kasyap** · Interface contract: **G18-IF v1.0** (`contracts/`)

This package contains the image/word memories, the neighbour-address
generator and the frame controller. It is tested with a small **datapath
model** (`sim/models/datapath_model.v`) – a verification stand-in, **not**
Abhishek's real datapath.

---

## 1. Responsibilities and implemented features

| File | What it does |
|---|---|
| `rtl/image_buffer.v` | 4 KiB image buffer, true dual port: CPU 32-bit word port with byte enables, accelerator 8-bit pixel port; one-cycle read latency on both; `lock` makes the CPU port wait |
| `rtl/word_ram.v` | Single-port RAM with byte enables (DMEM 32 KiB, IMG_SW 4 KiB, IMEM at integration) |
| `rtl/neighbor_addr.v` | Border flag and the address of window taps 0..8 for (row, col) |
| `rtl/frame_controller.v` | Walks the 64x64 image, reads 9 neighbours per interior pixel, streams taps to the datapath, writes the result; copies border pixels |

Details:

* Image layout (contract 5.1): pixel (r, c) = byte r*64 + c; word w holds
  pixels 4w (bits 7:0) … 4w+3. The buffer is 1024 x 32 bits; the pixel
  port writes one byte through a byte enable (Xilinx byte-write BRAM
  template).
* Protection: while `acc_busy` (= `lock`) the CPU port answers
  `s_ready = 0`, so the CPU waits and cannot read or change a buffer the
  accelerator is using.
* Controller schedule: interior pixel 12 cycles (9 reads, the last tap one
  cycle later, result 2 cycles after that, write), border pixel 2 cycles
  (read, write the same value). Frame = 3844 x 12 + 252 x 2 =
  **46,632 busy cycles** (0.088 pixels/cycle; abstract target ≥ 0.02).
* Output pixels are written in strictly increasing order 0..4095, each
  exactly once. `acc_done` pulses in the cycle of the last write; `acc_busy`
  is 0 from the next cycle. START while busy is ignored. Reset stops a frame.

## 2. Tools and versions used

| Tool | Version used | Needed for |
|---|---|---|
| Python | 3.13.16 (3.8 or newer should work) | runner, reference |
| Icarus Verilog | 12.0 (stable) | simulations |
| Yosys | 0.33 | only `--synth` |

## 3. How to run

```
python scripts/run_tests.py            # contract check + all tests
python scripts/run_tests.py --synth    # also Yosys unit synthesis
python reference/frame_reference.py    # regenerate vectors (optional)
```

## 4. Expected successful output

```
PASS contract: G18-IF v1.0 files match SHA256SUMS
PASS  tb_neighbor_addr
PASS  tb_image_buffer
PASS  tb_word_ram
PASS  tb_frame_controller
PASS  check_vectors
PASS  mutation_check
OVERALL PASS: 6 tests passed. Summary: reports/test_summary.md
```

## 5. Actual results (run on 19 Oct 2026)

| Test | What it checks | Result |
|---|---|---|
| `tb_neighbor_addr` | **every** pixel x tap (36,864 cases) and every border flag against the reference | PASS |
| `tb_image_buffer` | initial file through both ports, all 16 byte-enable patterns, pixel writes in every lane, exact one-cycle latency, 6,000 random mixed operations (both ports in the same cycle), lock: 20 cycles of waiting with no change | PASS |
| `tb_word_ram` | 29,248 accesses (8192-word RAM) against a shadow model, all byte enables, read-before-write | PASS |
| `tb_frame_controller` | 5 whole frames (4 images + restart right after DONE): every read address and tap order, border reads, write order, exactly-once writes, single DONE on pixel 4095, busy time = 46,632, CPU waits while busy, START while busy ignored, reset mid-frame, output compared with the reference | PASS |
| `check_vectors` | shipped vectors are byte-identical to a fresh reference run | PASS |
| `mutation_check` | 7 broken RTL copies (neighbour offsets, border column, lock ignored, wrong lane, early DONE, wrong border value, byte enable ignored) – all detected | PASS |

## 6. Interface assumptions and external models

* Ports follow contract 3.1 (slave port), 4.1 (`acc_start/acc_busy/acc_done`)
  and 5.2/5.3 (pixel port, tap stream).
* `sim/models/datapath_model.v` – **SIMULATION-ONLY VERIFICATION MODEL**,
  not Abhishek's datapath. It follows the tap-stream timing (result exactly
  2 cycles after tap 8), stops the simulation if taps arrive out of order,
  and returns a position-weighted checksum `(1*p0 + … + 9*p8) mod 256`, so a
  wrong neighbour or tap order changes the output. Never synthesise it.
* `reference/frame_reference.py` – independent Python reference for the
  neighbour table, the expected output images (same checksum + border copy)
  and the expected busy time.

## 7. Limitations and work left for integration

* No real filtering is checked here (that is Abhishek's datapath).
* The controller does not overlap the reads of the next pixel with the
  wait for the result (simple and well within the latency target; could be
  pipelined later as a stretch goal).
* If the datapath never answers, the controller waits forever (the
  contract guarantees an answer after 2 cycles).
* At integration: `acc_start` from `accel_regs`, `acc_busy` to `accel_regs`
  and to `lock` of both image buffers, `acc_done` to `accel_regs`,
  tap/res to `filter_datapath`. For IMEM, instantiate `word_ram` with
  `WORDS = 8192`, `INIT_FILE = imem.hex` and `s_we = 0`.
* No Vivado timing yet.

## 8. Unit synthesis (Yosys 0.33 `synth_xilinx`, not Vivado)

| Module | LUTs | FFs | DSP48E1 | BRAM (RAMB18 equivalents) |
|---|---|---|---|---|
| `image_buffer` (4 KiB) | 17 | 2 | 0 | 2 |
| `word_ram`, WORDS = 8192 (32 KiB) | 4 | 0 | 0 | 16 |
| `frame_controller` + `neighbor_addr` | 86 | 26 | 0 | 0 |

The memories map to Block RAM as intended.

## Using the files in Vivado

Design sources: `rtl/*.v` (+ `contracts/` as include directory).
Simulation sources: `sim/*.v` and `sim/models/datapath_model.v`
(simulation only). Copy `sim/vectors/*` into the simulation folder.

## Folder layout

```
rtl/          memories, address generator, controller (synthesisable)
sim/          tb_image_buffer.v, tb_word_ram.v, tb_neighbor_addr.v, tb_frame_controller.v
sim/models/   datapath_model.v   (simulation-only stand-in for the datapath)
sim/vectors/  neighbour table, test images, expected outputs, frame timing
reference/    frame_reference.py
scripts/      run_tests.py, check_vectors.py, mutation_check.py
contracts/    shared interface contract G18-IF v1.0
reports/      test_summary.md, logs/, synth_*.log
```
