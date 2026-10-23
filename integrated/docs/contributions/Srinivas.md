# Interconnect, MMIO Registers & Firmware Contribution Report

- **Member**: Tadi Lakshmi Sai Srinivas
- **GitHub**: [@sai-srinivas-0531](https://github.com/sai-srinivas-0531)
- **Email**: saisrinivas5858@gmail.com
- **Role**: Interconnect, MMIO Registers, Counters, Firmware and Accelerator Control
- **Original Package**: `Srinivas_MMIO_Firmware.zip`
- **Integrated Ownership**: `rtl/Srinivas/`, `rtl/g18_fabric.v`, `firmware/`, `sim/tb_system.v`

---

## 1. Subsystem Architecture & Responsibilities

Provides the system fabric connecting the CPU to peripherals, control registers, and production C firmware.

### Modules & Firmware Implemented:
1. **SoC Interconnect (`soc_interconnect.v`) & Fabric (`g18_fabric.v`)**:
   - Memory-mapped address decoder routing CPU requests to 8 slave targets:
     - Boot Instruction Memory (`0x00000000 - 0x00007FFF`, 32 KiB)
     - Data RAM (`0x00010000 - 0x00017FFF`, 32 KiB)
     - Source Image Buffer (`0x00020000 - 0x00020FFF`, 4 KiB)
     - Destination Image Buffer (`0x00021000 - 0x00021FFF`, 4 KiB)
     - Accelerator Control/Status (`0x00030000 - 0x000300FF`)
     - UART Controller (`0x00031000 - 0x000310FF`)
     - Performance Counters (`0x00032000 - 0x000320FF`)
     - Scratchpad (`0x00033000 - 0x000330FF`)
   - Unmapped access error trapping with registered wait-state generation.
2. **Accelerator Control Registers (`accel_regs.v`)**:
   - Start trigger, busy status, mode selection (Gaussian, Sharpen, Sobel, Custom), Sobel threshold register, shift divisor register.
3. **Performance Counters & Scratchpad (`perf_counters.v`, `scratch_regs.v`)**:
   - 64-bit cycle counter, instruction retire counter, pipeline stall counter.
4. **Production Embedded Firmware (`firmware/`)**:
   - CRT0 startup (`start.S`, `startup.c`) and linker script (`link.ld`).
   - UART serial communication driver (`uart.c`, `protocol.c`).
   - Hardware accelerator driver and cycle measurement (`accel_driver.c`, `measure.c`).
   - Software 2D convolution fallbacks for benchmarking (`workloads.c`).
   - Comprehensive RV32M self-test suite (`m_check.c`).
   - Command interpreter dispatching serial packets (`main.c`).

---

## 2. Verification & Validation Evidence

- **MMIO Interconnect Regression**: Validated slave decoding, byte routing, wait-state handshake, and unmapped address trap. Result: **PASS** (`tb_soc_interconnect.v`).
- **Native Firmware Tests**: 190 test assertions exercising software filtering, command decoding, and arithmetic routines. Result: **PASS** (`test_native.c`).
- **Full-System Simulation**: Booted compiled firmware on RV32IM core, uploaded 64x64 frame over simulated UART, ran hardware acceleration, and verified returned pixels. Result: **PASS** (`tb_system.v`).
