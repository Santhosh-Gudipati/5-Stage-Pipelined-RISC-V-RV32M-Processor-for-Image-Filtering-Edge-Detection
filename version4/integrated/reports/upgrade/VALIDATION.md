> **HISTORICAL GEOMETRY/MUL UPGRADE.** The measurements and unchanged-file
> claims below predate streaming. Current results are in `../streaming/`.

# Validation of this upgrade

65/65 full regressions passed: 62 HDL configurations, native C, host and golden
reproduction. HDL contains 4,056,536 checks; native C 190; host 21 with 0 skipped.
The preservation/contract/ELF consistency and source/clock audits pass.
The updated standalone CPU multiplier's 4,768 vectors also pass.

The final multiplier bench was rerun after its diagnostics were clarified;
`hdl_256_results.json` retains all 62 configurations with that latest MUL run.
All other tested implementation files are unchanged from the full-suite run.
`run_all.py` now invokes the separately validated upgrade consistency check too.

`before_results.json` and `mul1_64_results.json` are the independently executed
56-run subsets on the uploaded and multiplier-only versions respectively.
Cycle measurements are in `performance.json` and compact measured logs.

No Vivado/XSim, synthesis, routing, new FPGA timing/resource result, bitstream,
or physical-board test was produced. Older reports elsewhere are historical.
