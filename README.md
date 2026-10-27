# RISC-V Image Filtering and Edge Detection

A five-stage RV32IM processor with a memory-mapped image-filtering accelerator.
Each version is a separate project snapshot. Build and run commands belong to
that version; use its host tools, firmware, memory images and hardware together.

| Directory | Image format | Main change |
|---|---|---|
| [version1](version1/) | 64×64, 8-bit grayscale | First working filtering and edge-detection implementation |
| [version2](version2/) | 64×64 planar RGB | FPGA-resident RGB planes, reusable channel controller, luminance Sobel and RGB UART protocol |
| [version3](version3/) | 256×256, 8-bit grayscale | Larger frame buffers and updated host/firmware geometry |
| [version4](version4/) | 256×256, 8-bit grayscale | Line buffers and pipelined pixel streaming; nonblocking driver API |

Version folders are added progressively; a link becomes available when its
version is uploaded. Version4 is the latest optimized grayscale implementation.
See each version's README for supported commands and measured validation status.

## Version2: actual RGB implementation

`version2/` contains the uploaded RGB project contents directly: `rtl/`,
`firmware/`, `host/`, `scripts/`, and the remaining support folders. It has no
`integrated/` layer. V3/V4 retain their grayscale `integrated/` project layer.

- Each R/G/B plane contains 4,096 eight-bit samples; one image is 12,288 bytes.
- Input/HW/SW buffers occupy 12 KiB each, based at 0x00020000, 0x00024000,
  and 0x00028000 respectively. Their placement is version-specific.
- `rgb_frame_controller.v` wraps the unchanged scalar controller and reuses
  the same MAC for three channel passes. The CPU and scalar filter RTL are
  retained, rather than redesigned for RGB.
- Gaussian, sharpen and custom filtering process the three planes independently.
  Sobel forms `Y = (77*R + 150*G + 29*B + 128) >> 8`, then returns the same
  thresholded edge mask in all interior channels; original colour borders remain.
- FORMAT at accelerator offset 0x20 selects grayscale or RGB and is locked
  while BUSY. One RGB START covers the full frame; firmware does not start
  the accelerator separately for each colour.
- RGB commands `V`/`C` use `VOK2`/`RGB2` replies. Legacy grayscale `U`/`R`
  commands remain. RGB comparison distinguishes sample and pixel mismatches.

Example, from `version2/`, with the RGB firmware and bitstream programmed:

```bash
python host/g18_host.py --port COM5 ping
python host/g18_host.py --port COM5 run --image examples/rgb_input.png --color rgb --mode all --show --out results_rgb
```

Replace COM5 with the connected board's port. `--mode all` uploads RGB once
and reuses that resident input for Gaussian, sharpen and Sobel. RGB outputs
are saved in PNG/PPM. Python transfers/checks/displays returned images; it
performs no filtering. Do not mix one version's firmware, host or bitstream
with another version's memory map and payload length.

## Team responsibilities

| Member | Primary area |
|---|---|
| Gudipati Santhosh | CPU pipeline, decode, hazards, forwarding, MUL/DIV, CPU faults and verification |
| Ambati N Nachekketh | UART RTL, board clock/reset, constraints, host utility and Vivado scripts |
| Themballi Abhishek | Filter kernels, MAC/datapath, postprocessing and filter verification |
| Tadi Lakshmi Sai Srinivas | MMIO/interconnect/counters, C firmware/driver and workload comparison |
| Thotakura Gowtham Vijay Kasyap | Image memories, neighborhood/window generation and frame control |

CPU instruction support, filter arithmetic, memory maps and serial image formats
must be checked against the selected snapshot. Simulation evidence and physical
FPGA measurements are reported separately; no unperformed board test is implied.
