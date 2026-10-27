# Actual executed verification results

| Check group | Runs | Result |
|---|---:|---|
| RV32M arithmetic | 1 | PASS |
| Filter arithmetic/postprocess | 1 | PASS |
| CPU programs and wait-state variants | 54 | PASS |
| Exhaustive neighbor addresses | 1 | PASS |
| Real peripheral/accelerator fabric | 1 | PASS |
| C firmware on real CPU with UART image transfer | 1 | PASS |
| Complete board hierarchy/clock/reset simulation | 1 | PASS |
| Actual SoC memory-boundary faults | 2 | PASS |
| Native C regression (190 checks) | 1 | PASS |
| Host regression (21 test cases) | 1 | PASS |
| Independent golden reproduction (541186 values/records) | 1 | PASS |

**Total tests: 65, Passed: 65, Failed: 0.**

The 62 HDL runs contain 1,167,870 individual checks. Every successful HDL run
prints its actual counts; logs are retained under reports/executed. The native
and host checks and golden reproduction have their own actual logs.

Full-system simulation measured boot=1,250,336 clocks, custom software=357,319
clocks, accelerator body=46,632 clocks, accelerator path=46,695 clocks and
zero differing pixels. These are simulation-cycle measurements for one case.

NOT RUN: Vivado/XSim, target synthesis/implementation, routed static timing,
bitstream generation, physical programming and board observation. Current
Vivado scripts are syntax/documentation checked but not executed here.

Portable board simulation uses two labelled primitive models. XSim instead
uses real AMD UNISIM. Simulation models are absent from the synthesis file list.

Compile logs retain owner width/index warnings. No errors were ignored; the
runner requires a nonzero check count, zero failures and successful process exit.
The common checker rejects X/Z values and preflight rejects missing/truncated
memory files. No PASS is substituted if a required tool is absent.
