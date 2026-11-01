# Group 18 Interface Contract

**Version: G18-IF v1.1 (3 Nov 2026), integrated 256x256 platform**

This version applies to `integrated/`. The preserved standalone packages keep
v1.0 and their 64x64 test environments. Use all integrated components together;
do not mix a v1.0 host/firmware with the v1.1 bitstream.
The RV32IM ISA and peripheral register layout are unchanged. The platform
memory allocation and fixed image payload size are larger. Run
`python contracts/check_contract.py` to verify the versioned contract files.

Shared definition files (synchronized within this integrated package):

| File | Used by | Content |
|---|---|---|
| `g18_contract.vh` | Verilog (`include` inside a module) | addresses, offsets, modes, sizes, fault codes |
| `g18_contract.h` | C firmware | the same constants for software |
| `g18_contract.py` | Python tools | the same constants for the laptop and references |

---

## 1. Global conventions

| Item | Rule |
|---|---|
| Target | Digilent Nexys A7-100T, FPGA `xc7a100tcsg324-1` |
| Clock | One clock domain, `clk`, 25 MHz on the board (made from the 100 MHz oscillator by an MMCM). Every module uses only `posedge clk`. |
| Reset | `rst_n`, active low. It is asserted asynchronously and released synchronously by the board top. Every flip-flop that has a reset uses `always @(posedge clk or negedge rst_n)`. |
| Memory arrays | Block-RAM and register-file arrays are **not** reset. They start from their initial contents (zero or an init file). |
| Language | Verilog-2001 (plus `$clog2`). Testbenches may use simple SystemVerilog-compatible Verilog. |
| Names | `_n` = active low. Signals that cross a module boundary use the exact names in this contract. |
| Signedness | All ports are declared unsigned unless marked **signed** here. Signed values use two's complement. |
| Endianness | Little-endian everywhere: byte 0 of a word is bits 7:0. Multi-byte UART fields are little-endian too. |
| Simulation models | Files in any `sim/models/` folder are for simulation only and are never added to synthesis. |

### 1.1 Timing words used below

* **Cycle t** means the clock period that ends with rising edge t.
* A request is **accepted** on the rising edge where its valid/request
  signal and the matching ready signal are both 1.
* **One-cycle read latency**: read data for a request accepted at edge t
  is valid during the cycle after edge t (it is registered).

---

## 2. Processor ports (owner: Santhosh)

### 2.1 Instruction port (CPU → instruction memory)

| Signal | Dir (CPU) | Width | Meaning |
|---|---|---|---|
| `ibus_req` | out | 1 | Fetch request this cycle. |
| `ibus_addr` | out | 32 | Byte address, always a multiple of 4. |
| `ibus_rdata` | in | 32 | Instruction. Valid in the cycle **after** a cycle with `ibus_req = 1`. |

* The instruction memory never waits and never reports errors.
* `ibus_rdata` is **undefined** in a cycle that does not follow a request.
  The CPU must keep its own copy if it stalls.
* An address outside the 32 KiB instruction memory returns `0x00000000`,
  which the CPU decodes as an illegal instruction. (`word_ram` itself only
  uses the low address bits; the `g18_soc` wrapper forces 0 for
  `ibus_addr >= 0x8000` at integration.)

### 2.2 Data bus (CPU → interconnect)

| Signal | Dir (CPU) | Width | Meaning |
|---|---|---|---|
| `dbus_req` | out | 1 | Load or store request. |
| `dbus_we` | out | 1 | 1 = store, 0 = load. |
| `dbus_addr` | out | 32 | Byte address (naturally aligned for the access size). |
| `dbus_be` | out | 4 | Byte lanes used (loads and stores). SB/LB: one bit, SH/LH: `0011` or `1100`, SW/LW: `1111`. |
| `dbus_wdata` | out | 32 | Store data already placed in its byte lanes. |
| `dbus_ready` | in | 1 | Slave can accept now. May depend combinationally on the request. |
| `dbus_err` | in | 1 | Only meaningful when `dbus_req && dbus_ready`. The access is rejected: nothing is written, read data is ignored. |
| `dbus_rdata` | in | 32 | Whole 32-bit word, valid in the cycle after a load is accepted. The CPU selects and extends the lanes. |

