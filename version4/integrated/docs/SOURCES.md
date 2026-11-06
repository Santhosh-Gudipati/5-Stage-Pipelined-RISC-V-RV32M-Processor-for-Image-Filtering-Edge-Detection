# Source documents used

- RISC-V official M extension specification, version 2.0:
  https://docs.riscv.org/reference/isa/v20260120/unpriv/m-st-ext.html
  Division by zero returns an all-ones quotient and the original dividend
  as remainder. INT_MIN / -1 returns INT_MIN with remainder zero.
- Digilent official Nexys A7-100T master pin file:
  https://github.com/Digilent/digilent-xdc/blob/master/Nexys-A7-100T-Master.xdc
- AMD UG900: batch simulation and executable options:
  https://docs.amd.com/r/en-US/ug900-vivado-logic-simulation/Running-the-Vivado-Simulator-in-Batch-Mode
  https://docs.amd.com/r/en-US/ug900-vivado-logic-simulation/xsim-Executable-Options
- AMD UG894: synthesis pre-hooks and run-directory semantics:
  https://docs.amd.com/r/2024.1-English/ug894-vivado-tcl-scripting/Defining-Tcl-Hook-Scripts
- AMD UG835: timing and clock reporting:
  https://docs.amd.com/r/en-US/ug835-vivado-tcl-commands/report_clock_networks
  https://docs.amd.com/r/en-US/ug835-vivado-tcl-commands/report_pulse_width

The authoritative source for this delivery is the user's complete uploaded
256×256 one-cycle-MUL project ZIP, identified by SHA-256 in
`stream_preserved_sources.json`. The earlier five-owner integration survives
as explicitly legacy standalone fixtures. Existing image/arithmetic/ISA goldens
were retained and independently reproduced. New full-frame expectations use a
direct integer convolution, not output captured from the RTL being tested.
The references above are background documentation, not evidence that Vivado or
physical board tests were executed for this upgrade.
