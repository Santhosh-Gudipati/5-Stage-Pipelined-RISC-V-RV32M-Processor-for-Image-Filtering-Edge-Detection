# Memory Subsystem & Frame Controller Contribution Report

- **Member**: Thotakura Gowtham Vijay Kasyap
- **GitHub**: [@GowthamVijayK](https://github.com/GowthamVijayK)
- **Email**: k.thotakura@iitg.ac.in
- **Role**: Image/Word Memory, Neighbor Addressing and Frame Controller
- **Original Package**: `Gowtham_Memory_Controller.zip`
- **Integrated Ownership**: `rtl/Gowtham/`, `sim/tb_neighbors.v`, `sim/tb_fabric.v` (memory/controller portion)

---

## 1. Subsystem Architecture & Responsibilities

The memory subsystem manages dual-port frame storage and autonomous pixel streaming for the convolution accelerator.

### Modules Implemented:
1. **Byte-Enabled Synchronous Word RAM (`word_ram.v`)**:
   - Parameterized single-cycle read latency RAM supporting individual byte write strobes (`we[3:0]`).
   - Serves as data memory (DMEM) and scratchpad storage for the RV32IM CPU.
2. **Dual-Port Image Buffer (`image_buffer.v`)**:
   - Port A: 32-bit word access for CPU image loading and readback via MMIO interconnect.
   - Port B: 8-bit byte access for accelerator streaming.
   - Hardware mutual-exclusion lock: holds CPU bus in wait state if CPU attempts access while accelerator is active.
3. **Clamped Neighbor Address Generator (`neighbor_addr.v`)**:
   - Generates the 9 coordinate pairs (x-1..x+1, y-1..y+1) for each target pixel (x, y).
   - Zero-overhead border clamping: replicates border pixels when coordinates fall outside the [0, 63] boundary.
4. **Autonomous Frame Controller (`frame_controller.v`)**:
   - Traverses all 4,096 pixels of the 64x64 image frame.
   - Sequences the 9 taps per pixel, asserts datapath start/last signals, and writes the filtered pixel into the destination buffer.
   - Signals completion via interrupt/status register after 46,632 clock cycles.

---

## 2. Verification & Validation Evidence

- **Word RAM Test**: Verified byte enables, write masks, read latency, and persistence across multiple addresses. Result: **PASS** (`tb_word_ram.v`).
- **Dual-Port Buffer & Lock Test**: Verified Port A word read/write, Port B pixel reads, and automatic wait-state assertion during accelerator operation. Result: **PASS** (`tb_image_buffer.v`).
- **Neighbor Address Generator**: Exhaustive verification of all 4,096 pixel locations including corners (0,0), (0,63), (63,0), (63,63) and edges against reference model (`tb_neighbors.v`). Result: **PASS**.
- **FPGA Resource Utilization**: Memory architecture maps cleanly into 19 RAMB36 BRAM blocks with 0 RAMB18 blocks and zero timing violations.
