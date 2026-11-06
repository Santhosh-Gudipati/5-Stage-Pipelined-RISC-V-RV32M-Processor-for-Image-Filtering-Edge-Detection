# Current streaming/nonblocking results

Executed `python3 scripts/run_all.py`: **70 passed, 0 failed**. HDL: 65
configurations, 32,279,007 checks. Native: 191 retained + 94 lifecycle assertions.
Host: 21 tests, 0 skipped. Independent ISA/math reproduction: 1,585,666 records.
Headless Tcl path handling: 9 tests. Source/clock/docs/ELF audits pass.

Accelerator 776232 -> 65802 clocks on the same workload; software unchanged at
4787195. Full UART upload/download matches every expected pixel. See
`../docs/PERFORMANCE.md` and `streaming/validation.json` for measured intervals
and scope. See `README.md` for the distinction between current and imported
historical reports. Physical/vendor implementation verification remains unrun.
