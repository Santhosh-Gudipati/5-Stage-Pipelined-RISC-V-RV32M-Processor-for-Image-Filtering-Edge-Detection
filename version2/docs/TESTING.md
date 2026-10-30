# Reproduce the verification

Install native GCC/G++, make, Python, Pillow, `verilator==5.38.0` and
`ziglang==0.13.0`. The delivered firmware is already rebuilt.

```sh
python3 scripts/build_firmware.py --zig
python3 scripts/run_all.py
```

The default runner covers all original suites plus RGB fabric and RGB full
system. Every run must have a nonzero check count, zero failures and successful
process exit. Missing/truncated golden files fail preflight. Logs and measured
cycles are written under reports/executed. `run_all.py` also runs the native C,
host framing/display, independent golden reproduction, RGB C/oracle and contract
checks, then the source/clock audit.

Useful subsets:

```sh
python3 scripts/run_tests.py rgb_fabric
python3 scripts/run_tests.py rgb_system
python3 scripts/test_rgb_software.py
python3 host/tests/run_host_tests.py
python3 contracts/check_contract.py
```

`tb_rgb_fabric` uses actual memories, bus decode, registers, controller and MAC.
Its 16 cases include channel isolation, identity, Gaussian constants, sharpening
saturation/shift, signed/extreme custom coefficients, shift 31, luminance Sobel
and thresholds 0/128/2040. It checks retained original data, all plane endpoints,
byte enables, unmapped gaps, FORMAT validation/locking, rejected START while
BUSY, real bus stalls, reset during luminance generation and a later channel,
output addresses, full BUSY cycles and final-write/DONE semantics.

`tb_rgb_system` executes the production firmware on the actual CPU RTL. It sends
one 12288-byte upload through UART RTL, then runs Gaussian, sharpen, luminance
Sobel, signed custom and identity commands without uploading again. It checks
both complete returned outputs against independent goldens and then runs a
legacy grayscale command. Its default divider is the real board value **217**.
No accelerated divider was used for the published board-rate integration result.
The initial default parameter can be overridden for a separate diagnostic test;
that must be labelled accelerated and not replace board-rate results.

Python endpoint mocks are only used by host tests and are explicitly labelled
placeholders. Native C platform mocks only test software/driver/protocol logic;
they are separate from real CPU-on-RTL integration.

The initial Verilator 5.48 wheel produced instrumentation-dependent arithmetic
results on this design. Its trial was rejected as verification evidence. The
published regression uses the pinned 5.38 wheel with diagnostic probes removed.
Vivado/XSim is still required as target-tool verification; no simulator trial
establishes synthesis, timing closure or physical FPGA operation.

In Vivado:

```tcl
set selected_tests {rgb_fabric rgb_system}
source {C:/FPGA/RV32IM_Image_System_RGB/scripts/run_xsim.tcl}
unset selected_tests
```

Omit selected_tests to run every suite. The canonical script includes the
Windows response-file launcher and real UNISIM/glbl handling for board tests.
