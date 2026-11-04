> **IMPORTED LEGACY TEST REPORT.** Not rerun as part of this streaming
> delivery and not evidence for the current integrated accelerator.

# Srinivas_MMIO_Firmware - test summary

Run: 2026-10-19 12:52:49 on Linux x86_64

* python: 3.13.16
* iverilog: Icarus Verilog version 12.0 (stable) ()
* yosys: Yosys 0.33 (git sha1 2584903a060)

| Test | Result | Details |
|---|---|---|
| tb_soc_interconnect | PASS | PASS tb_soc_interconnect: 4055 transactions decoded, routed and answered exactly once |
| tb_accel_regs | PASS | PASS tb_accel_regs: permissions, ranges, lock, sticky flags, START/BUSY/DONE and CYCLES correct |
| tb_counters_scratch | PASS | PASS tb_counters_scratch: counters exact, writes ignored, scratch read/write and reset correct |
| build_firmware | PASS | PASS build_firmware: RV32IM ELF built, no compressed instructions, all 8 RV32M instructions present, imem/dmem hex written |
| native_tests | PASS | PASS native_tests: 190 checks (workloads, driver, protocol, start-up) on the native mock |
| check_vectors | PASS | PASS check_vectors: 20 data files reproduce exactly from the reference |
| mutation_check | PASS | PASS mutation_check: all 8 injected bugs were detected |

## Coverage counters printed by the tests

**tb_soc_interconnect**

    COVER interconnect transactions=4055 error_responses=1868 wait_cycles=978
    COVER per_region dmem=398 img_in=445 img_hw=391 img_sw=439 accel=382 uart=411 counter=346 scratch=405 imem=429 unmapped=409

**tb_accel_regs**

    COVER accel_regs register_checks=72 frames=4

**tb_counters_scratch**

    COVER counters retire_pulses=2535 stall_cycles=1605 scratch_words=16

**build_firmware**

    COVER firmware code_bytes=3388 rodata_bytes=400 instructions=847 m_instructions_present=8/8

**native_tests**

    COVER software_filter cases=15 (Gaussian, sharpen, Sobel, custom)
    COVER driver runs=16 timeout=1 busy=1 config_error=1 injected_mismatches=5
    COVER protocol commands=P,T,U,F,R(custom),R(gauss),ERR1(1),ERR1(1),ERR1(2) bytes_out=16512
    COVER native checks=190

## Unit synthesis (Yosys synth_xilinx, before place and route)

| Target | Top | LUTs | FFs | DSP48E1 | RAMB18 equiv. | LUTRAM cells |
|---|---|---|---|---|---|---|
| soc_interconnect | soc_interconnect | 277 | 8 | 0 | 0 | 0 |
| accel_regs | accel_regs | 179 | 161 | 0 | 0 | 0 |
| perf_counters | perf_counters | 65 | 128 | 0 | 0 | 0 |
| scratch_regs | scratch_regs | 226 | 544 | 0 | 0 | 0 |

These are Yosys estimates for one module, not Vivado results and not place-and-route timing.

**Overall: PASS** (7/7 tests passed)
