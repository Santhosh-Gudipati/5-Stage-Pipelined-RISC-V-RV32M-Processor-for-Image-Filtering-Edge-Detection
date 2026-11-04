> **IMPORTED LEGACY TEST REPORT.** Not rerun as part of this streaming
> delivery and not evidence for the current integrated accelerator.

# Abhishek_Filter_Datapath - test summary

Run: 2026-10-19 12:49:54 on Linux x86_64

* python: 3.13.16
* iverilog: Icarus Verilog version 12.0 (stable) ()
* yosys: Yosys 0.33 (git sha1 2584903a060)

| Test | Result | Details |
|---|---|---|
| tb_filter_kernel_rom | PASS | PASS tb_filter_kernel_rom: 477 coefficients correct |
| tb_filter_postproc | PASS | PASS tb_filter_postproc: 14636 cases match the oracle |
| tb_filter_datapath | PASS | PASS tb_filter_datapath: 4623 windows match the oracle with exact 2-cycle latency |
| oracle_selfcheck | PASS | PASS oracle_selfcheck: hand-calculated windows agree |
| check_vectors | PASS | PASS check_vectors: 2 vector files reproduce exactly from the oracle |
| mutation_check | PASS | PASS mutation_check: all 6 injected bugs were detected |

## Coverage counters printed by the tests

**tb_filter_kernel_rom**

    COVER kernel_rom checks=477 (4 modes, 9 taps, 50 custom sets)

**tb_filter_postproc**

    COVER postproc cases=14636 output_0=8143 output_255=6050 output_between=443

**tb_filter_datapath**

    COVER windows=4623 gaussian=931 sharpen=941 sobel=1642 custom=1109
    COVER clamp_low=879 clamp_high=499 accumulation_limit=5 gaussian_shift_ignored=684
    COVER sobel_threshold_equal=152 sobel_threshold_minus_1=151
    COVER tap_gaps=4692 back_to_back_windows=722 reset_mid_window=1

## Unit synthesis (Yosys synth_xilinx, before place and route)

| Target | Top | LUTs | FFs | DSP48E1 | RAMB18 equiv. | LUTRAM cells |
|---|---|---|---|---|---|---|
| filter_datapath | filter_datapath | 455 | 138 | 2 | 0 | 0 |

These are Yosys estimates for one module, not Vivado results and not place-and-route timing.

**Overall: PASS** (6/6 tests passed)
