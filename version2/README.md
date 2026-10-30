# RV32IM Image System — FPGA-resident RGB extension

Target: **Nexys A7-100T / xc7a100tcsg324-1**. Top: `rtl/top.v`.
100 MHz oscillator → 25 MHz system clock. UART: 115200 8N1, divider 217.

This is a separate RGB-capable version of the supplied integrated project.
The complete 64×64 RGB image lives on the FPGA. One upload stores all channels;
one run command makes the actual RISC-V CPU calculate the software result and
starts the accelerator once for the complete RGB hardware result. Python only
loads, resizes, packs, transfers, checks and displays images. It does not filter.

Gaussian/sharpen/custom process R, G and B independently. RGB Sobel uses the
specified integer luminance on the FPGA and returns a replicated edge mask;
all filters preserve the original border pixels. Existing grayscale commands
and reply formats are retained in the new firmware. The old ELF is incompatible
with the relocated image regions and must not be used with this RTL.

## Windows / Vivado

This ZIP includes the XSim time-zero watchdog correction. For an older extracted copy, `scripts/fix_xsim_timeouts.tcl` patches the two system-test timeouts; see `docs/XSIM_WATCHDOG_FIX.md`.

Extract the ZIP into `C:/FPGA`, so `C:/FPGA/RV32IM_Image_System_RGB/rtl/top.v` exists. Avoid an extra nested folder. Close any old Vivado project, then use its Tcl Console:

```tcl
source {C:/FPGA/RV32IM_Image_System_RGB/scripts/run_xsim.tcl}
source {C:/FPGA/RV32IM_Image_System_RGB/scripts/build_fpga.tcl}
```

Read the generated routed timing, CDC, DRC and utilization reports. After the
build reports BITSTREAM READY, program the connected board:

```tcl
source {C:/FPGA/RV32IM_Image_System_RGB/scripts/program.tcl}
```

The source package includes rebuilt `firmware.elf`, `imem.mem`, `dmem.mem` and
the expanded `stored_image.mem`; no compiler is required just to build in Vivado.
Vivado/XSim, synthesis, routed timing, bitstream generation and physical-board
operation have **not** been run in this environment. See `reports/RESULTS.md`
for actual portable verification results, never a physical-board claim.

## Laptop commands (PowerShell or Command Prompt)

```bat
python -m pip install pyserial pillow
python host/g18_host.py --port COM5 ping
python host/g18_host.py --port COM5 tests
python host/g18_host.py --port COM5 run --image examples/rgb_input.png --color rgb --mode all --show --out results_rgb
python host/g18_host.py --port COM5 run --image examples/rgb_input.png --color rgb --mode custom --shift 0 --coeffs "0,0,0,0,1,0,0,0,0" --show --out results_identity
python host/g18_host.py --port COM5 run --image examples/rgb_input.png --mode all --show --out results_gray
```

Replace COM5 with your board's port. The default is grayscale. RGB `--mode all`
runs Gaussian, sharpen and Sobel after **one** RGB upload. Custom mode is explicit.
Inspect both FPGA and laptop mismatch counts; all should be zero.
Images are saved as PNG and PPM for RGB, and PNG/PGM for grayscale.
`results.json` records cycles and observed serial/download/command timing.

`--simulate` is a labelled protocol placeholder that inverts images. It is for
host framing/display tests and is never evidence of filtering or FPGA operation.

## Linux/WSL verification / firmware rebuild

```sh
python3 -m pip install verilator==5.38.0 ziglang==0.13.0 pillow
python3 scripts/build_firmware.py --zig
python3 scripts/run_all.py
```

Alternatively use `python3 scripts/build_firmware.py` with an installed RV32IM
bare-metal GCC. The test environment also needs native GCC/G++, make and Python.
The full RGB C-on-CPU test uses the actual 217-clock UART divider, so it performs
millions of clocks and can take several minutes. Let it finish.

Details:
- `contracts/G18_INTERFACE_CONTRACT.md`: v2 memory map, registers and protocol.
- `docs/RGB_IMPLEMENTATION.md`: controller, luminance and resource accounting.
- `docs/TESTING.md`: executed test scope and reproducible commands.
- `docs/TIMING_AND_BOARD.md`: remaining target/board checks.
- `docs/CHANGED_FILES.md`: changes from the supplied archive.
- `docs/legacy_v1/`: historical integration documentation, not the v2 contract.