Rules:

1. Once `dbus_req` is 1, the CPU keeps every request signal stable until
   the request is accepted (it never withdraws a request, except by reset).
2. A transaction happens **exactly once**, on the accepting edge.
3. `dbus_ready = 0` is a wait state. Any number of wait states is legal.
4. Only the CPU checks alignment. A misaligned access never reaches the bus
   (CPU fault 3).

### 2.3 Status and performance outputs

| Signal | Width | Meaning |
|---|---|---|
| `cpu_halted` | 1 | 1 after a fault; the CPU stays halted until reset. |
| `cpu_fault_code` | 4 | See table below. 0 while running. |
| `cpu_fault_pc` | 32 | PC of the faulting instruction. |
| `cpu_retire` | 1 | 1 for one cycle per completed instruction. |
| `cpu_stall` | 1 | 1 in a cycle in which the fetch stage could not advance (hazard, MUL/DIV wait or bus wait). |

| Fault code | Name | Cause |
|---|---|---|
| 0 | none | running |
| 1 | ILLEGAL | unsupported or malformed instruction (includes `0x00000000`) |
| 2 | TARGET_MISALIGNED | taken branch or jump to an address that is not a multiple of 4 |
| 3 | DATA_MISALIGNED | LH/LHU/SH not 2-byte aligned, LW/SW not 4-byte aligned |
| 4 | BUS_ERROR | data bus returned `dbus_err` |
| 5 | ECALL | `ecall` executed |
| 6 | EBREAK | `ebreak` executed (used to end test programs) |

Precise behaviour: instructions older than the faulting one complete;
the faulting instruction and all younger ones have no effect (no register
write, no memory access). Reset PC is `0x00000000`.

---

## 3. Memory map and interconnect (owner: Srinivas)

| Region | Base | Size | Slave | Access |
|---|---|---|---|---|
| IMEM | `0x0000_0000` | 32 KiB | instruction memory | instruction port only; a data access gives `dbus_err` |
| DMEM | `0x0001_0000` | 32 KiB | `word_ram` | byte, half, word |
| IMG_IN | `0x0002_0000` | 64 KiB | `image_buffer` (input) | byte, half, word; **waits while accelerator BUSY** |
| IMG_HW | `0x0003_0000` | 64 KiB | `image_buffer` (accelerator output) | byte, half, word; **waits while accelerator BUSY** |
| IMG_SW | `0x0004_0000` | 64 KiB | `word_ram` (software output) | byte, half, word |
| ACCEL | `0x4000_0000` | 256 B | `accel_regs` | aligned 32-bit word only |
| UART | `0x4000_0100` | 16 B | `uart_periph` | aligned 32-bit word only |
| COUNTERS | `0x4000_0200` | 16 B | `perf_counters` | aligned 32-bit word only |
| SCRATCH | `0x4000_0300` | 64 B | `scratch_regs` (16 words) | aligned 32-bit word only |

`dbus_err` is returned (with `dbus_ready = 1`) for:

* any address not in the table,
* a data access to IMEM,
* an access to an MMIO region (`0x4000_xxxx`) with `dbus_be != 4'b1111`.

### 3.1 Slave port (interconnect → each slave)

| Signal | Dir (slave) | Width | Meaning |
|---|---|---|---|
| `s_req` | in | 1 | Request for this slave (address decoded, no error). |
| `s_we` | in | 1 | Write. |
| `s_addr` | in | region width | Byte offset inside the region. |
| `s_be` | in | 4 | Byte lanes. |
| `s_wdata` | in | 32 | Write data in lanes. |
| `s_ready` | out | 1 | Combinational accept. |
| `s_rdata` | out | 32 | Registered read data, valid the cycle after acceptance. |

