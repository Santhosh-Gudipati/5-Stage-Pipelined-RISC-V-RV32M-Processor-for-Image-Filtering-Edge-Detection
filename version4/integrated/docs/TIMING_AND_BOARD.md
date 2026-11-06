# Timing correctness and board acceptance

Imported reports/vivado files describe the uploaded baseline. They do not
validate the new line-buffer/pipelined architecture. Rebuild and replace them
with reports from this exact source/firmware before programming.

## What was checked here

- The oscillator/MMCM parameters calculate 100 MHz -> 25 MHz.
- Board clock simulation checks a 40,000 ps period.
- UART uses the real intended divider, 217 cycles per bit; serial loopback and
  full C-on-CPU upload/download execute with that divider.
- Registered bus and memory latency, pipeline stalls, filter result latency,
  output order, buffer locking and reset behavior are tested in HDL simulation.

These are logical/cycle checks. They are not static timing analysis. No Vivado
is installed here, so target synthesis, routed timing, utilization and physical
operation for this integrated design are NOT RUN.

## Run physical timing checks

Run scripts/build_fpga.tcl in Vivado after functional tests pass. Inspect:

| Report | Acceptance check |
|---|---|
| routed_timing.rpt | WNS >= 0, TNS=0, setup failing endpoints=0; WHS >= 0, THS=0; pulse-width violations=0 |
| check_timing.rpt | No missing clocks, combinational loops or unconstrained internal functional endpoints |
| clock_networks.rpt | 100 MHz primary clock and correctly generated 25 MHz MMCM output, properly buffered |
| clock_interaction.rpt | No unexplained cross-domain functional path |
| cdc.rpt | Inspect asynchronous reset/UART synchronization; no unexplained unsafe crossing |
| drc.rpt | No errors; review critical warnings rather than blindly suppressing them |
| synthesis_utilization.rpt / routed_utilization.rpt | BRAM inference, DSP/LUT/FF resources within xc7a100t limits |

A post-synthesis positive slack is insufficient. Use the ROUTED report. Do not
infer maximum FPGA clock frequency from a pre-route critical path estimate.
Do not lower clock constraints to hide a violation: the MMCM still generates
25 MHz unless its hardware settings are changed consistently.

## Timing exceptions retained from the owner

The original XDC treats external CPU_RESETN and UART receive as asynchronous.
CPU reset asserts asynchronously into reset_sync and releases through three
stages. UART receive enters the two-flop rx_meta/rx_sync synchronizer. False paths
from external asynchronous inputs stop at the first sequential boundary; they
do not waive timing from one functional register to the next.

LEDs and asynchronous UART TX have no external sampling clock, so their output
paths have no synchronous output-delay contract. The XDC excludes these output
endpoints. Internal UART shift/timer paths and all SoC logic remain timed.
These exceptions must not be expanded to memory buses or CPU paths.

## Pins

The supplied XDC is byte-identical to Nachekketh's attachment and uses Digilent's
master file: E3 clock, C12 CPU_RESETN, C4 laptop-to-FPGA RX, D4 FPGA-to-laptop TX.
The 16 LED pins are H17 K15 J13 N14 R18 V17 U17 U16 V16 T15 U14 T16 V15 V14 V12 V11.

## Physical acceptance sequence

1. Connect PROG/UART USB with a data cable. Enable board power. Hardware Manager
   should detect xc7a100t_0. Detection alone is not a functional test.
2. Run simulation, routed build and report checks. Generate top.bit.
3. Program using scripts/program.tcl. A successful program operation only
   establishes configuration success.
4. Require LD14 high and LD15 heartbeat. Wait for LD2 firmware-ready.
5. Require LD8 low and fault-code LEDs LD7:LD4 all zero. Require LD3 low.
6. Run host ping and tests commands. Require zero M mask and three zero image
   mismatch fields. Fresh-bitstream dot=-132 and mean=123.
7. Upload your image and run --mode all. Require all 65,536 pixels to agree for
   each returned software/hardware pair, with both mismatch counts zero.
8. Run the signed custom example. Inspect the saved input, software and hardware
   image files and results.json.
9. Press CPU_RESETN and repeat ping/tests. BRAM is retained, so image mean can
   change with the image currently uploaded. Filter comparisons must still agree.
10. Power-cycle, program again and repeat the fresh-bitstream checks. Flash
    persistence is outside this submission's JTAG workflow.

Capture the actual reports, host output/results.json and an LED photograph for
your faculty demonstration. No physical FPGA success is claimed by this package
until you have completed these steps on the board.
