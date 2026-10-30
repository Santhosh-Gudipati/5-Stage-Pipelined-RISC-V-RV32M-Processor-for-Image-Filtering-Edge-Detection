# RGB controller and addressing

The filter MAC, kernel ROM, post-processing, original frame controller and CPU
pipeline are retained. `rgb_frame_controller.v` wraps the original controller.
The wrapper latches format/mode at START, adds a 2-bit channel selector to the
12-bit sample position and holds external BUSY across all three channel passes.
The input/output ports now carry 14-bit offsets. Image arrays are 3072×32-bit
words (12 KiB); CPU byte enables and the original one-clock read response remain.

## Normal RGB filters

START→LAUNCH→RUN R→LAUNCH→RUN G→LAUNCH→RUN B→IDLE.
Only the last B-plane write asserts external DONE. Each original frame pass has
4096 writes in ascending sample order, so the combined stream is 0..12287.
The multiplier/accumulator hardware is reused; RGB does not require three MAC
copies. New FORMAT writes are locked throughout the operation.

## RGB Sobel

First, PRE_R/PRE_G/PRE_B/PRE_STORE read each RGB pixel and write its luminance
into an internal 4096×8-bit synchronous RAM. All entries are overwritten before
use, including after an aborted frame. Then the original frame controller runs
three passes. Interior windows read luminance RAM; border copies read the
original sample from the selected colour plane. Consequently all interior
channels contain the same binary edge mask and borders retain original colour.

Luminance construction uses 4 clocks per pixel. Every frame pass retains the
original 12-cycle interior and 2-cycle border timing. Measured fabric-test values:

| Operation | Observed BUSY clocks | At 25 MHz |
|---|---:|---:|
| Gray filter | 46632 | 1.86528 ms |
| RGB Gaussian/sharpen/custom | 139899 | 5.59596 ms |
| RGB luminance Sobel | 156283 | 6.25132 ms |

The full CPU-on-RTL test separately measures software and configuration/polling
path intervals. Read the actual run's results; these are not board measurements.

## Firmware and display

The CPU calculates each channel in C, or constructs its own luminance image for
Sobel in a static 4 KiB DMEM array. It writes software results into IMG_SW.
It then runs the accelerator once, polls DONE, compares 12288 byte samples and
4096 RGB pixels, and returns both complete results. Python packs/unpacks planes
and displays the returned values, never applying a filter.

## Logical storage accounting

| Allocation | KiB |
|---|---:|
| Instruction memory | 32 |
| Data memory, including CPU luminance scratch | 32 |
| Three complete RGB image buffers | 36 |
| Accelerator luminance RAM | 4 |
| Total logical RAM payload | 104 |

This is payload, not a Vivado BRAM utilization report. Physical block packing,
port implementation, DSP use, LUTs and timing must be inspected after synthesis
and routed implementation. There is no DDR memory controller or VGA addition.

## Explain it during evaluation

“We keep the full RGB image in three channel planes on the FPGA. An outer
controller selects a channel and reuses our original filtering controller and
MAC. BUSY covers all three passes. For Sobel, hardware first calculates a
luminance image, then detects edges from it while retaining original borders.
The RISC-V CPU independently computes the same result, and we compare them
before sending the complete images to the laptop.”

UART transfers remain separate from compute. At 115200 8N1, uploading one RGB
image and downloading both RGB outputs requires at least 3.2 seconds of image
payload transmission. Keeping RGB resident avoids per-channel host control and
allows repeated filters without another upload; it does not reduce those bytes.