Each slave name prefixes these signals at integration (for example
`img_in_req`, `img_in_ready`). Slaves never generate errors.
The interconnect routes `dbus_rdata` from the slave that accepted the
previous request.

---

## 4. Accelerator register bank (owner: Srinivas)

Base `0x4000_0000`. All registers are 32 bits.

| Offset | Name | Access | Reset | Fields |
|---|---|---|---|---|
| `0x00` | CTRL | W (reads 0) | – | bit0 START, bit1 CLEAR_DONE, bit2 CLEAR_ERROR |
| `0x04` | STATUS | R | 0 | bit0 BUSY, bit1 DONE, bit2 ERROR |
| `0x08` | MODE | R/W | 0 | 0 Gaussian, 1 sharpen, 2 Sobel, 3 custom |
| `0x0C` | SHIFT | R/W | 0 | 0..31, used by sharpen and custom |
| `0x10` | THRESHOLD | R/W | 128 | 0..65535, used by Sobel |
| `0x14` | CYCLES | R | 0 | cycles of the last/current frame |
| `0x18` | WIDTH | R | 256 | constant |
| `0x1C` | HEIGHT | R | 256 | constant |
| `0x40`+4k | COEFF[k], k = 0..8 | R/W | Gaussian 1 2 1 / 2 4 2 / 1 2 1 | **signed** 8-bit, written as a sign-extended 32-bit value (-128..127); reads return the sign-extended value |

Behaviour:

* **START** is accepted only when the accelerator is idle (`acc_busy = 0`).
  An accepted START clears DONE and CYCLES and pulses `acc_start`.
* **START while BUSY** sets ERROR and does nothing else.
* **Configuration lock**: while BUSY, a write to MODE, SHIFT, THRESHOLD or
  COEFF is ignored and sets ERROR. CTRL bit1/bit2 still work while BUSY.
* **Range errors**: MODE > 3, SHIFT > 31, THRESHOLD > 65535, or a COEFF value
  that is not in -128..127 (as a signed 32-bit number) → ERROR, register
  unchanged.
* **Read-only / reserved**: a write to STATUS, CYCLES, WIDTH, HEIGHT or an
  unused offset sets ERROR. A read of an unused offset returns 0.
* **DONE** is sticky. It is set by the `acc_done` pulse and cleared by an
  accepted START or by CLEAR_DONE. If `acc_done` and CLEAR_DONE happen in
  the same cycle, DONE ends up set.
* **ERROR** is sticky and cleared only by CLEAR_ERROR (a new error in the
  same cycle wins).
* **CYCLES** is cleared by an accepted START and increments on every edge
  where `acc_busy = 1`.
* Several CTRL bits may be written together; the clear bits are applied
  first, then START.

### 4.1 Register bank ↔ controller ↔ datapath signals

| Signal | Source → sink | Width | Meaning |
|---|---|---|---|
| `acc_start` | regs → controller | 1 | One-cycle pulse: begin a frame. Only sent while `acc_busy = 0`. |
| `acc_busy` | controller → regs, image buffers | 1 | High from the edge after `acc_start` until the frame is finished. |
| `acc_done` | controller → regs | 1 | One-cycle pulse in the cycle of the **last** output write. `acc_busy` is 0 from the next cycle. |
| `cfg_mode` | regs → datapath | 2 | Filter mode. Constant while busy. |
| `cfg_shift` | regs → datapath | 5 | Right shift. Constant while busy. |
| `cfg_threshold` | regs → datapath | 16 | Sobel threshold. Constant while busy. |
| `cfg_coeff` | regs → datapath | 72 | Nine **signed** 8-bit coefficients, COEFF[k] in bits `8k+7 : 8k`. |

---

