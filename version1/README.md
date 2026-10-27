# RV32IM 2D Image Filtering System-on-Chip (SoC)

A complete hardware-accelerated 2D convolution and image processing system implemented on a Xilinx Artix-7 FPGA (Digilent Nexys A7-100T), powered by an in-house 5-stage pipelined RV32IM RISC-V processor.

## Architecture Overview

```
                      +---------------------------------------+
                      |           Nexys A7-100T FPGA          |
                      |                                       |
 [Host Laptop] <====> | [UART: 115,200 baud] <==> [MMIO Bus]  |
 (Python GUI/CLI)     |                                 |     |
                      |            +--------------------+     |
                      |            |                    |     |
                      |     +--------------+     +----------+ |
                      |     | RV32IM CPU   |     | Hardware | |
                      |     | (5-Stage,    |     | 2D Conv  | |
                      |     |  MUL/DIV)    |     | Accel    | |
                      |     +--------------+     +----------+ |
                      |            |                    |     |
                      |     +---------------------------+     |
                      |     | Dual-Port BRAM Frame Buffers    | |
                      |     | (Src & Dst 64x64, 8-bit gray)   | |
                      |     +---------------------------------+ |
                      +---------------------------------------+
```

## Repository Structure

- `standalone/`: Individual standalone development packages for each subsystem with isolated unit tests and runners:
  - `standalone/Santhosh/`: RV32IM 5-stage pipelined CPU core, hazards, forwarding, and multicycle MUL/DIV.
  - `standalone/Abhishek/`: 2D spatial filter kernel ROM, signed dual-lane MAC, postprocessor, and datapath.
  - `standalone/Gowtham/`: Byte-enabled word RAM, dual-port image buffer, clamped neighbor addresser, and frame controller.
  - `standalone/Srinivas/`: MMIO interconnect, accelerator registers, performance counters, and production firmware.
  - `standalone/Nachekketh/`: UART peripheral, board clock/reset wrapper, Nexys A7 constraints, and laptop host tool.
- `integrated/`: Integrated production SoC uniting all five subsystems:
  - `integrated/rtl/`: Synthesizable Verilog sources organized by subsystem owner.
  - `integrated/firmware/`: Production C and assembly firmware, linker script, and compiled memory images.
  - `integrated/sim/`: System and subsystem verification testbenches and golden reference vectors.
  - `integrated/host/`: Python host utilities for image transfer and display.
  - `integrated/constraints/`: Vivado physical and timing constraints (`nexys_a7_100t.xdc`).
  - `integrated/scripts/`: Vivado build scripts, test runners, and memory staging tools.
  - `integrated/reports/`: Routed Vivado utilization, timing reports, and simulation execution logs.
  - `integrated/results/`: Real FPGA demonstration outputs for Gaussian, Sharpen, and Sobel filters.
  - `integrated/docs/`: Architectural specifications and individual contribution reports.

## Team Contributions & Ownership

| Member | Role | Original Package | Subsystem Ownership |
| :--- | :--- | :--- | :--- |
| **Gudipati Santhosh** | CPU Pipeline, Hazards, Forwarding, MUL/DIV, Faults | `Santhosh_CPU.zip` | `rtl/Santhosh/`, `rtl/g18_soc.v` |
| **Themballi Abhishek** | Kernel ROM, Signed MAC, Postproc, Datapath | `Abhishek_Filter_Datapath.zip` | `rtl/Abhishek/` |
| **Thotakura Gowtham Vijay Kasyap** | Image/Word Memory, Neighbor Addr, Frame Controller | `Gowtham_Memory_Controller.zip` | `rtl/Gowtham/` |
| **Tadi Lakshmi Sai Srinivas** | Interconnect, MMIO Registers, Counters, Firmware | `Srinivas_MMIO_Firmware.zip` | `rtl/Srinivas/`, `rtl/g18_fabric.v`, `firmware/` |
| **Ambati N Nachekketh** | UART, Board Top, Constraints, Vivado Flow, Host | `Nachekketh_UART_Board_Host.zip` | `rtl/Nachekketh/`, `rtl/top.v`, `host/`, `constraints/` |

Detailed contribution reports are located in `integrated/docs/contributions/`.

## Key Performance Results

- **Clock Frequency**: 25 MHz system clock (derived from 100 MHz board oscillator via MMCM).
- **Accelerator Body Cycles**: 46,632 clock cycles per 64x64 frame (1.865 ms).
- **Speedup vs Software**:
  - Gaussian Filter: **7.66x** speedup (357,483 software cycles vs 46,670 total accelerator cycles)
  - Sharpen Filter: **7.64x** speedup (356,777 software cycles vs 46,670 total accelerator cycles)
  - Sobel Edge Detection: **4.86x** speedup (226,786 software cycles vs 46,670 total accelerator cycles)
- **Pixel Accuracy**: **0 mismatches** across all 4,096 pixels across all three modes against software model.
- **FPGA Resources (Artix-7 xc7a100t)**:
  - 3,015 LUTs (4.76%)
  - 1,946 FFs (1.53%)
  - 19 RAMB36 BRAMs (14.07%)
  - 4 DSP48E1 Blocks (1.67%)
- **Timing Slack**: WNS **+18.261 ns**, WHS **+0.048 ns** (0 failing endpoints).
