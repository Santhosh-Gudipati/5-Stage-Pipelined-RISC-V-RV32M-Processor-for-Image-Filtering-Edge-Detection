> **IMPORTED LEGACY TEST REPORT.** Not rerun as part of this streaming
> delivery and not evidence for the current integrated accelerator.

# Nachekketh_UART_Board_Host - test summary

Run: 2026-10-19 12:52:28 on Linux x86_64

* python: 3.13.16
* iverilog: Icarus Verilog version 12.0 (stable) ()
* yosys: Yosys 0.33 (git sha1 2584903a060)

| Test | Result | Details |
|---|---|---|
| tb_uart_loopback | PASS | PASS tb_uart_loopback: 3300 bytes in order, 217 clocks per bit at the board divider |
| tb_uart_rx_serial | PASS | PASS tb_uart_rx_serial: 834 bytes (256 values at 3 baud offsets, 64 with noise spikes, 2 after recovery), glitches rejected, framing error recovered |
| tb_uart_fifo | PASS | PASS tb_uart_fifo: boundaries, overflow, flush, reset and 20000 random cycles correct |
| tb_uart_periph | PASS | PASS tb_uart_periph: registers, FIFO boundary, waits, errors and recovery correct at 217 clocks/bit |
| tb_board_top | PASS | PASS tb_board_top: 25 MHz clock, reset release after lock, LEDs and 115200-baud echo correct |
| check_pins | PASS | PASS check_pins: 20 pins and IO standards match Digilent's master XDC |
| host_tests | PASS | PASS host_tests: 21 tests passed, 0 skipped |
| mutation_check | PASS | PASS mutation_check: all 7 injected bugs were detected |

## Coverage counters printed by the tests

**tb_uart_loopback**

    COVER loopback board_divider_bytes=300 fast_bytes=3000 frame_cycles=2170 bit_cycles=217

**tb_uart_rx_serial**

    COVER rx_serial bytes=834 baud_offsets=0,+2.5,-2.5 percent glitch=1 false_start=1 data_bit_spikes=192 framing_errors=1 reset_mid_frame=1

**tb_uart_fifo**

    COVER fifo full_cycles=921 dropped_pushes=226 push_pop_when_full=211

**tb_uart_periph**

    COVER uart_periph tx_bytes=20 rx_bytes=24 fifo_full=1 overflow=1 framing_error=1 flush=1 empty_read_wait=2717 tx_wait_max=2169

**tb_board_top**

    COVER board clock_period_ps=40000 heartbeat_toggles=2352 echoed_bytes=65 reset_button_presses=2

**host_tests**

    COVER host_tests run=21 skipped=0

## Unit synthesis (Yosys synth_xilinx, before place and route)

| Target | Top | LUTs | FFs | DSP48E1 | RAMB18 equiv. | LUTRAM cells |
|---|---|---|---|---|---|---|
| uart_periph | uart_periph | 176 | 210 | 0 | 0 | 0 |
| nexys_a7_top | nexys_a7_top | 1 | 27 | 0 | 0 | 0 |

These are Yosys estimates for one module, not Vivado results and not place-and-route timing.

**Overall: PASS** (8/8 tests passed)
