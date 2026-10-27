# FPGA Image Filtering and Edge Detection using an RV32IM Five-Stage Processor

Target: Nexys A7-100T, **xc7a100tcsg324-1**. Submission top: **rtl/top.v**.
The board oscillator is **100 MHz**. The supplied MMCM makes **25 MHz** for
all processor/peripheral logic. The system is not 1 MHz. UART is 115200 8N1,
using 217 system clocks per bit.

This project integrates the FIVE ZIPs supplied with the integration request.
It does not use the earlier SystemVerilog packages or the separate LED board
smoke-test project. All synthesizable HDL and testbenches are Verilog-2005.

**Executed here: 65 verification runs passed, zero failed.** That includes 62 HDL
runs, the native C regression, 21 host tests in one regression, and independent
golden reproduction. The HDL runs contain 1,167,870 individual checks. The real
C firmware executes on the real CPU RTL in the complete-system simulation.

**Not run here:** Vivado/XSim, target synthesis/implementation, physical timing
closure, bitstream generation, or physical FPGA operation. Vivado is unavailable
in this environment. Run the supplied Vivado commands before programming.
No bitstream or physical-board PASS is fabricated.

## 1. How the contributions connect

```mermaid
flowchart TD
    T["top: 100 MHz to 25 MHz and reset"] --> C["Santhosh: five-stage RV32IM and MUL/DIV"]
    C --> B["Srinivas: registered-response interconnect"]
    B --> M["Gowtham: data and image BRAMs"]
    B --> R["Srinivas: registers and counters"]
    R --> F["Gowtham controller and Abhishek filter datapath"]
    M <--> F
    B --> U["Nachekketh: UART and laptop utility"]
```

The new g18_soc and g18_fabric modules only connect owned modules. Filter
mathematics, controller logic and register logic remain separate files.

| Owner | Contribution retained |
|---|---|
| Gudipati Santhosh | CPU pipeline, decode, hazards, forwarding, MUL/DIV and faults |
| Themballi Abhishek | Kernel ROM, signed MACs, post-processing and filter datapath |
| Thotakura Gowtham Vijay Kasyap | BRAMs, neighbor addresses and frame controller |
| Tadi Lakshmi Sai Srinivas | Interconnect, accelerator registers, counters, scratch and C firmware |
| Ambati N Nachekketh | UART, reset/MMCM/LED board support, XDC and laptop utility |

26 owned RTL files are byte-identical to the attachments. The only owned RTL
edit adds memory-file parameters to nexys_a7_top and forwards them. No existing
module or port is renamed. No existing CPU/filter/controller algorithm is edited.
See docs/CHANGELOG.md, docs/UNCHANGED_FILES.md and the exact patch files.

## 2. Folder structure

| Path | Contents |
|---|---|
| rtl/top.v | Single FPGA submission top |
| rtl/g18_soc.v | Actual CPU and instruction memory connection |
| rtl/g18_fabric.v | Actual mapped peripherals and accelerator connections |
| rtl/Santhosh, Abhishek, Gowtham, Srinivas, Nachekketh | Owned Verilog source |
| contracts | Identical shared G18-IF v1.0 specification and constants |
| firmware | Unchanged production C, reset assembly, linker script, compiled ELF and memory images |
| host | Original laptop upload/display utility and its tests |
| sim/tb_*.v, sim/check.vh | New common-checker readmemh regressions |
| sim/golden | Hex input/expected files, one value per line |
| sim/models | Portable clock primitives for Verilator only |
| reference | Supplied independent ISA and mathematical oracles |
| scripts | XSim, project creation, FPGA build, programming and portable checks |
| constraints | Original Nexys A7 pin and clock constraints |
| reports | Actual executed results and tool/clock/provenance reports |
| docs | Changes, full changed/new source listing, assumptions and detailed guides |

No model or blackbox for a fake SoC is used. The portable MMCM/BUFG models are
excluded from synthesis; XSim uses AMD UNISIM primitives.

