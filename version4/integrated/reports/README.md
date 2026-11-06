# Evidence scope

Current streaming/nonblocking execution records are `streaming/`, the freshly
executed portable `executed/` suite, `FINAL_RESULTS.txt`, `*_actual.log`, source
clock audit, and the two rebuilt firmware provenance/build reports.

`vivado/`, `xsim/`, `upgrade/`, `results/` outside this directory and other imported
logs/reports are **historical baseline/earlier-upgrade artifacts from the upload**.
They do not prove synthesis, routed timing, utilization, bitstream or physical
success of the new streaming architecture. Regenerate vendor reports with the
current RTL/ELF before treating them as current evidence. This distinction also
applies to old PASS counts, generated bitstreams and clock/resource estimates.

`streaming/baseline_system.log` is a new portable rerun of the uploaded folded
accelerator, with simulation-only transport/MMIO markers. No baseline RTL or C
was changed. Current results are summarized in `../docs/PERFORMANCE.md` and
`../docs/TESTING.md`; historical claims cannot override those limits.
