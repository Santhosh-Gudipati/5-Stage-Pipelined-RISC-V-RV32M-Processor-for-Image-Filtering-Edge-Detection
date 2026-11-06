# Integrated 256×256 RV32IM streaming image system

Top `rtl/top.v`, Nexys A7-100T (`xc7a100tcsg324-1`), 100 MHz board oscillator,
25 MHz system clock, UART divider 217. All production RTL and HDL benches are
Verilog-2005. The CPU executes C firmware plus its existing assembly startup.

Use this directory for every command below. Do not flatten `standalone/` into it:
fixture generation retains a legacy source image there. The image addresses stay
`0x20000` input, `0x30000` hardware output, `0x40000` software output, each 64 KiB;
IMEM/DMEM stay 32 KiB each. Gaussian, sharpen, L1 Sobel and signed custom arithmetic
are bit-identical to the upload. See [architecture](docs/STREAMING_ARCHITECTURE.md)
and [driver](docs/ASYNC_DRIVER.md).

## Portable verification and firmware rebuild

Linux/WSL needs Python 3, GCC/G++, make and Python tkinter (for headless Tcl tests).
On Debian/Ubuntu the OS packages are `build-essential python3-tk`. Install Python
dependencies in your environment, then:

```sh
python3 -m pip install verilator==5.48.0 ziglang==0.13.0 pillow
python3 scripts/build_firmware.py --zig
python3 scripts/build_firmware.py --zig --example async
python3 scripts/run_all.py
```

The archive already supplies both compiled firmware sets; rebuilding is required
when changing C/headers. With a RISC-V GCC toolchain, omit `--zig` on both build
commands (`RISCV_GCC` can select the executable). Firmware targets RV32IM/ILP32.
The builder checks supported instruction encodings and writes matching ELF,
IMEM, DMEM and simulation-only timing-symbol files. Production firmware is
4,928 text bytes; the separate async example is 1,948. The linker enforces the
existing memory bounds and reserves at least 4 KiB for the stack.

`run_all.py` executes HDL, native C, host, independent golden, Tcl-path and
documentation checks, then verifies preserved sources, clock/pins, and both ELF
initialization sets. Current logs live in `reports/streaming/` and
`reports/executed/`; [TESTING.md](docs/TESTING.md) explains the coverage.

For targeted checks:

```sh
python3 scripts/run_tests.py filter window stream fabric async
python3 scripts/native_tests.py
python3 scripts/test_vivado_paths.py
python3 host/tests/run_host_tests.py
python3 scripts/check_upgrade.py
```

Independent retained image fixtures can be regenerated with
`python3 scripts/generate_frames.py`, then checked using
`python3 scripts/verify_goldens.py`. Arithmetic goldens are unchanged; only the
frame timing expectation changes to 65,802. The new full-frame HDL stress bench
also calculates its own direct integer convolution reference.

## Vivado Tcl — create, simulate, build, program

Extract the full project. Adjust this directory to where you extracted it;
the braces preserve the space in `Santhosh Gudipati`. Run in **Vivado Tcl Console**:

```tcl
if {[llength [get_projects -quiet]] > 0} {close_project}
cd {C:/Users/Santhosh Gudipati/Downloads/RV32IM_Image_System_256x256_Streaming/RV32IM_Image_System_Integrated/integrated}
source ./scripts/project.tcl
unset -nocomplain selected_tests
source ./scripts/run_xsim_fixed.tcl
```

Require **65/65 HDL configurations passing**. The complete serial simulation
runs for approximately 18 seconds of simulated board time and may take several
minutes of wall time. `run 1000 ns` in the GUI does not run this test to completion.
For a quicker selection, use `set selected_tests {filter window stream fabric async}`
before sourcing the launcher; unset it before the full regression.