## 3. First run in Vivado on Windows

1. Extract this ZIP **into C:/FPGA**. Check that this exact file exists:
   `C:/FPGA/RV32IM_Image_System/rtl/top.v`. Avoid an extra nested ZIP-name folder.
2. Open Vivado. Close any old project through File > Close Project.
3. In Vivado's Tcl Console, enter:

```tcl
source {C:/FPGA/RV32IM_Image_System/scripts/run_xsim.tcl}
```

This compiles and runs all 62 HDL cases using xvlog, xelab and xsim. It uses
Verilog mode, never xvlog --sv. Tests run from the project root so all readmemh
paths resolve. Detailed logs go in reports/xsim. The full C/serial test needs
about 1.2 seconds of simulated time and can take several minutes in XSim.
Do not stop it at Vivado's usual 1000 ns default.

Expected final lines, only after every test succeeds:

```text
PASS: system ... (53517/53517 checks)
PASS: board ... (5/5 checks)
Total tests: 62, Passed: 62, Failed: 0
Individual checks: 1167870
```

If XILINX_VIVADO is unset, set it to YOUR actual installation first. For the
installation shown in your screenshots:

```tcl
set ::env(XILINX_VIVADO) {C:/AMDDesignTools/2025.2/Vivado}
```

To run one test first:

```tcl
set selected_tests {fabric}
source {C:/FPGA/RV32IM_Image_System/scripts/run_xsim.tcl}
unset selected_tests
```

Options are muldiv, filter, cpu, neighbors, fabric, system, board and soc_fault. Selecting
cpu runs all 27 architectural programs with 0 and 3 wait clocks (54 runs).
The test script throws an error for a missing summary, mismatch, compile error
or nonzero failed count. In batch mode this produces a nonzero exit status.

From a **Vivado Command Prompt**, the equivalent command is:

```bat
cd /d C:\FPGA\RV32IM_Image_System
vivado -mode batch -source scripts/run_xsim.tcl
```

See docs/TESTING.md for individual xvlog/xelab/xsim commands and waveforms.

## 4. Build and program the board

After simulation passes, in Vivado's Tcl Console:

```tcl
source {C:/FPGA/RV32IM_Image_System/scripts/build_fpga.tcl}
```

This creates/opens build/vivado/RV32IM_Image_System.xpr, selects xc7a100tcsg324-1,
adds ONLY real RTL to design sources, stages real firmware initializers with a
synthesis pre-hook, runs synthesis and routed implementation, and writes timing,
utilization, DRC and CDC reports. It checks setup/hold slack, pulse-width timing
through the timing summary, DRC errors, missing clocks and unconstrained internal
endpoints. It stops before requesting a bitstream if those gates fail.

Read docs/TIMING_AND_BOARD.md and review reports/vivado. Do not merely check
that synthesis succeeded. No constraints need changing to 1 MHz.

When the script prints BITSTREAM READY and the reports are acceptable:

```tcl
source {C:/FPGA/RV32IM_Image_System/scripts/program.tcl}
```

Connect through the board's PROG/UART USB port, with board power enabled. The
script selects exactly one connected xc7a100t and loads top.bit through JTAG.
It replaces the volatile configuration. It does not program configuration flash.

| LED | Expected meaning |
|---|---|
| LD0 | Accelerator BUSY; brief pulses during hardware filtering |
| LD1 | Sticky accelerator DONE |
| LD2 | C firmware ready after startup checks; expected ON |
| LD3 | UART receive overflow; expected OFF |
| LD7:LD4 | CPU fault code; expected all OFF |
| LD8 | CPU halted; expected OFF |
| LD13:LD9 | Reserved zero |
| LD14 | MMCM locked and reset released; expected ON |
| LD15 | Heartbeat, about 1.49 Hz |

