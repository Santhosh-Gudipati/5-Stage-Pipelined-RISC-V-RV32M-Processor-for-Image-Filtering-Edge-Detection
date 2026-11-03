# 2D Filter Kernel ROM & Datapath Accelerator Contribution Report

- **Member**: Themballi Abhishek
- **GitHub**: [@goat-19](https://github.com/goat-19)
- **Email**: a.themballi@iitg.ac.in
- **Role**: Filter Kernel ROM, Signed MAC, Postprocessing and Filter Datapath
- **Original Package**: `Abhishek_Filter_Datapath.zip`
- **Integrated Ownership**: `rtl/Abhishek/`, `sim/tb_filter.v`, `sim/tb_fabric.v` (datapath portion), `results/`

---

## 1. Subsystem Architecture & Responsibilities

The image filtering datapath executes high-throughput 2D spatial convolution over a 3x3 pixel window with zero CPU overhead during processing.

### Modules Implemented:
1. **Filter Kernel ROM (`filter_kernel_rom.v`)**:
   - Built-in coefficient sets for Gaussian blur (low-pass smoothing), sharpen (high-pass edge enhancement), and Sobel (gradient detection Gx and Gy).
   - Programmable custom coefficient registers allowing dynamic user-defined 3x3 filter kernels.
   - 9 signed tap coefficients delivered in lockstep with the frame controller traversal.
2. **Signed Multiply-Accumulate Lane (`filter_mac.v`)**:
   - Pipelined unsigned 8-bit pixel by signed 9-bit coefficient multiplication.
   - 24-bit accumulator preventing overflow during 9-tap summation.
   - Dual-lane architecture supporting concurrent horizontal and vertical Sobel gradient computation.
3. **Postprocessing Unit (`filter_postproc.v`)**:
   - Configurable arithmetic right shift for normalization (e.g. `>> 4` for Gaussian).
   - Hard saturation clamping to [0, 255] for 8-bit output pixels.
   - Sobel gradient magnitude combination: `|Gx| + |Gy|` with programmable edge thresholding.
4. **Complete Dual-Lane Datapath (`filter_datapath.v`)**:
   - Coordinates kernel ROM lookup, MAC execution, last-tap detection, postprocessing, and result latching.
   - Guaranteed fixed latency of 2 clock cycles after arrival of the 9th tap.

---

## 2. Verification & Validation Evidence

- **Kernel ROM Test**: 477 test cases verifying all taps across Gaussian, sharpen, Sobel Gx/Gy, and custom modes. Result: **PASS** (`tb_filter_kernel_rom.v`).
- **Postprocessor Test**: 14,636 vectors covering arithmetic right shifts, saturation limits (0 and 255), and Sobel threshold boundaries. Result: **PASS** (`tb_filter_postproc.v`).
- **Datapath Window Timing Regression**: 4,623 window patterns tested under continuous and bursting input streams. Result: **PASS** (`tb_filter_datapath.v`).
- **FPGA Hardware Verification**: Three complete 64x64 images processed on the Nexys A7 FPGA (Gaussian, Sharpen, Sobel). Zero pixel mismatches between hardware output and software golden oracle (`results/results.json`).
