# Scope and interface decisions

The uploaded `RV32IM_Image_System_256x256_OneCycleMUL.zip` is authoritative.
Its SHA-256 and preserved-source identities are in `stream_preserved_sources.json`.
Inspection confirmed 256×256 production geometry, five-stage RV32IM, one-cycle
MUL, 32 KiB IMEM/DMEM, three 64 KiB image banks and the Nexys A7-100T target.
The remaining old geometry claims were documentation/comment errors, not a
reason to change the implemented memory map.

- New RTL/HDL tests are Verilog-2005; software driver/callers remain C and the
  original assembly reset entry remains assembly. CPU instruction set and RTL
  pipeline/multiplier/divider are unchanged.
- Clocks remain 100 MHz oscillator -> MMCM -> 25 MHz system. UART divider is 217.
- All bus/image reads retain registered response timing. No DMA master, interrupt
  controller, CSR handling or abort register is added.
- Image arithmetic remains unsigned-byte input, signed-byte coefficients,
  arithmetic right shifts, saturation, copied borders and L1 Sobel threshold.
- Streaming internal window/results replace the folded tap interface. Public
  memory/register/serial interfaces remain external contract v1.1.
- Input and HW-output CPU ports remain locked throughout BUSY. Async work uses
  independent DMEM. No output backpressure is needed on dedicated BRAM ports;
  module input-valid gaps are supported and tested.
- Timeouts now use bounded wrap-safe cycle deltas. Timeout retains ownership;
  collect waits nonblockingly for terminal idle, or the whole SoC must be reset.
- The legacy `tb_cpu` external memory model remains 64 KiB to preserve its ISA
  fixtures; production DMEM is 32 KiB. Fabric/SoC fault tests check that boundary.
- Standalone packages are retained legacy fixtures, generally 64×64. They are not
  mixed into production sources. The original stored image fixture is deliberately
  replicated 4× in each axis by `generate_frames.py` to reproduce production data.
- Existing uploaded FPGA reports/results remain imported historical evidence.
  Only newly executed portable tests support this architecture's verification.
  Vivado/XSim, routed timing, resource usage and physical board work remain unrun.
