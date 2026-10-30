# XSim time-zero watchdog correction

The user's Vivado/XSim 2025.2 log showed `RGB full system timeout` and
`$finish called at time : 0 fs`, before reset or UART startup. The original
testbench expressed 30 seconds as the large unsized delay `#30000000000`.
The watchdog has been replaced by 750,000,000 rising clock edges at 25 MHz.
The grayscale system test's five-second watchdog now uses 125,000,000 edges
instead of `#5000000000`. No synthesizable RTL or firmware was changed.

For an existing extracted copy, source `scripts/fix_xsim_timeouts.tcl` from
Vivado. It backs up and updates just those timeout expressions, is safe to run
again, and rejects unexpected file contents. Then run:

```tcl
set selected_tests {rgb_system}
source scripts/run_xsim.tcl
```

The user's RGB fabric test already passed all 1,131,117 checks in XSim. The
full XSim CPU/UART test must be retried after this fix; its success is not yet
claimed. The prior 69-run portable regression results predate this watchdog
hotfix. A bounded smoke check verifies that both corrected real testbenches
advance through reset instead of terminating at time zero.