## 5. Accelerator internals

### 5.1 Image layout

* 256 × 256 pixels, 8-bit unsigned grayscale, row-major.
* Pixel (row r, column c) is byte `r*256 + c` of a buffer (0..65535).
* Word `w` of a buffer holds pixels `4w` (bits 7:0) to `4w+3` (bits 31:24).
* **Border**: pixels with r = 0, r = 255, c = 0 or c = 255 are copied unchanged
  from input to output in every mode.
* Window taps are numbered row by row:

```
tap 0 (r-1,c-1)   tap 1 (r-1,c)   tap 2 (r-1,c+1)
tap 3 (r,  c-1)   tap 4 (r,  c)   tap 5 (r,  c+1)
tap 6 (r+1,c-1)   tap 7 (r+1,c)   tap 8 (r+1,c+1)
```

### 5.2 Image buffer ports (owner: Gowtham)

CPU side: the slave port of section 3.1 with a 16-bit byte offset, plus
`lock` (connected to `acc_busy`). While `lock = 1`, `s_ready = 0` for any
request, so the CPU waits and the buffer cannot be corrupted.

Accelerator side (byte port, one-cycle read latency):

| Signal | Dir (buffer) | Width | Meaning |
|---|---|---|---|
| `px_en` | in | 1 | Access this cycle. |
| `px_we` | in | 1 | Write `px_wdata` to `px_addr`. |
| `px_addr` | in | 16 | Pixel index 0..65535. |
| `px_wdata` | in | 8 | Pixel to write. |
| `px_rdata` | out | 8 | Pixel read, valid the cycle after `px_en && !px_we`. |

The controller reads only the input buffer and writes only the output buffer.

### 5.3 Controller → datapath tap stream (Gowtham → Abhishek)

| Signal | Width | Meaning |
|---|---|---|
| `tap_valid` | 1 | A tap is presented this cycle. The datapath always accepts it (there is no ready signal). |
| `tap_index` | 4 | 0..8, in increasing order within one window. |
| `tap_pixel` | 8 | Unsigned pixel value of that tap. |
| `tap_last` | 1 | 1 exactly when `tap_index = 8`. |
| `res_valid` | 1 | One-cycle pulse: result ready. |
| `res_pixel` | 8 | Output pixel. Valid while `res_valid = 1` and held until the next result. |

Timing: if the last tap is valid in cycle t, `res_valid` is 1 in cycle
**t + 2** (fixed two-cycle latency). Gaps (cycles with `tap_valid = 0`) are
allowed between taps. The next window's tap 0 may be sent in cycle t + 1.
Only interior pixels are sent; border pixels are handled by the controller.

### 5.4 Arithmetic (owner: Abhishek)

| Mode | Kernel (taps 0..8) | Output |
|---|---|---|
| 0 Gaussian | 1 2 1 / 2 4 2 / 1 2 1 | `clamp(S >>> 4)` (SHIFT is ignored) |
| 1 Sharpen | 0 -1 0 / -1 5 -1 / 0 -1 0 | `clamp(S >>> SHIFT)` |
| 2 Sobel | Gx: -1 0 1 / -2 0 2 / -1 0 1, Gy: -1 -2 -1 / 0 0 0 / 1 2 1 | `(abs(Gx) + abs(Gy) >= THRESHOLD) ? 255 : 0` |
| 3 Custom | COEFF[0..8] | `clamp(S >>> SHIFT)` |

* Pixel `p` is unsigned 0..255, coefficient `k` is signed -128..127, the
  product `p * k` is signed (17 bits), and `S` is the signed 32-bit sum of
  the nine products. `|S| <= 9 * 255 * 128 = 293,760`, so it never overflows.
* `>>>` is an arithmetic (sign-keeping) right shift; there is no rounding.
* `clamp(x)` = 0 if x < 0, 255 if x > 255, otherwise x.
* Sobel computes Gx and Gy from the same nine taps; `abs(Gx) + abs(Gy)` is at
  most 2040. THRESHOLD = 0 makes every interior pixel 255.

