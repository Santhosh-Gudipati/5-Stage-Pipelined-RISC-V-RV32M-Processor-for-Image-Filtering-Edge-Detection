# Tools executed for the streaming delivery

- Python 3.12.14.
- Verilator Python distribution 5.48.0; runtime banner 5.49,
  version string `rev vUNKNOWN-built20260516-4e853d8`.
- Zig 0.13.0 Clang, RV32IM/ILP32 production and async-example firmware.
- GCC/G++ Ubuntu 13.3.0-6ubuntu2~24.04 for native tests and simulator C++.
- Headless Tcl 9.0.4 via Python tkinter, with mocked Vivado commands.

The portable launcher disables compiler-specific precompiled-header inclusion
for GCC portability. A preliminary build's truncated PCH failure is retained in
`streaming/preliminary_gcc_pch_failure.log`; it was a host build failure, not an
RTL test pass. The complete suite was rerun with the corrected launcher.

Vivado, XSim and both RISC-V GCC executable variants are absent. No synthesis,
routing, utilization, bitstream, physical FPGA or alternative GCC firmware
execution is claimed. Current scripts remain available for the user's Vivado.
