> **LEGACY SUBSYSTEM PACKAGE.** This README describes the retained independent
> fixture, generally 64×64 / contract v1.0. It is not the current production
> streaming system. See `../README.md` and `../../integrated/README.md`.

# Abhishek_Filter_Datapath – 3x3 filter arithmetic

Group 18 – FPGA RISC-V Image Filtering and Edge Detection
Owner: **Themballi Abhishek** · Interface contract: **G18-IF v1.0** (`contracts/`)

This package contains only the mathematical datapath of the image
accelerator. It is tested without the processor and without Gowtham's
controller: a small stimulus driver in the testbench plays the controller.

---

## 1. Responsibilities and implemented features

| File | What it does |
|---|---|
| `rtl/filter_datapath.v` | Top: tap-stream input, two MAC lanes, post-processing, result register |
| `rtl/filter_kernel_rom.v` | Coefficients per tap: Gaussian, sharpen, Sobel Gx and Gy, programmable kernel |
| `rtl/filter_mac.v` | Signed multiply-accumulate: unsigned pixel x signed coefficient, signed 32-bit sum |
| `rtl/filter_postproc.v` | Arithmetic shift, saturation to 0..255, Sobel `abs(Gx)+abs(Gy) >= threshold` |

Arithmetic (contract 5.4):

* pixel 0..255 (treated as positive), coefficient −128..127 (signed),
  product signed 17-bit, sum signed 32-bit. The largest possible window sum
  is 9 x 255 x 128 = 293,760, so 32 bits never overflow.
* Gaussian `1 2 1 / 2 4 2 / 1 2 1`, shift fixed at 4 (SHIFT register ignored).
* Sharpen `0 -1 0 / -1 5 -1 / 0 -1 0` and custom kernel: shift by SHIFT.
* Shift is arithmetic (keeps the sign, no rounding); then clamp to 0..255.
* Sobel: Gx and Gy are computed **at the same time** from the same nine taps
  (two MAC lanes), output 255 if `abs(Gx) + abs(Gy) >= THRESHOLD`, else 0.

Interface timing (contract 5.3): taps 0..8 arrive in order (gaps allowed),
`tap_last` on tap 8. `res_valid` is a one-cycle pulse exactly **2 cycles**
after the last tap; `res_pixel` is held until the next result. A new
window may start the cycle after tap 8 (back to back). Two extra outputs,
`res_sum_x` and `res_sum_y`, show the sums for verification.

## 2. Tools and versions used

| Tool | Version used | Needed for |
|---|---|---|
| Python | 3.13.16 (3.8 or newer should work) | runner, oracle, vector generators |
| Icarus Verilog | 12.0 (stable) | simulations |
| Yosys | 0.33 | only `--synth` |

## 3. How to run

```
python scripts/run_tests.py            # contract check + all tests
python scripts/run_tests.py --synth    # also Yosys unit synthesis
python reference/gen_datapath_vectors.py   # regenerate vectors (optional)
```

## 4. Expected successful output

```
PASS contract: G18-IF v1.0 files match SHA256SUMS
PASS  tb_filter_kernel_rom
PASS  tb_filter_postproc
PASS  tb_filter_datapath
PASS  oracle_selfcheck
PASS  check_vectors
PASS  mutation_check
OVERALL PASS: 6 tests passed. Summary: reports/test_summary.md
```

## 5. Actual results (run on 19 Oct 2026)

| Test | What it checks | Result |
|---|---|---|
| `tb_filter_kernel_rom` | all 9 taps of every kernel (typed in from the contract) + 50 custom sets incl. −128/127; 477 checks | PASS |
| `tb_filter_postproc` | 14,636 cases: every shift 0..31, exact clamp boundaries (−1/0/255/256 after shift), full sum range, Sobel threshold −1/=/+1, 0 and 65535 | PASS |
| `tb_filter_datapath` | 4,623 whole windows through the real tap interface; pixel, Gx/S and Gy sums and the exact 2-cycle latency | PASS |
| `oracle_selfcheck` | the oracle against hand-calculated windows | PASS |
| `check_vectors` | the shipped vectors are byte-identical to a fresh oracle run | PASS |
| `mutation_check` | 6 deliberately broken RTL copies (Sobel `>`, logical shift, signed pixel, wrong Gaussian weight, wrong latency, Gy sign) – all detected | PASS |

Coverage (from `reports/test_summary.md`):

```
windows=4623 gaussian=931 sharpen=941 sobel=1642 custom=1109
clamp_low=879 clamp_high=499 accumulation_limit=5 gaussian_shift_ignored=684
sobel_threshold_equal=152 sobel_threshold_minus_1=151
tap_gaps=4692 back_to_back_windows=722 reset_mid_window=1
```

## 6. Interface assumptions and external models

* Inputs/outputs exactly as contract 5.3 (tap stream) and 4.1 (`cfg_*`).
* `cfg_*` must stay constant while a frame runs (the register bank locks it);
  the testbench waits until the last result before changing it.
* The datapath has no ready signal: it accepts every valid tap.
* No external model is needed. The stimulus driver lives in the testbench.
* `reference/filter_oracle.py` – independent mathematical model with Python
  integers (no shared code with the RTL). It also has `filter_frame()` for a
  whole 64x64 image, useful at integration.

## 7. Limitations and work left for integration

* Border pixels are not handled here (the controller copies them).
* Not yet connected to the real controller (`frame_controller`, Gowtham) or
  register bank (`accel_regs`, Srinivas). At integration: connect
  `tap_*`/`res_*` to the controller and `cfg_*` to `accel_regs`.
* No whole-image result on hardware yet; no Vivado timing yet.

## 8. Unit synthesis (Yosys 0.33 `synth_xilinx`, not Vivado)

| Module | LUTs | FFs | DSP48E1 | BRAM |
|---|---|---|---|---|
| `filter_datapath` | 455 | 138 | 2 | 0 |

## Using the files in Vivado

Design sources: `rtl/*.v` and `contracts/g18_contract.vh` (add `contracts/`
as an include directory). Simulation sources: `sim/*.v`; copy the files in
`sim/vectors/` into the simulation folder.

## Folder layout

```
rtl/          datapath RTL (synthesisable)
sim/          tb_filter_datapath.v, tb_filter_postproc.v, tb_filter_kernel_rom.v
sim/vectors/  datapath_vectors.txt, postproc_vectors.txt
reference/    filter_oracle.py, gen_datapath_vectors.py, gen_postproc_vectors.py
scripts/      run_tests.py, check_vectors.py, mutation_check.py
contracts/    shared interface contract G18-IF v1.0
reports/      test_summary.md, logs/, synth_*.log
```
