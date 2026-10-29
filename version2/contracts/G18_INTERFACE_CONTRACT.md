# Group 18 Interface Contract — G18-IF v2.0

This version extends the supplied v1 design with FPGA-resident planar RGB.
`g18_contract.vh`, `.h` and `.py` must be changed consistently. Run
`python3 contracts/check_contract.py` for normalized hashes and semantic checks.
The exact v1 conventions and unchanged CPU/UART interfaces are archived in
`docs/legacy_v1`; this document takes precedence for every v2 extension below.

## Global conventions

Nexys A7-100T, xc7a100tcsg324-1. One 25 MHz domain from the 100 MHz oscillator.
Active-low asynchronous reset assertion, synchronized release at board level.
Memory arrays retain data across CPU reset. Word/sample layout and UART integers
are little-endian. RTL is Verilog-2005. CPU ISA, fault semantics and instruction
fetch behaviour are unchanged. All memory reads are registered, one cycle.

## Memory map (inclusive endpoints)

| Region | First address | Last address | Bytes |
|---|---|---|---:|
| IMEM (instruction port only) | 0x00000000 | 0x00007FFF | 32768 |
| DMEM | 0x00010000 | 0x00017FFF | 32768 |
| IMG_IN | 0x00020000 | 0x00022FFF | 12288 |
| IMG_HW | 0x00024000 | 0x00026FFF | 12288 |
| IMG_SW | 0x00028000 | 0x0002AFFF | 12288 |
| ACCEL | 0x40000000 | 0x400000FF | 256 |
| UART | 0x40000100 | 0x4000010F | 16 |
| COUNTERS | 0x40000200 | 0x4000020F | 16 |
| SCRATCH | 0x40000300 | 0x4000033F | 64 |

All gaps are unmapped and return bus errors, including 0x23000–0x23FFF,
0x27000–0x27FFF and 0x2B000–0x2BFFF. Data access to IMEM is rejected.
MMIO requires aligned full-word access. Image memories support bytes, halves
and words with byte enables. CPU IMG_IN/IMG_HW requests wait through the entire
accelerator BUSY interval. IMG_SW and DMEM remain accessible.

## Image layout

64×64 samples per channel, one unsigned byte per sample. Channel planes:
R offsets 0x0000–0x0FFF, G 0x1000–0x1FFF, B 0x2000–0x2FFF.
Address = base + channel*4096 + row*64 + col. Channel=0/1/2 for R/G/B.
Gray operation uses the first 4096 bytes of each expanded image memory.
12-bit positions identify samples within a plane; 14-bit offsets identify
samples across all planes. Offsets 0x3000–0x3FFF are not allocated.
CPU words contain four consecutive samples, lowest address in bits 7:0.

## Accelerator registers

Existing offsets are unchanged: CTRL 0x00, STATUS 0x04, MODE 0x08, SHIFT 0x0C,
THRESHOLD 0x10, CYCLES 0x14, WIDTH 0x18, HEIGHT 0x1C, COEFF[k] 0x40+4*k.
**FORMAT at offset 0x20** is read/write: 0=gray, 1=RGB; reset=0.
Values above 1 are rejected with sticky ERROR and preserve the old value.
Like the other configuration registers, FORMAT is locked while BUSY.

START accepts one whole gray or RGB operation. A start/configuration write while
BUSY is rejected and flags ERROR. CYCLES counts every BUSY edge, including RGB
channel-launch intervals and Sobel luminance construction. BUSY never drops
between channels. DONE is asserted on the last output write and is sticky in
STATUS until cleared or a new valid START. Reset aborts processing and clears
BUSY/DONE/ERROR/FORMAT without erasing image memory. Partial outputs after an
aborted operation are invalid; a fresh START recomputes the entire output.

## Arithmetic

Gaussian, sharpen and custom apply the original 3×3 kernels independently to
each channel. Pixels unsigned; coefficients signed -128..127; signed 32-bit sums.
Gaussian uses arithmetic shift 4. Sharpen/custom use SHIFT 0..31. Clamp after
shifting: negative→0, above 255→255. Borders are copied unchanged.

Gray Sobel is unchanged. RGB Sobel computes on FPGA:
`Y = (77*R + 150*G + 29*B + 128) >> 8`.
The maximum pre-shift sum is 65408, fitting 16 unsigned bits. Sobel uses
Gx=[-1,0,1;-2,0,2;-1,0,1], Gy=[-1,-2,-1;0,0,0;1,2,1]. Interior output is
255 iff abs(Gx)+abs(Gy) >= THRESHOLD, otherwise 0, replicated into R/G/B.
Original RGB border samples are copied, so the border can retain colour.
CPU and accelerator construct luminance independently. Python does no filtering.

## UART protocol

115200 baud, 8N1, board divider 217 at 25 MHz. One request at a time; wait for
its complete reply. Uploads and results are planar RGB, never interleaved.

| Request | Reply |
|---|---|
| Reset | OK18 |
| P | P18! |
| T | TST1 + original six u32 fields |
| U + 4096 bytes | UOK! |
| F + nine signed coefficient bytes | FOK! |
| R + mode:u8 + shift:u8 + threshold:u16 | RES1 + original seven u32 + 4096 SW + 4096 HW bytes |
| V + 12288 planar RGB bytes | VOK2 |
| C + mode:u8 + shift:u8 + threshold:u16 | RGB2 + nine u32 + 12288 SW + 12288 HW bytes |
| Unknown command | ERR1 + u32 2 |
| Invalid mode (>3) or shift (>31) for R/C | ERR1 + u32 1; no run |

RGB2 u32 fields in order: mode, threshold, shift, software_cycles,
accelerator_cycles, accelerator_path_cycles, mismatched_RGB_pixels,
mismatched_channel_samples, driver_status. A differing RGB pixel has at least
one differing channel. Status 0 means driver success; 1 busy, 2 configuration,
3 timeout. Nonzero status invalidates the hardware result, even if stale output
bytes happen to match. Legacy RES1 field order/length is unchanged.

V only changes input storage; C chooses RGB FORMAT and runs all channels.
F updates the retained custom kernel. Repeated C commands reuse stored input.
U updates the first plane; R explicitly chooses grayscale. G/B planes are
retained but not used in grayscale. RGB processing uses whatever is currently
in all three planes, so upload V before the first intended colour run.
A partial upload must be recovered with reset and a complete fresh upload.

## Compatibility and checks

Use the rebuilt v2 firmware/initializers with v2 RTL. An old ELF or a program
that directly uses old IMG_HW=0x21000 / IMG_SW=0x22000 is incompatible.
CPU/peripheral interfaces and legacy serial command formats remain compatible.
`check_contract.py` checks map consistency and SHA256SUMS; tests check boundary
errors, no channel aliasing, lock/reset and completion semantics.
