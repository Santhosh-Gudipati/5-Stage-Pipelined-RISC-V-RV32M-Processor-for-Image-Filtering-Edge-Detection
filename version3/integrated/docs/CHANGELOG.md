# Integration Change Log

All original RTL edits and new HDL files have [INTEGRATION CHANGE] comments.
No SystemVerilog conversion was necessary: all attached production HDL is .v/.vh.
Exact original-source patches are provided alongside this table.

| File | Section | What changed | Reason |
|---|---|---|---|
| rtl/top.v | New module | Instantiate the original board wrapper with memory paths | Provide one submission top without rewriting board logic |
| rtl/g18_soc.v | New module | Connect real RV32IM CPU, synchronous IMEM and real fabric | Replace the missing SoC integration boundary |
| rtl/g18_soc.v | Delayed instruction response qualification | Return zero for out-of-range fetches, with one-cycle latency preserved | Match the standalone CPU reference memory and avoid stale instruction execution |
| rtl/g18_fabric.v | New module | Wire all eight mapped slaves, controller, datapath and LEDs | Combine actual contributions using the agreed registered-read handshake |
| rtl/Nachekketh/board/nexys_a7_top.v | Parameter list | Add IMEM_FILE, DMEM_FILE and IMAGE_FILE parameters | Allow memory initialization paths to propagate through the board wrapper |
| Same file | g18_soc instantiation | Forward those three parameters | Load actual compiled C and input image in board hierarchy |
| firmware/tests/test_native.c | load_pixels | Parse hex rather than decimal pixel values | Meet the one-hex-value-per-line golden rule |
| Same file | test_scalars | Load flat hex scalar records from scalars.mem | Preserve the same five scalar expectations in the requested format |
| firmware/tests/data/* image .txt files | Data formatting | Decimal pixel values become identical hex values | Canonical golden format; numeric image content is unchanged |
| firmware/tests/data/scalars.mem | Golden formatting | Replace mixed decimal/text scalars.txt with nine hex words | Canonical golden format |
| sim/tb_*.v and sim/check.vh | New verification | Common check task and readmemh comparisons; timeouts | Verify each owner and the complete C/serial system |
| sim/golden/*.mem | New serialization | Reformat supplied arithmetic/ISA/image expected values; add custom frame and protocol constants | Reuse independent supplied goldens without scanning text in Verilog |
| scripts/*.tcl | New tooling | XSim regressions, project, synth pre-hook, timing/build/program steps | Reproducible Vivado workflow; no model enters synthesis |
| scripts/*.py except native_tests.py | New tooling | Build/verify/audit/run and format helpers | Reproducible executed evidence |

All other owned implementation files, production C firmware, host utility,
contracts, constraints and reference models are unchanged. Full unchanged lists
are in UNCHANGED_FILES.md. Original archive/source hashes are included.

No address-map conflict or port rename was needed. The material inconsistency
is the legacy CPU test environment's 64 KiB RAM versus the contracted 32 KiB SoC
RAM. The two are explicitly separated in ASSUMPTIONS.md and tested accordingly.
