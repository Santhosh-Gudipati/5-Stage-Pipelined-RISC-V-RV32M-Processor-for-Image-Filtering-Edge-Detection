# Explicit interface decisions and scope

1. All five supplied g18_contract.vh, g18_contract.h and interface Markdown files
   are identical. Contract G18-IF v1.0 is authoritative. This is a different
   source family from the earlier .sv packages in the conversation.
2. Real board oscillator is 100 MHz; the supplied MMCM generates 25 MHz. The
   system is not 1 MHz. UART divider remains 217 (about 115207 baud, +0.0064%).
3. All real blocks use common 25 MHz clk and active-low rst_n. Reset asserts
   asynchronously and releases through the owner's three-stage synchronizer.
4. CPU and slave reads return their registered word in the cycle AFTER request
   acceptance. The response-selection register inside soc_interconnect is
   essential and is preserved. No combinational-response adapter is inserted.
5. CPU checks alignment. The interconnect rejects partial MMIO byte enables;
   individual MMIO slaves have no error port. Invalid accelerator configuration
   is communicated by the sticky STATUS.ERROR flag, not by dbus_err.
6. Real DMEM is 32 KiB at 0x10000..0x17fff. The legacy standalone CPU model and
   its memory.S test use 64 KiB through 0x1ffff. To preserve those working
   architectural goldens, tb_cpu is explicitly a 64 KiB external verification
   environment. The integrated fabric test checks the contracted 32 KiB bound
   and rejects 0x18000. There is no silent expansion of SoC memory.
7. The filter tap interface has no ready signal. It accepts every valid tap;
   frame_controller uses the datapath's real fixed-latency result. All four
   modes and copied borders are verified with the real controller/datapath.
8. acc_busy locks BOTH input and hardware-output CPU ports. Software output
   and data RAM remain accessible. START is accepted combinationally at the
   register write edge and the controller asserts busy from that edge.
9. Outside the 32 KiB instruction region, the registered instruction response
   is explicitly zero, matching the supplied CPU reference memory. This produces
   the CPU's illegal-instruction fault instead of executing stale BRAM output.
   Added real-SoC fault tests cover this and the 32 KiB data boundary.
10. Images are unsigned bytes; each coefficient is a signed 8-bit value. Firmware
   writes coefficients sign-extended to 32 bits. The 72-bit packed bus retains
   tap k in bits 8k+7:8k. Saturation and arithmetic shifts are unchanged.
11. UART and laptop protocol are preserved. Models and blackboxes from the
    old board package are excluded from synthesis. Only portable clock primitive
    models are used for Verilator; XSim uses AMD UNISIM for the board test.
12. Instruction/data/image initializers are real files. Firmware initialization
    is staged by a synthesis pre-hook into the actual run directory. Reset
    clears .bss and hardware state; it preserves BRAM contents as in the originals.
13. C algorithms use the original supported inputs; image_mean's runtime divisor
    is positive. The demonstration dot inputs fit signed 32-bit accumulation.
    Hardware M corner cases are tested independently, including overflow and zero
    divisors. No unrequested software API redesign is included.
14. Vivado is unavailable in this environment. XSim execution, routed timing,
    utilization on the target, bitstream generation and physical observation
    are explicitly NOT RUN here. Executable HDL simulation is real Verilator
    simulation, including actual compiled C execution on the actual CPU RTL.
