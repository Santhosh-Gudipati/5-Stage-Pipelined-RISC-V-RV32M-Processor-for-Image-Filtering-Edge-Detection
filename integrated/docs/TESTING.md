# Reproduce and diagnose the tests

## Executed verification layout

| Regression | Runs | Main coverage |
|---|---:|---|
| muldiv | 1 | 4768 supplied arithmetic vectors, all eight operations, zero divisors, signed overflow, high halves, kill |
| filter | 1 | 4623 windows and 14636 post-processing vectors; signed MAC, normalization, saturation, threshold boundaries, tap gaps and latency |
| cpu | 54 | 27 supplied architectural programs at 0 and 3 memory wait clocks; retired PC/instruction/register values, faults and final RAM |
| neighbors | 1 | All 64x64 positions x 9 taps, including border flags |
| fabric | 1 | Real bus/slaves/BRAMs/controller/filter/UART; four full frames, all byte masks, locking, flags, counters, FIFO, framing and reset |
| system | 1 | Real compiled C on the real CPU; startup workloads, UART commands, new-image upload, signed coefficients and both returned images |
| board | 1 | Complete top with real SoC; clock and reset smoke checks |
| soc_fault | 2 | Real SoC invalid instruction fetch and contracted 32 KiB data-boundary bus fault |
| Native C | 1 | 190 checks using the clearly labelled software mock |
| Host utility | 1 | 21 Python unit cases, fragmented/truncated replies, errors and encoding |
| Golden reproduction | 1 | 541186 values/records reproduced by independent ISA/math models |
| Total | 65 | Zero failed in the supplied executed logs |

The 62 HDL runs perform 1,167,870 check calls. Native/host tests are additional
software checks. Suite counts and individual assertions are reported separately.
No line/branch coverage percentage or exhaustive proof is claimed.

## Full XSim run

In Vivado Tcl Console, use:

```tcl
source {C:/FPGA/RV32IM_Image_System/scripts/run_xsim.tcl}
```

The script checks memory-file presence, token format and length before compiling.
The common check task rejects unknown X/Z values; two unknowns cannot count as a
passing equality. All numeric expected values come from hex files, including
control constants. The Verilog does not calculate a filter or M-extension oracle.

Expected successful check lines include:

```text
PASS: M operation 4 vector ...
PASS: signed MAC X
PASS: busy configuration lock
PASS: full frame write count
PASS: UART recovery after reset
PASS: C workload and M results
PASS: software/hardware mismatch count
PASS: download image 1 pixel 4095
Total tests: 53517, Passed: 53517, Failed: 0
```

The full HDL runner ends with 62 passed runs. The complete portable runner ends
with 65 passed runs. These are expected XSim outputs based on executed Verilator
results; no XSim execution is claimed here.

## Explicit simulator commands

Use a **Vivado Command Prompt** in the project root:

```bat
cd /d C:\FPGA\RV32IM_Image_System
xvlog -i contracts -i rtl/Santhosh -i sim -f scripts/rtl_files.txt sim/tb_system.v
xelab tb_system -L unisims_ver -debug typical -s manual_system
xsim manual_system -tclbatch scripts/xsim_run.tcl -log reports/manual_system.log
```

For a CPU architectural case:

```bat
xvlog -i contracts -i rtl/Santhosh -i sim -f scripts/rtl_files.txt sim/tb_cpu.v
xelab tb_cpu -debug typical -s manual_cpu
xsim manual_cpu -testplusarg PROG=hazards -testplusarg WAIT=3 -tclbatch scripts/xsim_run.tcl -log reports/manual_cpu.log
```

For other benches, substitute tb_muldiv, tb_filter, tb_neighbors, tb_fabric or
tb_board or tb_soc_fault (with -testplusarg CASE=fetch or CASE=data). Only the board bench needs the UNISIM primitives. Do not add the
portable MMCME2_BASE/BUFG definitions in Vivado: that would shadow vendor models.
The automated run_xsim script is recommended because it also checks the summary
and returns an error if a run fails. A bare simulator process finishing does not
by itself establish a pass; inspect its final Failed count.

## Waveforms