If `XILINX_VIVADO` is unset, set it to your actual installation directory first,
for example `set env(XILINX_VIVADO) {C:/AMDDesignTools/2025.2/Vivado}` **only if
that is your installation**. The response-file launcher handles Windows batch
arguments. `project.tcl` uses proper Tcl lists for file arguments, adds missing
sources to a partially created project, and reapplies top/include/memory settings.
Do not paste an unquoted space-containing absolute filename into `source`.

After simulation passes, rebuild all implementation runs (including old projects):

```tcl
reset_run impl_1
reset_run synth_1
source ./scripts/build_fpga.tcl
```

Require `BITSTREAM READY`, routed setup/hold/pulse-width checks passing, acceptable
DRC/CDC reports and no unexplained unconstrained functional paths. Inspect inferred
line RAM, DSP/LUT/FF/BRAM usage; no resource or routed-frequency result is claimed
here. Old uploaded `reports/vivado/` files describe the baseline, not this design.

Connect and power the Nexys A7 through its PROG/UART USB connection, then:

```tcl
source ./scripts/program.tcl
```

Programming is volatile JTAG configuration. The script programs the first device
on the connected target; use a setup with the intended board attached. It does
not write configuration flash. Wait for LD2 ready; LD14 should be high, LD15 should
blink, and CPU fault/overflow indicators should remain clear.

## Windows CMD — upload and save output images

Run in **Command Prompt**, not the Vivado Tcl console:

```bat
cd /d "C:\Users\Santhosh Gudipati\Downloads\RV32IM_Image_System_256x256_Streaming\RV32IM_Image_System_Integrated\integrated"
python -m pip install pyserial pillow
python -m serial.tools.list_ports -v
set "PORT=COM5"
set "IMAGE=C:\images\test.png"
python host\g18_host.py --port %PORT% --timeout 60 ping
python host\g18_host.py --port %PORT% --timeout 60 tests
python host\g18_host.py --port %PORT% --timeout 60 run --image "%IMAGE%" --mode all --out output_streaming --show
start "" "%CD%\output_streaming"
```

Replace COM5 and the image path with your actual values. Close other applications
holding that COM port. `--mode all` produces Gaussian, sharpen and Sobel outputs.
Run custom separately, for example:

```bat
python host\g18_host.py --port %PORT% --timeout 60 run --image "%IMAGE%" --mode custom --shift 3 --coeffs "-1,2,-1,2,5,2,-1,2,-1" --out output_custom --show
start "" "%CD%\output_custom"
```

Each folder contains `input.png`, `input.pgm`, `results.json`, and
`<mode>_software`, `<mode>_accelerator`, `<mode>_comparison` images in PNG/PGM.
Require both FPGA-reported and host-computed mismatch counts to be zero for
all **65,536 pixels**. Ordinary images are converted to 256×256 grayscale; raw
inputs must contain exactly 65,536 bytes. The default timeout is 30 seconds;
the examples use 60. `--simulate` uses an inverted-image placeholder for host
testing; it does not execute the filter or measure FPGA performance.

Fresh-bitstream startup expects dot = -132 (raw u32 4294967164), mean = 123,
M error mask = 0 and three zero filter mismatches. A button reset preserves
uploaded image RAM, so the mean can subsequently differ. UART stays 115200 8N1.

## Evidence and limitations

[PERFORMANCE.md](docs/PERFORMANCE.md) separates accelerator, software, driver
checking/waiting and serial measurements. Async functions allow independent
CPU work but the production UART benchmark still uses the blocking wrapper.
Timeout is now a cycle budget: see [ASYNC_DRIVER.md](docs/ASYNC_DRIVER.md) for
recovery and ownership rules. There are no interrupts or DMA.

Imported results, prior upgrade reports and standalone reports are historical.
New RTL simulation does not establish routed timing, DSP/BRAM utilization,
bitstream generation or physical-board correctness. See
[TIMING_AND_BOARD.md](docs/TIMING_AND_BOARD.md) before programming.

Exact changes and staged commit groups are in [CHANGED_FILES.md](docs/CHANGED_FILES.md).
