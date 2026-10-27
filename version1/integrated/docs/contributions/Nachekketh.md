# UART Subsystem, Board Integration & Host Utility Contribution Report

- **Member**: Ambati N Nachekketh
- **GitHub**: [@nachu-123](https://github.com/nachu-123)
- **Email**: n.ambati@iitg.ac.in
- **Role**: UART, Board Clock/Reset, Pin Constraints, Vivado Scripts and Laptop Host Utility
- **Original Package**: `Nachekketh_UART_Board_Host.zip`
- **Integrated Ownership**: `rtl/Nachekketh/`, `rtl/top.v`, `constraints/`, `host/`, `scripts/`, `reports/vivado/`

---

## 1. Subsystem Architecture & Responsibilities

Responsible for board-level clocking, reset synchronization, external serial communication, physical pin constraints, Vivado automation, and laptop host software.

### Modules & Tools Implemented:
1. **UART Transmit & Receive Engines (`uart_tx.v`, `uart_rx.v`)**:
   - Standard 8-N-1 serial framing at 115,200 baud.
   - Configurable clock divisor (217 cycles per bit at 25 MHz system clock).
   - 16-deep FIFO buffer (`uart_fifo.v`) and CPU MMIO interface (`uart_periph.v`).
2. **Nexys A7 Board Top Wrapper (`rtl/Nachekketh/board/nexys_a7_top.v`)**:
   - Xilinx MMCME2_BASE generating clean 25 MHz system clock from 100 MHz board oscillator.
   - Synchronous active-low reset generation with power-on lock.
   - Heartbeat counter (LED15) and system status indicators (LED[14:0]).
   - Parameter forwarding (`IMEM_FILE`, `DMEM_FILE`, `IMAGE_FILE`) allowing seamless firmware loading.
3. **Top-Level System Wrapper (`rtl/top.v`)**:
   - Connects board wrapper, SoC, memory subsystem, and accelerator fabric.
4. **Physical Pin Constraints (`constraints/nexys_a7_100t.xdc`)**:
   - Complete pin mappings and 3.3V LVCMOS IO standards for Nexys A7-100T.
   - Primary 100 MHz clock constraint (`CLK100MHZ`, 10.0 ns period).
5. **Laptop Host Utility (`host/`)**:
   - Python tools (`g18_image.py`, `g18_protocol.py`, `g18_host.py`) converting arbitrary images to 64x64 8-bit grayscale, uploading via serial port, receiving filtered results, and plotting comparisons.
6. **Vivado Flow Automation (`scripts/`)**:
   - `project.tcl`: Automated project generation for `xc7a100tcsg324-1`.
   - `stage_memory.tcl`: Automatic memory initialization file staging.
   - `build_fpga.tcl`: Synthesis, implementation, timing verification, and bitstream generation.

---

## 2. Implementation & FPGA Synthesis Results

- **Target FPGA**: AMD/Xilinx Artix-7 `xc7a100tcsg324-1`.
- **Resource Utilization**:
  - LUTs: **3,015** (4.76% of 63,400)
  - Flip-Flops: **1,946** (1.53% of 126,800)
  - Block RAM: **19 RAMB36** (14.07% of 135)
  - DSP48E1: **4 DSP blocks** (1.67% of 240)
- **Timing Closure**:
  - Worst Negative Slack (WNS): **+18.261 ns** (Target clock 25 MHz = 40.0 ns period)
  - Worst Hold Slack (WHS): **+0.048 ns**
  - Setup/Hold Failing Endpoints: **0** (Timing fully met)
- **Hardware Serial Demo**: Measured end-to-end processing time of 0.742s over 115,200 baud UART with zero byte errors or image pixel mismatches.