All testbenches include conditional $dumpfile/$dumpvars, enabled by +VCD.
Verilator command:

```sh
python3 scripts/run_tests.py fabric --vcd
```

This creates tb_fabric.vcd; GTKWave can open it. Dumps are disabled in the default
run so the long serial test does not produce an enormous waveform file.

For Vivado waveforms, first compile/elaborate the desired bench as above, then:

```bat
xsim manual_system -gui
```

In the simulator Tcl Console:

```tcl
log_wave -r /tb_system/dut/*
add_wave /tb_system/clk
add_wave /tb_system/rst_n
add_wave /tb_system/dut/cpu_halted
add_wave /tb_system/dut/cpu_fault_code
add_wave /tb_system/dut/cpu_fault_pc
run 100 us
```

Then select more signals through Scope/Objects as needed. The complete C startup
requires about 1,250,336 clock cycles in the executed build (roughly 50 ms of
simulated 25 MHz time); 1000 ns is far too short. Run all to finish the test.

| Failure | Inspect |
|---|---|
| CPU halted/fault | cpu_fault_code, cpu_fault_pc, CPU pipeline valid/PC fields, retired trace |
| Load/store value | dbus_req/we/addr/be/wdata, dbus_ready/err, response_from and registered slave rdata |
| Incorrect filter pixel | cfg_mode/shift/threshold/coeff, tap_valid/index/pixel/last, res_valid/pixel, output write address/data |
| Border/order error | controller row/col/state, neighbor address, out_px_addr and write count |
| CPU buffer access hangs | acc_busy, image lock, s_req/s_ready and controller progress |
| Configuration error | STATUS.ERROR, START while busy, coefficient sign extension and full-word MMIO strobes |
| UART mismatch | rx_meta/rx_sync, RX/TX state, CLKS_PER_BIT=217, FIFO count/full/empty and sticky errors |
| Firmware fetches zeros on board | imem.mem staging/readmemh warnings, CPU fault PC zero, synthesis pre-hook log |

A failure prints `FAIL: name (got ..., expected ...)`. Locate the first failing
line in that run's log. CPU logs are named with program and wait setting. Fabric
and system labels include frame/pixel numbers. Preserve the first failure and
nearby context; later mismatches can be consequences of the first one.

## Golden data provenance

- M, post-processing, window and neighbor expected values are reused from the
  supplied independent reference vectors, reserialized as one hex word per line.
- CPU instruction programs are unchanged. Their architecture traces and final
  memories are reused and independently re-executed through reference/rv32im_iss.py.
- Stored, noise and edge input images and the 15 supplied filter outputs are
  reused from Srinivas's ZIP. Decimal values were formatted as hex without any
  numeric change. Both scalar and image native-C files use hex too.
- Two additional custom frame goldens use the signed kernel
  [-1,2,-1;2,5,2;-1,2,-1], arithmetic shift 3 and clamping, computed with Python
  integers and an independent two-dimensional convolution. Borders are copied.
- Protocol tags/control values are the shared documented constants, serialized
  in little-endian byte order where the protocol calls for bytes.
- No golden is captured from the RTL being tested. scripts/verify_goldens.py
  independently reproduces arithmetic, frame and CPU expected values.

Each pixel golden is 4096 lines. Each firmware instruction/data memory is 8192
32-bit words. firmware/stored_image.mem is 1024 packed little-endian words;
sim/golden/stored_in.mem is 4096 individual bytes. Do not interchange them.
The .json/.tsv/cases files are input/length metadata, not numerical golden outputs.

## Limits

Verilator is a primarily two-state simulator. XSim is needed to check the final
four-state execution and actual UNISIM clock models. No routed delay simulation,
metastability model or physical timing result is inferred from these functional
runs. Retained owner width warnings are included in compile logs; changes were
not made merely to silence them. They are integer-index/byte-index sizing
warnings; no latch or combinational-loop warning appears in the executed logs.

The prepare_golden.py helper is the original-archive formatting step and requires
the five supplied packages under ../originals. Normal testing needs only this
ZIP. verify_goldens.py reproduces expected values using the delivered reference
models and inputs, with no sibling package or previous project required.