### 5.5 Controller rules (owner: Gowtham)

* Output pixels are written in strictly increasing index order 0..65535,
  each exactly once per frame.
* `acc_start` while busy is ignored by the controller (the register bank
  also flags it as an error).
* Reset during a frame stops the frame; `acc_busy` returns to 0.

---

## 6. Performance counters and scratch registers (owner: Srinivas)

Counters, base `0x4000_0200`, read-only (writes are ignored, no error):

| Offset | Name | Meaning |
|---|---|---|
| `0x0` | CYCLE | free-running cycle count since reset |
| `0x4` | INSTRET | number of `cpu_retire` pulses |
| `0x8` | STALL | number of cycles with `cpu_stall = 1` |
| `0xC` | – | reads 0 |

All counters are 32 bits and wrap. Software measures intervals with
unsigned subtraction.

Scratch registers, base `0x4000_0300`: 16 read/write words for firmware
status. Word 0 bit 0 = "firmware ready" (drives LED 2).

---

## 7. UART peripheral (owner: Nachekketh)

Serial format: 115200 baud, 8 data bits, no parity, 1 stop bit (8N1),
LSB first. With the 25 MHz clock, `CLKS_PER_BIT = 217`
(25,000,000 / 115,200 = 217.01, error 0.006 %).

Registers, base `0x4000_0100`:

| Offset | Name | Access | Meaning |
|---|---|---|---|
| `0x0` | TXDATA | W | bits 7:0 are sent. The write **waits** (`s_ready = 0`) while the transmitter is busy. Reads return 0. |
| `0x4` | STATUS | R | bit0 TX_READY, bit1 RX_AVAIL, bit2 RX_OVERFLOW (sticky), bit3 RX_FRAME_ERROR (sticky) |
| `0x8` | RXDATA | R | Oldest received byte (bits 7:0); the read removes it. The read **waits** while the receive FIFO is empty. |
| `0xC` | CTRL | W | bit0 = 1 clears RX_OVERFLOW and RX_FRAME_ERROR; bit1 = 1 empties the receive FIFO. Reads return 0. |

* Receive FIFO depth: 16 bytes. A byte that arrives when the FIFO is full is
  dropped and sets RX_OVERFLOW. A byte with a bad stop bit is dropped and
  sets RX_FRAME_ERROR.
* Writes to STATUS or RXDATA are ignored.
* Firmware should read STATUS before RXDATA to avoid waiting forever.

---

## 8. Laptop ↔ firmware protocol (owners: Nachekketh host, Srinivas firmware)

Binary, request/response, one command at a time. All integers little-endian.

