# RV32IM CPU Pipeline & Subsystem Contribution Report

- **Member**: Gudipati Santhosh
- **GitHub**: [@Santhosh-Gudipati](https://github.com/Santhosh-Gudipati)
- **Email**: s.gudipati@iitg.ac.in
- **Role**: CPU Pipeline, Hazards, Forwarding, MUL/DIV and Fault Handling
- **Original Package**: `Santhosh_CPU.zip`
- **Integrated Ownership**: `rtl/Santhosh/`, `rtl/g18_soc.v`, `sim/tb_cpu.v`, `sim/tb_muldiv.v`, `sim/tb_soc_fault.v`

---

## 1. Subsystem Architecture & Responsibilities

The CPU core is a complete, 5-stage pipelined RV32IM processor (`IF`, `ID`, `EX`, `MEM`, `WB`) designed for deterministic cycle timing and FPGA efficiency.

### Core Modules Implemented:
1. **Instruction Fetch & Program Counter**:
   - Registered 32-bit PC with synchronous reset to boot address `0x00000000`.
   - Branch target calculation and pipeline squash on mispredictions.
2. **Register File (`cpu_regfile.v`)**:
   - 32 general-purpose 32-bit registers (x0-x31).
   - Hardwired `x0 == 0` on read and write suppression.
   - Dual asynchronous read ports, single synchronous write port with internal forwarding.
3. **Instruction Decoder (`cpu_decoder.v`)**:
   - Full decode of RV32I base instructions (R-type, I-type, S-type, B-type, U-type, J-type).
   - RV32M extension decode (`MUL`, `MULH`, `MULHSU`, `MULHU`, `DIV`, `DIVU`, `REM`, `REMU`).
   - Illegal instruction detection and fault generation.
4. **Arithmetic Logic Unit (`cpu_alu.v`)**:
   - Single-cycle addition, subtraction, logical shifts (`SLL`, `SRL`, `SRA`), comparison (`SLT`, `SLTU`), and bitwise operations (`AND`, `OR`, `XOR`).
5. **Branch Unit (`cpu_branch_unit.v`)**:
   - Conditional branch evaluation (`BEQ`, `BNE`, `BLT`, `BGE`, `BLTU`, `BGEU`).
   - Unconditional jumps (`JAL`, `JALR`).
6. **Load/Store Unit (`cpu_load_store.v`)**:
   - Byte (`LB`, `LBU`), halfword (`LH`, `LHU`), and word (`LW`, `SW`, `SB`, `SH`) memory operations.
   - Byte-lane enable generation and sign-extension.
   - Misaligned memory access fault detection.
7. **Hazard & Forwarding Unit (`cpu_hazard_unit.v`)**:
   - Data hazard detection with EX-to-EX and MEM-to-EX operand forwarding.
   - Load-use interlock insertion (single-cycle stall).
   - Memory wait-state stalling for multi-cycle bus transactions.
8. **Multicycle Hardware Divider/Multiplier (`cpu_muldiv.v`)**:
   - Radix-2 non-restoring division / sequential multiplier with valid/ready handshake.
   - Zero-division handling conforming to RISC-V specification (`x / 0 = -1`, `x % 0 = x`).
   - Pipeline kill support on branch misprediction or exception.
9. **SoC Instruction Memory Wrapper (`rtl/g18_soc.v`)**:
   - Connects CPU core to synchronous instruction memory with delayed range qualification.
   - Enforces instruction memory space bounds (32 KiB) and raises bus fault on out-of-bounds fetches.

---

## 2. Verification & Validation Evidence

- **MUL/DIV Verification**: 4,768 test vectors covering signed/unsigned corner cases, divide-by-zero, max negative numbers, completion signals, reset, and pipeline squash. Result: **PASS** (`tb_cpu_muldiv.v`).
- **Core ISA & Pipeline Programs**: 68 assembly test programs exercising ALU, control flow, memory alignment, hazards, and forwarding against the Python reference instruction set simulator (`rv32im_iss.py`). Result: **PASS** (`tb_core_programs.v`).
- **Integrated SoC Fault Test**: Range bounds checking and misaligned fetch/load fault traps against `tb_soc_fault.v`. Result: **PASS**.
