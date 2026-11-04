> **IMPORTED LEGACY TEST REPORT.** Not rerun as part of this streaming
> delivery and not evidence for the current integrated accelerator.

# Gowtham_Memory_Controller - test summary

Run: 2026-10-19 12:51:10 on Linux x86_64

* python: 3.13.16
* iverilog: Icarus Verilog version 12.0 (stable) ()
* yosys: Yosys 0.33 (git sha1 2584903a060)

| Test | Result | Details |
|---|---|---|
| tb_neighbor_addr | PASS | PASS tb_neighbor_addr: all 36864 pixel/tap addresses and border flags correct |
| tb_image_buffer | PASS | PASS tb_image_buffer: contents, byte lanes, latency, random traffic and lock correct |
| tb_word_ram | PASS | PASS tb_word_ram: 29248 accesses match the shadow model |
| tb_frame_controller | PASS | PASS tb_frame_controller: 5 frames correct (order, neighbours, borders, done, timing, lock, reset) |
| check_vectors | PASS | PASS check_vectors: 10 vector files reproduce exactly from the reference |
| mutation_check | PASS | PASS mutation_check: all 7 injected bugs were detected |

## Coverage counters printed by the tests

**tb_neighbor_addr**

    COVER neighbor cases=36864 border_pixels=252 interior_pixels=3844

**tb_image_buffer**

    COVER image_buffer cpu_reads=3562 pixel_reads=2513 byte_enable_patterns=16 lock_cycles=20

**tb_word_ram**

    COVER word_ram accesses=29248 writes=10064

**tb_frame_controller**

    COVER frames=5 images=random,gradient,constant,index start_while_busy=1 restart_after_done=1 reset_mid_frame=1
    COVER busy_cycles_per_frame=46632 throughput=0.087 pixels/cycle

## Unit synthesis (Yosys synth_xilinx, before place and route)

| Target | Top | LUTs | FFs | DSP48E1 | RAMB18 equiv. | LUTRAM cells |
|---|---|---|---|---|---|---|
| image_buffer | image_buffer | 17 | 2 | 0 | 2 | 0 |
| word_ram_32KiB | word_ram | 4 | 0 | 0 | 16 | 0 |
| frame_controller | frame_controller | 86 | 26 | 0 | 0 | 0 |

These are Yosys estimates for one module, not Vivado results and not place-and-route timing.

**Overall: PASS** (6/6 tests passed)