Firmware-ready means startup completed; it is not an unconditional PASS flag.
Use the T command below and require all error/mismatch fields to be zero.
CPU_RESETN is the dedicated active-low CPU reset button (C12), not BTNC.
It reruns startup while preserving image/data BRAM contents. Reprogram after a
power cycle because the supplied workflow does not write flash.

## 5. Laptop image demonstration

In Windows PowerShell/Command Prompt (not Vivado Tcl):

```bat
cd /d C:\FPGA\RV32IM_Image_System
python -m pip install pyserial pillow
python host/g18_host.py --port COM5 ping
python host/g18_host.py --port COM5 tests
python host/g18_host.py --port COM5 run --image C:/images/test.png --mode all --show
```

Replace COM5 with the board's serial COM port from Device Manager. In PowerShell,
use `cd C:\FPGA\RV32IM_Image_System` instead of `cd /d ...`.

After a fresh bitstream, the tests command should report dot=-132, mean=123,
M error mask=0, and Gaussian/sharpen/Sobel mismatch counts=0. After a CPU reset,
mean reflects whichever image is currently retained in the input BRAM.

For a signed custom kernel:

```bat
python host/g18_host.py --port COM5 run --image C:/images/test.png --mode custom --shift 3 --coeffs "-1,2,-1,2,5,2,-1,2,-1" --show
```

The utility converts the input to 64x64 grayscale, uploads it, displays returned
software/hardware images and saves images plus results.json. Require both the
FPGA-reported and laptop-counted mismatches to be zero. The supplied --simulate
option is a host mock returning placeholders; use --port for real demonstration.

## 6. Firmware build and other reproducible checks

Actual compiler here: Zig 0.13.0's Clang targeting RV32IM, not GCC. The real ELF
contains 3672 text bytes, starts at zero and includes all eight M encodings.
The actual command and ELF checksum are in reports/firmware_provenance.json.
See docs/FIRMWARE.md for exact Clang and equivalent GCC commands.

On Linux/WSL with the RISC-V bare-metal compiler installed:

```sh
python3 scripts/build_firmware.py
```

This rebuilds firmware/firmware.elf, imem.mem and dmem.mem. Run the regressions
again after changing firmware, then reset/rebuild the Vivado synthesis run so
BRAM initialization updates. The supplied ELF and memory files are sufficient
to simulate/build without installing a cross-compiler.

Optional portable checks, matching the environment used here:

```sh
python3 -m pip install verilator==5.48.0 ziglang==0.13.0
python3 scripts/run_all.py
```

This additionally needs native GCC/G++, make and Python. Verilator's wheel reports
a development binary; exact banners are retained in reports. A complete success
prints `Total tests: 65, Passed: 65, Failed: 0`. The extra three runs are native C,
host utility and golden reproduction. The 21 host test cases and 190 native C
checks are identified in their own logs, not counted as extra HDL runs.

To check only the extra software/reference runs in WSL:

```sh
python3 scripts/native_tests.py
python3 host/tests/run_host_tests.py
python3 scripts/verify_goldens.py
```

## 7. Actual results and limits

The complete C-on-CPU simulation processed three startup modes against stored
image goldens, then uploaded a different supplied noise image over the real UART,
set a signed kernel, and compared all 8192 returned software/hardware bytes with
the independent custom golden. This tests real integration, not mock peripherals.

Measured in that simulation for the custom noise case:

| Interval | System clocks |
|---|---:|
| Software filter | 357319 |
| Accelerator body | 46632 |
| Accelerator path including configuration/start/polling | 46695 |
| Output mismatches | 0 |

The cycle ratio is about 7.65x for this one case, excluding UART upload/download
and comparison time. It is not a physical-board measurement, a universal filter
speedup or a promise of Vivado timing closure.

Read docs/ASSUMPTIONS.md for the legacy CPU-test 64 KiB memory distinction,
configuration/error rules and remaining physical verification. Tests provide
bounded evidence, not a proof that every possible input or timing fault is covered.
