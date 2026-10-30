# Remaining Vivado and board checks

Portable simulation results are documented in reports/RESULTS.md. Vivado/XSim,
synthesis, implementation, actual BRAM inference/resource use, routed timing,
bitstream generation and physical board testing are NOT RUN here.

1. Use a fresh extraction of the RGB project, not an old Vivado project cache.
2. Run scripts/run_xsim.tcl; require all selected tests to pass.
3. Run scripts/build_fpga.tcl. Review hierarchical BRAM/DSP/LUT/FF utilization,
   routed setup/hold and pulse-width checks, clocks, CDC, DRC and check_timing.
4. Require setup/hold slack >=0, no unexplained unconstrained functional paths,
   no DRC errors, and no unexplained unsafe CDC. Do not relax constraints to
   hide failures. All CPU/peripheral logic remains 25 MHz.
5. After BITSTREAM READY, run scripts/program.tcl with the Nexys A7-100T
   connected through its PROG/UART USB port.
6. LD14 should show lock/reset release and LD15 heartbeat. LD2 indicates firmware
   ready. CPU fault/halt LEDs and UART overflow must stay clear.
7. Run host ping/tests, a grayscale run, RGB --mode all, RGB identity custom and
   signed custom. Require FPGA and laptop pixel/channel mismatch counts zero.
8. Repeat after CPU_RESETN. Reset preserves image BRAM; a partial/aborted run is
   invalid until a complete new run. Reprogram after power cycling; this workflow
   does not program configuration flash.

Clock/pins remain the supplied ones: E3 oscillator; C12 active-low CPU reset;
C4 laptop-to-FPGA UART; D4 FPGA-to-laptop UART. No VGA pins were added.
