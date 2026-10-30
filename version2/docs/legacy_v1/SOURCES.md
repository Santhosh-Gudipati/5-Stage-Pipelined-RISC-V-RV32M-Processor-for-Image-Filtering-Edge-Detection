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

No old combined design was attached to this integration request. Only the five
specified archives supply implementation source. Their supplied images,
arithmetic vectors and architectural reference traces were reused and independently
reproduced. Golden data are never obtained from RTL output.
