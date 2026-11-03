# Integrated RV32IM image system — 256x256, one-cycle MUL

Production top: `rtl/top.v`; target: Nexys A7-100T (`xc7a100tcsg324-1`).
Board input clock 100 MHz, system clock 25 MHz, UART divider 217 (115200 8N1).
All production HDL and integrated benches remain Verilog-2005 compatible.

Read [UPGRADE_GUIDE.md](docs/UPGRADE_GUIDE.md) for the before/after design,
changed files, memory map and two suggested Git commits. Read
[TESTING.md](docs/TESTING.md) for test scope and exact commands.

## Directory and command conventions

Extract the complete ZIP. From its `RV32IM_Image_System_Integrated` folder,
**enter `integrated/` before running the commands below**. Do not flatten
`standalone/` into `integrated/`; some fixture generators use the retained
standalone input data.

```sh
cd RV32IM_Image_System_Integrated/integrated
```

On Windows, the example full path is
`C:/FPGA/RV32IM_Image_System_Integrated/integrated`.

## Run the full portable regression (Linux or WSL)

Python 3, GCC/G++, make and the pinned Verilator wheel are required. Pillow
allows the optional PNG test to run. The supplied ELF and memory images are
already rebuilt for the new platform.

```sh
python3 -m pip install verilator==5.48.0 pillow
python3 scripts/run_all.py
```

This runs 62 HDL configurations (including the 54 CPU program/wait-state runs),
plus native C, host and independent reference regressions. Source/clock and
upgrade-consistency audits also run. Detailed logs are retained under `reports/`.
An error, timeout, missing summary or mismatch makes the command fail.

For a quicker targeted check:

```sh
python3 scripts/run_tests.py muldiv filter neighbors fabric
python3 scripts/native_tests.py
python3 host/tests/run_host_tests.py
python3 scripts/check_upgrade.py
```

The complete `system` test simulates real serial transfers of a 65,536-byte upload
and 131,072-byte result, at the original UART rate. It may take several minutes.
The other tests do not replace it. Successful checks are quiet; failures and
summaries always print. The testbench `+VERBOSE` option restores individual PASS lines.

## Rebuild firmware and data

For the same compiler version used for the supplied build:

```sh
python3 -m pip install ziglang==0.13.0
python3 scripts/build_firmware.py --zig
```

Or, with `riscv64-unknown-elf-gcc` / `riscv32-unknown-elf-gcc` installed:

```sh
python3 scripts/build_firmware.py
```

Both target RV32IM with ILP32, no compressed/custom instructions. IMEM and DMEM
remain 32 KiB each; the image arrays live in separately mapped image BRAM.
The linker, C filter algorithms and driver are unchanged. Compilation must
regenerate **all three** `firmware.elf`, `imem.mem`, `dmem.mem` files.

To regenerate the reproducible 256x256 image fixtures and stored image:

```sh
python3 scripts/generate_frames.py
python3 scripts/verify_goldens.py
python3 scripts/check_upgrade.py
```

The supplied CPU/window vectors remain intact. The generator reads the retained
64x64 source image in `../standalone/Srinivas/` and generates independent
256x256 noise/edge cases using a fixed seed and documented formulas.

## Vivado simulation and board build (Windows)

In the Vivado Tcl Console, close other projects and run the existing Windows
response-file launcher (it also supplies `glbl` for the real UNISIM primitives):

```tcl
source {C:/FPGA/RV32IM_Image_System_Integrated/integrated/scripts/run_xsim_fixed.tcl}
```

To select only a few HDL benches:

```tcl
set selected_tests {muldiv neighbors fabric}
source {C:/FPGA/RV32IM_Image_System_Integrated/integrated/scripts/run_xsim_fixed.tcl}
unset selected_tests
```

Use your actual Vivado installation if `XILINX_VIVADO` is unset. Let simulations
run to completion; the full serial test spans about 18+ seconds of simulated
board time, far beyond Vivado's initial 1000 ns GUI duration.

After tests pass, build from a clean extracted folder:

```tcl
source {C:/FPGA/RV32IM_Image_System_Integrated/integrated/scripts/build_fpga.tcl}
```

If reusing an existing Vivado project, reset its synthesis/implementation runs
first so new RTL and memory initializers are rebuilt. The script produces
fresh utilization, setup/hold, pulse-width, DRC and clock reports and refuses
a bitstream when its timing/DRC gates fail. Inspect CDC and unconstrained-path
reports too. The faster MUL is a longer combinational path and the image BRAM
is larger; historical 64x64 timing/resource reports do not validate this build.

Only after the script prints `BITSTREAM READY` and reports are acceptable:

```tcl
source {C:/FPGA/RV32IM_Image_System_Integrated/integrated/scripts/program.tcl}
```

This programs volatile FPGA configuration through JTAG. Reprogram after a power
cycle. The supplied workflow does not program configuration flash.

## Host demonstration

In Windows Command Prompt or PowerShell, from `integrated/`:

```sh
python -m pip install pyserial pillow
python host/g18_host.py --port COM5 ping
python host/g18_host.py --port COM5 tests
python host/g18_host.py --port COM5 run --image C:/images/test.png --mode all --show
python host/g18_host.py --port COM5 run --image C:/images/test.png --mode custom --shift 3 --coeffs "-1,2,-1,2,5,2,-1,2,-1" --show
```

Replace COM5 with your board's actual port. Inputs are converted to 256x256
8-bit grayscale. Raw files must contain exactly 65,536 bytes. The host saves
PGM/PNG images and `results.json`; require both reported and local mismatch
counts to be zero. `--simulate` is only a host test model returning inverted
images and placeholder timing, not a real filter demonstration.

The default per-read/write timeout is now 30 seconds. At 115200 8N1, one image
takes about 5.69 seconds to transfer and both returned images about 11.38 seconds,
excluding headers, software work and polling gaps. `--timeout` can override it.

After a fresh bitstream, the startup test expects dot=-132, mean=123, M error
mask=0 and three zero mismatch counts. A CPU reset preserves image memory, so
the mean then reflects the last uploaded image. LD2 indicates firmware ready,
LD3 RX overflow (normally off), LD7:4 CPU fault (normally zero), LD8 CPU halted
(normally off), LD14 clock/reset ready, LD15 heartbeat. LD0 is accelerator BUSY;
LD1 is sticky DONE. The clock, reset pins and LED mapping are unchanged.

## Documentation and evidence

- `contracts/G18_INTERFACE_CONTRACT.md`: current integrated v1.1 interfaces.
- `docs/UPGRADE_GUIDE.md`: explanation, scope, changed-file groups and Git steps.
- `docs/CHANGED_FILES.md`: exact changed/new file manifest for this delivery.
- `docs/TESTING.md`: current coverage and commands.
- `docs/upgrade_preserved_sources.json`: hashes of 33 unchanged source files and divider logic.
- `reports/upgrade/`: this upgrade's comparison, consistency and validation records.
- `reports/executed/`: current portable HDL logs.

Older contribution documents, generated full-code listings, old Vivado/XSim
reports and `results/` are retained as historical 64x64 material. They do not
override the current contract or prove timing closure for the new hardware.
