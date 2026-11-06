# Streaming accelerator architecture

The authoritative uploaded production design already used 256×256 8-bit images,
RV32IM and the one-cycle CPU multiplier. Previously the controller selected nine
neighbor addresses per interior pixel, sent one tap at a time to two scalar
MACs (sum/Gx and Gy), waited for postprocessing, then wrote a pixel. Interior
pixels cost 12 clocks; copied borders cost 2. Its measured duration was
`254*254*12 + 1020*2 = 776232` busy clocks. This describes the uploaded baseline,
not the new controller.

The new production dataflow is:

```mermaid
flowchart TD
    A[Sequential frame controller] --> B[Input image BRAM]
    B --> C[Two row buffers and sliding window]
    C --> D[Parallel products and pipelined sum trees]
    D --> E[Postprocessing or copied border]
    E --> F[Output image BRAM]
    F -. Final write completes frame .-> A
    G[Configuration registers] --> D
```

`frame_controller` issues one address per clock, 0..65535 exactly once. Input
BRAM has a registered read and byte-lane selection. `read_pending` aligns the
returned byte; it is consumed on the following edge. After the last real byte,
the controller supplies 257 internal zero tokens. These are drain tokens, not
extra image reads or output pixels.

`stream_window` uses two 256-byte synchronous row memories, 512 bytes total,
plus horizontal shift registers and tags. Row 1 is read-first and overwritten
with the new pixel. Row 2 receives the previous row-1 read on the following
clock through a separate write address. This accounts for synchronous RAM;
there is no combinational RAM-read assumption. Memory arrays are not reset.
Read-valid and coordinate warm-up logic prevent stale rows from affecting a
new frame, including a restart after reset.

For raster token index `t`, the output centre is `t - WIDTH - 1`. No candidate
is emitted until that centre is nonnegative. The 3×3 flattened bus uses byte k
for tap k, in row-major order. For an interior pixel, the three rows and columns
are exactly its mathematical neighborhood. At the left/right boundary, the
horizontal shift history crosses a row; **only border-tagged windows** see this
history, and their arithmetic is discarded. Their correctly delayed centre
byte is copied. This gives continuous row-major output without row-end bubbles.
The zero drain tokens carry the remaining right/bottom border centres through
that same path. Exactly 65,536 windows/results/writes occur.

## Arithmetic and timing

Nine X products and the fixed-coefficient Y products are computed in parallel.
Fixed Gaussian/sharpen/Sobel coefficients use signed shifts/adds; custom X uses
nine signed products. No multiplier is shared with the CPU. `filter_mac.v`
remains a reusable legacy scalar primitive; it is no longer instantiated in
the production datapath. `filter_kernel_rom` and `filter_postproc` keep their
original numerical rules. Coefficient, mode and postprocessing meaning do not
change; Gx/Gy are calculated simultaneously.

| Stage | Registered result | Signed width |
|---|---|---:|
| 0 | Nine products per gradient | 17 |
| 1 | Four pair sums and ninth product | 18 |
| 2 | Two partial sums and ninth product | 19 |
| 3 | Sum of first eight products and ninth | 20 |
| 4 | Complete sum | 21 |
| 5 | Postprocessed byte or copied centre | 8 output; debug sums sign-extended to 32 |

Unsigned input pixels are zero-extended before signed multiplication. Custom
coefficients are signed bytes. The worst absolute nine-product bound is
293,760, safely within the tree widths. Arithmetic shift, clamping, Gaussian's
fixed shift of 4 and Sobel `abs(Gx)+abs(Gy) >= threshold` are unchanged. Border,
centre, output address, mode, shift and threshold tags move with valid data.

If a window is sampled at edge t, stage-5 outputs are valid after edge t+5,
and output RAM writes them at edge t+6. Each stage can accept work every clock.
Window RAM/read alignment adds two registers before these six stages.

Let the accepted START edge be 0, N = WIDTH². First image read is edge 1,
first returned byte is consumed at edge 2. First output is **edge WIDTH+11**;
last output is **edge N+WIDTH+10**. Production measurements: first write 267,
last write 65,802; every intervening edge writes one pixel. The first interior
output (row 1, column 1) writes at edge 524. Top-row copying allows output
before all nine samples of the first interior window are available.

`acc_done` is qualified with the final output write request. At that edge,
BRAM writes the final byte, the register bank latches sticky DONE and counts
the final busy cycle, and the controller drops BUSY. Input/HW-output CPU locks
remain active until this edge. DONE is never asserted just because input reads
are complete. Configuration remains locked by the unchanged register bank.

## Control limits and compatibility

Input-valid gaps are supported by the window/arithmetic modules and verified.
Production's dedicated BRAM ports never backpressure; no `ready` port exists.
Do not connect a stalling consumer without adding an elastic handshake that
holds all data/tags/counters together. This delivery does not claim support
for an interface it does not implement.

Global reset flushes valid/control and aborts the current frame. Image BRAM
retains its contents, so a partly written output is invalid until the next full
frame. New-frame warm-up makes line-memory clearing unnecessary. Repeated
frames, reset during output, pending-read reset and gapped tokens are tested.

The CPU-facing image map, register offsets and UART byte ordering stay the same.
The internal tap-stream interface is replaced with a 72-bit complete-window
interface and tagged results; all production wiring and tests use it. Standalone
legacy packages retain their old tap interfaces and are not interchangeable
with the production controller/datapath. External contract version stays v1.1;
its internal-interface documentation is revised for streaming.
