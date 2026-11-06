# Small synthesis-compatibility patch for the streaming project

Your message shows a Vivado synthesis process crash (EXCEPTION_ACCESS_VIOLATION).
`wait_on_run synth_1` reports that failure; it is not evidence that this Tcl
command caused it. The detailed crash/run log was not supplied, so the exact
cause is unconfirmed. This is a tested RTL compatibility/workaround patch, not
a claim that Vivado synthesis or this specific crash has been reproduced here.

## Copy these files

Close Vivado. Extract this patch ZIP to a temporary folder. Back up the five
corresponding files in your existing project, then copy the patch's `rtl/` and
`scripts/` folder contents into your existing **integrated/** directory, allowing
replacement. Do not create an extra `integrated/integrated` directory.

| Relative destination beneath integrated/ | Change |
|---|---|
| `rtl/Abhishek/filter_datapath.v` | Single clocked writer for product arrays; separate resettable control/results from unreset arithmetic/tag arrays |
| `rtl/Gowtham/stream_window.v` | Separate synchronous RAM processes, explicit enables, preserved read-first latency |
| `scripts/build_fpga.tcl` | Conservative hierarchy-preserving synthesis, one run job, thread limit, saved crash diagnostics; timing/DRC gates retained |
| `scripts/stage_memory.tcl` | Apply the thread limit inside the spawned synthesis process, preserving firmware memory staging |
| `scripts/test_vivado_paths.py` | Update headless Tcl mocks/checks, including failure-log preservation and stopping after a crash |

No CPU, MUL/DIV, firmware, instruction set, image addresses, UART commands,
filter arithmetic, copied-border rule or pipeline cycle count changes.
Firmware rebuilding is unnecessary for this patch. The RAM_STYLE remains block;
this patch does not intentionally move image or line memories into LUT RAM.
Hierarchy preservation can affect optimization and resource/timing results, so
inspect the new routed reports before using a bitstream.

## Run these Vivado Tcl commands

Reopen Vivado. First save the original failure logs before resetting its run:

```tcl
if {[llength [get_projects -quiet]] > 0} {close_project}
cd {C:/Users/Santhosh Gudipati/Downloads/RV32IM_Image_System_256x256_Streaming/RV32IM_Image_System_Integrated/integrated}
file mkdir reports/vivado/original_synth_crash
foreach f [glob -nocomplain -directory build/vivado/RV32IM_Image_System.runs/synth_1 runme.log hs_err_pid*.log] {
    file copy -force $f [file join reports vivado original_synth_crash [file tail $f]]
}
source ./scripts/project.tcl
reset_run impl_1
reset_run synth_1
source ./scripts/build_fpga.tcl
```

These are Tcl-console commands, not CMD. Existing Windows path-with-spaces
handling is preserved. `launch_runs -jobs 1` limits simultaneous run jobs;
`general.maxThreads 1` in the synthesis pre-hook limits RTL synthesis threads.
They are distinct controls. `flatten_hierarchy none` preserves module boundaries.
The script still checks routed timing/DRC and stops when a run fails.

If it succeeds and prints `BITSTREAM READY`, review the reports and then run:

```tcl
source ./scripts/program.tcl
```

Your previous host CMD commands continue to work without changes.

If synthesis still crashes, attach these **small text files**:

1. `reports/vivado/original_synth_crash/hs_err_pid11648.log` (original failure).
2. The new `reports/vivado/synth_1_failure_.../runme.log` and `hs_err_pid*.log`.
3. `failure.txt` in that new folder (records the actual Vivado version).

If there is no saved failure folder, take the same files directly from
`build/vivado/RV32IM_Image_System.runs/synth_1/`. These logs distinguish a failing
RTL pass, memory/resource issue, tool-version issue or environmental problem;
the exception text alone does not. Do not keep making unrelated CPU/ISA changes.

## Verification actually executed for this patch

```sh
python3 scripts/run_tests.py filter window stream fabric async
python3 scripts/test_vivado_paths.py
```

- 5/5 targeted HDL runs, **29,217,288 checks**, all passing.
- Includes 71 complete independently checked 256×256 frames, all filter modes,
  signed arithmetic, copied borders, ordering, reset, valid gaps and real async
  firmware-on-CPU progress. Frame duration remains **65,802 clocks** and steady
  output interval remains one clock.
- 10/10 real headless Tcl tests with **mocked Vivado APIs**, including paths
  containing `Santhosh Gudipati`, partial-project recovery, pre-hook configuration,
  memory staging, failure-log saving and no implementation after a failed synth.
- CPU RTL and every delivered firmware file checked byte-identical to the
  streaming release. No firmware rebuild or new complete project ZIP generated.
- Vivado synthesis, target utilization, routed timing and physical FPGA testing
  were **not executed here**. Functional simulation cannot prove a tool crash
  has been fixed. The original 70/70 full-suite result belongs to the prior
  delivery; the counts above are the checks rerun for this patch.

`validation/` contains the executed summaries. `PATCH_REVIEW.diff` shows exact
edits; `PATCH_MANIFEST.json` gives before/after hashes for these five files.
The old release checksum files describe the unpatched release and will report
these intentional changes. Use the patch manifest to identify the updated files;
do not treat the original release manifest as proof of an unmodified patched tree.

## Suggested Git commit

Run from `RV32IM_Image_System_Integrated/` after copying and validating:

```sh
git add integrated/rtl/Abhishek/filter_datapath.v integrated/rtl/Gowtham/stream_window.v integrated/scripts/build_fpga.tcl integrated/scripts/stage_memory.tcl integrated/scripts/test_vivado_paths.py
git commit -m "Simplify streaming RTL synthesis templates and preserve crash diagnostics"
```

## Primary tool references

The synthesis settings are documented mechanisms, not a vendor-confirmed fix
for this unidentified crash:

- [AMD RTL synthesis thread control](https://docs.amd.com/r/en-US/ug901-vivado-synthesis/Multi-Threading-in-RTL-Synthesis)
- [AMD synthesis hierarchy options](https://adaptivesupport.amd.com/s/article/52257?language=en_US)
- [AMD set_param reference](https://docs.amd.com/r/2024.1-English/ug835-vivado-tcl-commands/set_param)
