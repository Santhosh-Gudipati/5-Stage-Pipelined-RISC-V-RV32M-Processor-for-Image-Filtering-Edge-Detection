# Changed implementation files

Compared with the supplied integrated ZIP. Original archive is preserved.

| File | Change | Purpose |
|---|---|---|
| `contracts/G18_INTERFACE_CONTRACT.md` | Modified | Shared RGB interface definitions and consistency checks. |
| `contracts/SHA256SUMS` | New | Shared RGB interface definitions and consistency checks. |
| `contracts/check_contract.py` | Modified | Shared RGB interface definitions and consistency checks. |
| `contracts/g18_contract.h` | Modified | Shared RGB interface definitions and consistency checks. |
| `contracts/g18_contract.py` | Modified | Shared RGB interface definitions and consistency checks. |
| `contracts/g18_contract.vh` | Modified | Shared RGB interface definitions and consistency checks. |
| `firmware/include/accel_driver.h` | Modified | Updated build/regression wiring or declarations for the RGB extension. |
| `firmware/include/measure.h` | Modified | Updated build/regression wiring or declarations for the RGB extension. |
| `firmware/include/platform.h` | Modified | Updated build/regression wiring or declarations for the RGB extension. |
| `firmware/include/workloads.h` | Modified | Updated build/regression wiring or declarations for the RGB extension. |
| `firmware/src/accel_driver.c` | Modified | Explicitly configure format for every gray/RGB run. |
| `firmware/src/measure.c` | Modified | Time complete RGB operation and count pixels versus samples. |
| `firmware/src/protocol.c` | Modified | New V/C RGB commands; preserve U/R wire format. |
| `firmware/src/workloads.c` | Modified | CPU RGB filtering and independent luminance Sobel. |
| `host/g18_host.py` | Modified | --color rgb, upload-once orchestration and timing report. |
| `host/g18_image.py` | Modified | RGB loading/planar packing and PNG/PPM montage output. |
| `host/g18_protocol.py` | Modified | RGB2 framing, exact lengths, sample/pixel checks and download timing. |
| `host/sim_endpoint.py` | Modified | Updated build/regression wiring or declarations for the RGB extension. |
| `host/tests/test_rgb.py` | New | RGB protocol, mismatch semantics, colour/display and transfer reuse tests. |
| `reference/rgb_oracle.py` | New | Independent integer reference used only for verification. |
| `rtl/Gowtham/image_buffer.v` | Modified | Expand physical image RAM to 3072 words and both offsets to 14 bits. |
| `rtl/Gowtham/rgb_frame_controller.v` | New | New FPGA channel sequencer, full-frame handshake and luminance RAM. |
| `rtl/Srinivas/accel_regs.v` | Modified | Add validated, busy-locked FORMAT at offset 0x20. |
| `rtl/g18_fabric.v` | Modified | Connect expanded memories, RGB sequencer and FORMAT signal. |
| `scripts/audit_sources.py` | Modified | Updated build/regression wiring or declarations for the RGB extension. |
| `scripts/build_firmware.py` | Modified | Updated build/regression wiring or declarations for the RGB extension. |
| `scripts/memory_files.tsv` | Modified | Updated build/regression wiring or declarations for the RGB extension. |
| `scripts/prepare_golden.py` | Modified | Updated build/regression wiring or declarations for the RGB extension. |
| `scripts/prepare_rgb.py` | New | Updated build/regression wiring or declarations for the RGB extension. |
| `scripts/program.tcl` | Modified | Point programmer at the separate RGB project run directory. |
| `scripts/project.tcl` | Modified | Separate RGB Vivado project name to prevent cache mixing. |
| `scripts/rtl_files.txt` | Modified | Updated build/regression wiring or declarations for the RGB extension. |
| `scripts/run_all.py` | Modified | Updated build/regression wiring or declarations for the RGB extension. |
| `scripts/run_tests.py` | Modified | Updated build/regression wiring or declarations for the RGB extension. |
| `scripts/run_xsim.tcl` | Modified | Include RGB benches and retain Windows response-file/glbl fixes. |
| `scripts/run_xsim_fixed.tcl` | Modified | Updated build/regression wiring or declarations for the RGB extension. |
| `scripts/test_rgb_software.py` | New | Actual native C RGB arithmetic versus independent reference. |
| `sim/tb_fabric.v` | Modified | Updated build/regression wiring or declarations for the RGB extension. |
| `sim/tb_rgb_fabric.v` | New | 16 RGB cases, endpoints/gaps/locks/reset/completion and retained-input checks. |
| `sim/tb_rgb_system.v` | New | Board-rate UART with real production C on the actual CPU RTL. |
| `scripts/summarize_rgb_results.py` | New | Validate actual serial dumps and produce measured reports and simulation example images. |

Rebuilt outputs: `firmware/firmware.elf`, `imem.mem`, `dmem.mem`; expanded `stored_image.mem`. RGB stimulus/goldens are under `sim/rgb`. Current documentation, example images and actual reports are also included. Historical v1 documentation is under `docs/legacy_v1`.

The CPU pipeline, scalar frame controller, neighbour generator, MAC, kernels, post-processing, UART hardware, clock/reset and pin constraints are unchanged from the supplied integrated archive.

## XSim watchdog hotfix

`sim/tb_rgb_system.v` and `sim/tb_system.v` now use clock-counted watchdogs to avoid the observed XSim time-zero timeout. `scripts/fix_xsim_timeouts.tcl` safely patches older extractions. No RTL, memory map, filtering code or firmware binaries changed.