| Command (laptop → FPGA) | Reply (FPGA → laptop) |
|---|---|
| (after reset, unsolicited) | `"OK18"` |
| `'P'` | `"P18!"` |
| `'U'` + 65536 pixel bytes | `"UOK!"` (image stored in IMG_IN) |
| `'F'` + 9 coefficient bytes (signed, two's complement) | `"FOK!"` |
| `'R'` + mode (u8) + shift (u8) + threshold (u16) | `"RES1"` + 7 × u32 + 65536 software bytes + 65536 accelerator bytes |
| `'T'` | `"TST1"` + 6 × u32 |
| anything else | `"ERR1"` + u32 code 2 |

* `'R'` with mode > 3 or shift > 31 → `"ERR1"` + u32 code 1 (nothing run).
* RES1 words, in order: mode, threshold, shift, software cycles,
  accelerator cycles (CYCLES register), accelerator path cycles
  (configuration + START + polling, measured with the CYCLE counter),
  number of pixels where software and accelerator outputs differ.
* TST1 words: dot product result, image mean, RV32M error mask (0 = pass),
  Gaussian mismatches, sharpen mismatches, Sobel mismatches (from the
  start-up self-check on the stored image).
* The laptop must wait for each reply before sending the next command.
* Image bytes are row-major as in section 5.1.

---

## 9. Board (owner: Nachekketh)

| Port | Pin | Note |
|---|---|---|
| `CLK100MHZ` | E3 | 100 MHz oscillator |
| `CPU_RESETN` | C12 | push button, active low |
| `UART_TXD_IN` | C4 | data **from** the laptop (FPGA receive) |
| `UART_RXD_OUT` | D4 | data **to** the laptop (FPGA transmit) |
| `LED[15:0]` | H17 K15 J13 N14 R18 V17 U17 U16 V16 T15 U14 T16 V15 V14 V12 V11 | |

Pins are taken from Digilent's `Nexys-A7-100T-Master.xdc`.

Clock: E3 → MMCME2_BASE (×10 = 1 GHz VCO, ÷40) → BUFG → 25 MHz `clk`.
Reset: `rst_n` is low while `CPU_RESETN` is pressed or the MMCM is not
locked, and is released 3 clock edges later (synchronous release).

The board top instantiates one module named `g18_soc` with these ports:

| Port | Dir (SoC) | Width |
|---|---|---|
| `clk`, `rst_n` | in | 1 |
| `uart_rx` | in | 1 |
| `uart_tx` | out | 1 |
| `soc_led` | out | 14 |

LEDs: `LED[13:0] = soc_led`, `LED[14]` = clock locked and reset released,
`LED[15]` = heartbeat (about 1.5 Hz). Inside `soc_led`: bit0 accelerator
BUSY, bit1 DONE, bit2 firmware ready, bit3 UART RX overflow, bits 7:4 CPU
fault code, bit8 CPU halted, bits 13:9 zero.

---

## 10. Ownership (one owner per implementation file)

| Owner | Modules |
|---|---|
| Santhosh | `rv32im_core`, `cpu_decoder`, `cpu_regfile`, `cpu_alu`, `cpu_branch_unit`, `cpu_muldiv`, `cpu_hazard_unit`, `cpu_load_store` |
| Abhishek | `filter_datapath`, `filter_kernel_rom`, `filter_mac`, `filter_postproc` |
| Gowtham | `image_buffer`, `word_ram`, `neighbor_addr`, `frame_controller` |
| Srinivas | `soc_interconnect`, `accel_regs`, `perf_counters`, `scratch_regs`, firmware |
| Nachekketh | `uart_tx`, `uart_rx`, `uart_fifo`, `uart_periph`, `reset_sync`, `nexys_a7_top`, constraints, laptop utility |

There is no shared accelerator file. At integration, a small wrapper
(`g18_soc`, written then) only instantiates and connects these modules.

## 11. How the parts connect later

```
            ibus_*                          dbus_*
 word_ram (IMEM) <--------- rv32im_core ---------> soc_interconnect
                                 | cpu_retire/stall        |  slave ports
                                 v                         +--> word_ram (DMEM)
                           perf_counters <-----------------+--> image_buffer (IMG_IN) --px--+
                                                           +--> image_buffer (IMG_HW) <-px--+
                                                           +--> word_ram (IMG_SW)           |
                                                           +--> accel_regs --cfg_*--> filter_datapath
                                                           |      ^  acc_start         ^ tap/res
                                                           |      |  acc_busy/done     |
                                                           |      +---- frame_controller+
                                                           +--> uart_periph <--> UART pins
                                                           +--> perf_counters, scratch_regs
```

`acc_busy` also drives `lock` of both image buffers.

## 12. Change log

| Version | Date | Change |
|---|---|---|
| v1.0 | 19 Oct 2026 | First agreed version. |
| v1.1 | 3 Nov 2026 | Integrated 256x256 geometry, three 64 KiB image regions, 16-bit pixel addresses; same RV32IM ISA and peripheral registers. |
