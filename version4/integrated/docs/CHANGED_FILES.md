# Exact changes from the uploaded project

Baseline: user's complete `RV32IM_Image_System_256x256_OneCycleMUL.zip`, SHA-256
`73ef9f353f76137746cfc4ed32278d7fd8852650f514db04148d93cc405eee79`. Compare against bytes inside that ZIP, not against
older workspaces or regenerated baseline logs. Only listed added/modified files
are in the changed-files payload. All paths below are repository-relative.

CPU RTL (including MUL/DIV), filter math, map, UART protocol and image ordering
are preserved. Four reusable/register RTL files change comments only, enforced
by a comment-stripped semantic hash audit. Arithmetic golden images are unchanged.

## Suggested commits

From the `RV32IM_Image_System_Integrated` repository root, after reviewing changes:

```sh
git add --pathspec-from-file=integrated/docs/commit_driver.txt
git diff --cached --stat
git commit -m "Add nonblocking accelerator lifecycle and cycle-based timeout recovery"
git add --pathspec-from-file=integrated/docs/commit_streaming.txt
git diff --cached --stat
git commit -m "Stream 3x3 filtering through line buffers and pipelined arithmetic"
```

These are practical source groups; the reported complete regression applies to
the final combined tree. Run it after both commits. Driver timeout units change
from poll iterations to cycles; `accel_run` retains its function signature.
The production image dimensions and CPU multiplier were already upgraded in
the uploaded baseline and are not changed again here.

Count: 200 added/modified files, including current test logs,
rebuilt firmware, documentation and checksum/staging manifests. No source is
removed. Git metadata, build/cache directories and generated simulator/bitstream
artifacts are excluded from delivery; exact baseline exclusions appear in the
changed-archive manifest.

| File | Status | Change |
|---|---|---|
| `README.md` | Modified | Update current production documentation, commands, architecture or historical-evidence labeling. |
| `RELEASE_SHA256SUMS` | Added | Refresh checksum manifest for the files covered; no functional change. |
| `integrated/README.md` | Modified | Update current production documentation, commands, architecture or historical-evidence labeling. |
| `integrated/SHA256SUMS` | Modified | Refresh checksum manifest for the files covered; no functional change. |
| `integrated/contracts/G18_INTERFACE_CONTRACT.md` | Modified | Document streaming internal ports/timing; preserve v1.1 external addresses/registers/protocol. |
| `integrated/contracts/SHA256SUMS` | Modified | Refresh checksum manifest for the files covered; no functional change. |
| `integrated/docs/ASSUMPTIONS.md` | Modified | Update current production documentation, commands, architecture or historical-evidence labeling. |
| `integrated/docs/ASYNC_DRIVER.md` | Added | Update current production documentation, commands, architecture or historical-evidence labeling. |
| `integrated/docs/CHANGED_FILES.md` | Modified | Exact added/modified manifest and per-file explanations for this upload-to-final upgrade. |
| `integrated/docs/CHANGED_FILES_FULL_CODE.md` | Modified | Update current production documentation, commands, architecture or historical-evidence labeling. |
| `integrated/docs/CHANGELOG.md` | Modified | Update current production documentation, commands, architecture or historical-evidence labeling. |
| `integrated/docs/DOCUMENTATION_AUDIT.md` | Added | Update current production documentation, commands, architecture or historical-evidence labeling. |
| `integrated/docs/FIRMWARE.md` | Modified | Update current production documentation, commands, architecture or historical-evidence labeling. |
| `integrated/docs/MUL_UPGRADE.md` | Modified | Update current production documentation, commands, architecture or historical-evidence labeling. |
| `integrated/docs/PERFORMANCE.md` | Added | Update current production documentation, commands, architecture or historical-evidence labeling. |
| `integrated/docs/README.md` | Modified | Update current production documentation, commands, architecture or historical-evidence labeling. |
| `integrated/docs/SOURCES.md` | Modified | Update current production documentation, commands, architecture or historical-evidence labeling. |
| `integrated/docs/STREAMING_ARCHITECTURE.md` | Added | Update current production documentation, commands, architecture or historical-evidence labeling. |
| `integrated/docs/TESTING.md` | Modified | Update current production documentation, commands, architecture or historical-evidence labeling. |
| `integrated/docs/TIMING_AND_BOARD.md` | Modified | Update current production documentation, commands, architecture or historical-evidence labeling. |
| `integrated/docs/UNCHANGED_FILES.md` | Modified | Regenerate exact unchanged source list against uploaded ZIP, replacing stale preservation claims. |
| `integrated/docs/UPGRADE_GUIDE.md` | Modified | Update current production documentation, commands, architecture or historical-evidence labeling. |
| `integrated/docs/commit_driver.txt` | Added | Exact repository-relative staging list for nonblocking driver/build work. |
| `integrated/docs/commit_streaming.txt` | Added | Exact repository-relative staging list for streaming RTL/integration/validation/docs. |
| `integrated/docs/contributions/Abhishek.md` | Modified | Update current production documentation, commands, architecture or historical-evidence labeling. |
| `integrated/docs/contributions/Gowtham.md` | Modified | Update current production documentation, commands, architecture or historical-evidence labeling. |
| `integrated/docs/contributions/Nachekketh.md` | Modified | Update current production documentation, commands, architecture or historical-evidence labeling. |
| `integrated/docs/contributions/Santhosh.md` | Modified | Update current production documentation, commands, architecture or historical-evidence labeling. |
| `integrated/docs/contributions/Srinivas.md` | Modified | Update current production documentation, commands, architecture or historical-evidence labeling. |
| `integrated/docs/stream_preserved_sources.json` | Added | Record authoritative uploaded ZIP identity, unchanged source hashes and comment-only semantic hashes. |
| `integrated/firmware/driver_timing_addr.mem` | Added | Rebuilt corresponding RV32IM firmware/initialization data (timing-symbol files are simulation-only). |
| `integrated/firmware/examples/async/dmem.mem` | Added | Rebuilt corresponding RV32IM firmware/initialization data (timing-symbol files are simulation-only). |
| `integrated/firmware/examples/async/driver_timing_addr.mem` | Added | Rebuilt corresponding RV32IM firmware/initialization data (timing-symbol files are simulation-only). |
| `integrated/firmware/examples/async/firmware.elf` | Added | Rebuilt corresponding RV32IM firmware/initialization data (timing-symbol files are simulation-only). |
| `integrated/firmware/examples/async/imem.mem` | Added | Rebuilt corresponding RV32IM firmware/initialization data (timing-symbol files are simulation-only). |
| `integrated/firmware/examples/async_main.c` | Added | Add separate independent-DMEM-work example; preserve production UART application. |
| `integrated/firmware/firmware.elf` | Modified | Rebuilt corresponding RV32IM firmware/initialization data (timing-symbol files are simulation-only). |
| `integrated/firmware/imem.mem` | Modified | Rebuilt corresponding RV32IM firmware/initialization data (timing-symbol files are simulation-only). |
| `integrated/firmware/include/accel_driver.h` | Modified | Declare lifecycle/results/timing fields and document ownership, timeout units and recovery. |
| `integrated/firmware/src/accel_driver.c` | Modified | Implement single-owner asynchronous lifecycle, bounded elapsed timeout, sticky errors, safe collection and blocking wrapper. |
| `integrated/firmware/src/measure.c` | Modified | Retain blocking benchmark, use elapsed cycle budget and initialize extended timing. |
| `integrated/firmware/tests/native_platform.c` | Modified | Add deterministic MMIO/counter/error controls for lifecycle tests; retain existing protocol model. |
| `integrated/firmware/tests/native_platform.h` | Modified | Declare lifecycle-test counters and rejection controls. |
| `integrated/firmware/tests/test_async_driver.c` | Added | Add 94 independent assertions for bounded calls, errors, ownership, wrap, timeout and compatibility. |
| `integrated/firmware/tests/test_native.c` | Modified | Update mocked cycle value and explicitly recover/collect after timeout. |
| `integrated/host/sim_endpoint.py` | Modified | Comments only: label placeholder timings as historical test data, not measurements. |
| `integrated/output_256/README.md` | Added | Update current production documentation, commands, architecture or historical-evidence labeling. |
| `integrated/reference/filter_oracle.py` | Modified | Docstring only: distinguish legacy 64×64 defaults from explicit production dimensions. |
| `integrated/reports/FINAL_RESULTS.txt` | Modified | Current test/build/provenance summary or explicit scope label for retained historical evidence. |
| `integrated/reports/README.md` | Modified | Current test/build/provenance summary or explicit scope label for retained historical evidence. |
| `integrated/reports/RESULTS.md` | Modified | Current test/build/provenance summary or explicit scope label for retained historical evidence. |
| `integrated/reports/all_tests_actual.log` | Modified | Current test/build/provenance summary or explicit scope label for retained historical evidence. |
| `integrated/reports/async_firmware_build.log` | Added | Current test/build/provenance summary or explicit scope label for retained historical evidence. |
| `integrated/reports/async_firmware_provenance.json` | Added | Current test/build/provenance summary or explicit scope label for retained historical evidence. |
| `integrated/reports/documentation_actual.log` | Added | Current test/build/provenance summary or explicit scope label for retained historical evidence. |
| `integrated/reports/executed/async.log` | Added | Fresh executed regression/build evidence for async. |
| `integrated/reports/executed/board.log` | Modified | Fresh executed regression/build evidence for board. |
| `integrated/reports/executed/compile_async.log` | Added | Fresh executed regression/build evidence for compile_async. |
| `integrated/reports/executed/compile_board.log` | Modified | Fresh executed regression/build evidence for compile_board. |
| `integrated/reports/executed/compile_cpu.log` | Modified | Fresh executed regression/build evidence for compile_cpu. |
| `integrated/reports/executed/compile_fabric.log` | Modified | Fresh executed regression/build evidence for compile_fabric. |
| `integrated/reports/executed/compile_filter.log` | Modified | Fresh executed regression/build evidence for compile_filter. |
| `integrated/reports/executed/compile_muldiv.log` | Modified | Fresh executed regression/build evidence for compile_muldiv. |
| `integrated/reports/executed/compile_neighbors.log` | Modified | Fresh executed regression/build evidence for compile_neighbors. |
| `integrated/reports/executed/compile_soc_fault.log` | Modified | Fresh executed regression/build evidence for compile_soc_fault. |
| `integrated/reports/executed/compile_stream.log` | Added | Fresh executed regression/build evidence for compile_stream. |
| `integrated/reports/executed/compile_system.log` | Modified | Fresh executed regression/build evidence for compile_system. |
| `integrated/reports/executed/compile_window.log` | Added | Fresh executed regression/build evidence for compile_window. |
| `integrated/reports/executed/cpu_PROG_arith_WAIT_0.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_arith_WAIT_0. |
| `integrated/reports/executed/cpu_PROG_arith_WAIT_3.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_arith_WAIT_3. |
| `integrated/reports/executed/cpu_PROG_branches_WAIT_0.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_branches_WAIT_0. |
| `integrated/reports/executed/cpu_PROG_branches_WAIT_3.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_branches_WAIT_3. |
| `integrated/reports/executed/cpu_PROG_fault_bus_after_div_WAIT_0.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_fault_bus_after_div_WAIT_0. |
| `integrated/reports/executed/cpu_PROG_fault_bus_after_div_WAIT_3.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_fault_bus_after_div_WAIT_3. |
| `integrated/reports/executed/cpu_PROG_fault_bus_load_WAIT_0.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_fault_bus_load_WAIT_0. |
| `integrated/reports/executed/cpu_PROG_fault_bus_load_WAIT_3.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_fault_bus_load_WAIT_3. |
| `integrated/reports/executed/cpu_PROG_fault_bus_store_WAIT_0.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_fault_bus_store_WAIT_0. |
| `integrated/reports/executed/cpu_PROG_fault_bus_store_WAIT_3.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_fault_bus_store_WAIT_3. |
| `integrated/reports/executed/cpu_PROG_fault_ebreak_WAIT_0.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_fault_ebreak_WAIT_0. |
| `integrated/reports/executed/cpu_PROG_fault_ebreak_WAIT_3.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_fault_ebreak_WAIT_3. |
| `integrated/reports/executed/cpu_PROG_fault_ecall_WAIT_0.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_fault_ecall_WAIT_0. |
| `integrated/reports/executed/cpu_PROG_fault_ecall_WAIT_3.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_fault_ecall_WAIT_3. |
| `integrated/reports/executed/cpu_PROG_fault_illegal_after_load_WAIT_0.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_fault_illegal_after_load_WAIT_0. |
| `integrated/reports/executed/cpu_PROG_fault_illegal_after_load_WAIT_3.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_fault_illegal_after_load_WAIT_3. |
| `integrated/reports/executed/cpu_PROG_fault_illegal_branch_WAIT_0.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_fault_illegal_branch_WAIT_0. |
| `integrated/reports/executed/cpu_PROG_fault_illegal_branch_WAIT_3.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_fault_illegal_branch_WAIT_3. |
| `integrated/reports/executed/cpu_PROG_fault_illegal_csr_WAIT_0.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_fault_illegal_csr_WAIT_0. |
| `integrated/reports/executed/cpu_PROG_fault_illegal_csr_WAIT_3.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_fault_illegal_csr_WAIT_3. |
| `integrated/reports/executed/cpu_PROG_fault_illegal_fencei_WAIT_0.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_fault_illegal_fencei_WAIT_0. |
| `integrated/reports/executed/cpu_PROG_fault_illegal_fencei_WAIT_3.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_fault_illegal_fencei_WAIT_3. |
| `integrated/reports/executed/cpu_PROG_fault_illegal_funct7_WAIT_0.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_fault_illegal_funct7_WAIT_0. |
| `integrated/reports/executed/cpu_PROG_fault_illegal_funct7_WAIT_3.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_fault_illegal_funct7_WAIT_3. |
| `integrated/reports/executed/cpu_PROG_fault_illegal_load_WAIT_0.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_fault_illegal_load_WAIT_0. |
| `integrated/reports/executed/cpu_PROG_fault_illegal_load_WAIT_3.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_fault_illegal_load_WAIT_3. |
| `integrated/reports/executed/cpu_PROG_fault_illegal_slli_WAIT_0.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_fault_illegal_slli_WAIT_0. |
| `integrated/reports/executed/cpu_PROG_fault_illegal_slli_WAIT_3.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_fault_illegal_slli_WAIT_3. |
| `integrated/reports/executed/cpu_PROG_fault_illegal_zero_WAIT_0.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_fault_illegal_zero_WAIT_0. |
| `integrated/reports/executed/cpu_PROG_fault_illegal_zero_WAIT_3.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_fault_illegal_zero_WAIT_3. |
| `integrated/reports/executed/cpu_PROG_fault_load_then_illegal_use_WAIT_0.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_fault_load_then_illegal_use_WAIT_0. |
| `integrated/reports/executed/cpu_PROG_fault_load_then_illegal_use_WAIT_3.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_fault_load_then_illegal_use_WAIT_3. |
| `integrated/reports/executed/cpu_PROG_fault_misaligned_branch_WAIT_0.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_fault_misaligned_branch_WAIT_0. |
| `integrated/reports/executed/cpu_PROG_fault_misaligned_branch_WAIT_3.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_fault_misaligned_branch_WAIT_3. |
| `integrated/reports/executed/cpu_PROG_fault_misaligned_jal_WAIT_0.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_fault_misaligned_jal_WAIT_0. |
| `integrated/reports/executed/cpu_PROG_fault_misaligned_jal_WAIT_3.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_fault_misaligned_jal_WAIT_3. |
| `integrated/reports/executed/cpu_PROG_fault_misaligned_jalr_WAIT_0.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_fault_misaligned_jalr_WAIT_0. |
| `integrated/reports/executed/cpu_PROG_fault_misaligned_jalr_WAIT_3.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_fault_misaligned_jalr_WAIT_3. |
| `integrated/reports/executed/cpu_PROG_fault_misaligned_lh_WAIT_0.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_fault_misaligned_lh_WAIT_0. |
| `integrated/reports/executed/cpu_PROG_fault_misaligned_lh_WAIT_3.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_fault_misaligned_lh_WAIT_3. |
| `integrated/reports/executed/cpu_PROG_fault_misaligned_lw_WAIT_0.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_fault_misaligned_lw_WAIT_0. |
| `integrated/reports/executed/cpu_PROG_fault_misaligned_lw_WAIT_3.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_fault_misaligned_lw_WAIT_3. |
| `integrated/reports/executed/cpu_PROG_fault_misaligned_sh_WAIT_0.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_fault_misaligned_sh_WAIT_0. |
| `integrated/reports/executed/cpu_PROG_fault_misaligned_sh_WAIT_3.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_fault_misaligned_sh_WAIT_3. |
| `integrated/reports/executed/cpu_PROG_fault_misaligned_sw_WAIT_0.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_fault_misaligned_sw_WAIT_0. |
| `integrated/reports/executed/cpu_PROG_fault_misaligned_sw_WAIT_3.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_fault_misaligned_sw_WAIT_3. |
| `integrated/reports/executed/cpu_PROG_hazards_WAIT_0.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_hazards_WAIT_0. |
| `integrated/reports/executed/cpu_PROG_hazards_WAIT_3.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_hazards_WAIT_3. |
| `integrated/reports/executed/cpu_PROG_memory_WAIT_0.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_memory_WAIT_0. |
| `integrated/reports/executed/cpu_PROG_memory_WAIT_3.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_memory_WAIT_3. |
| `integrated/reports/executed/cpu_PROG_muldiv_WAIT_0.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_muldiv_WAIT_0. |
| `integrated/reports/executed/cpu_PROG_muldiv_WAIT_3.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_muldiv_WAIT_3. |
| `integrated/reports/executed/cpu_PROG_random_WAIT_0.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_random_WAIT_0. |
| `integrated/reports/executed/cpu_PROG_random_WAIT_3.log` | Modified | Fresh executed regression/build evidence for cpu_PROG_random_WAIT_3. |
| `integrated/reports/executed/fabric.log` | Modified | Fresh executed regression/build evidence for fabric. |
| `integrated/reports/executed/filter.log` | Modified | Fresh executed regression/build evidence for filter. |
| `integrated/reports/executed/muldiv.log` | Modified | Fresh executed regression/build evidence for muldiv. |
| `integrated/reports/executed/neighbors.log` | Modified | Fresh executed regression/build evidence for neighbors. |
| `integrated/reports/executed/results.json` | Modified | Fresh executed regression/build evidence for results. |
| `integrated/reports/executed/soc_fault_CASE_data.log` | Modified | Fresh executed regression/build evidence for soc_fault_CASE_data. |
| `integrated/reports/executed/soc_fault_CASE_fetch.log` | Modified | Fresh executed regression/build evidence for soc_fault_CASE_fetch. |
| `integrated/reports/executed/stream.log` | Added | Fresh executed regression/build evidence for stream. |
| `integrated/reports/executed/system.log` | Modified | Fresh executed regression/build evidence for system. |
| `integrated/reports/executed/window.log` | Added | Fresh executed regression/build evidence for window. |
| `integrated/reports/firmware_build.log` | Modified | Current test/build/provenance summary or explicit scope label for retained historical evidence. |
| `integrated/reports/firmware_provenance.json` | Modified | Current test/build/provenance summary or explicit scope label for retained historical evidence. |
| `integrated/reports/host_actual.log` | Modified | Current test/build/provenance summary or explicit scope label for retained historical evidence. |
| `integrated/reports/native_actual.log` | Modified | Current test/build/provenance summary or explicit scope label for retained historical evidence. |
| `integrated/reports/source_clock_audit.json` | Modified | Current test/build/provenance summary or explicit scope label for retained historical evidence. |
| `integrated/reports/streaming/VALIDATION.md` | Added | Current upgrade evidence, comparison, audit or clearly labeled preliminary build diagnostic. |
| `integrated/reports/streaming/baseline_results.json` | Added | Current upgrade evidence, comparison, audit or clearly labeled preliminary build diagnostic. |
| `integrated/reports/streaming/baseline_system.log` | Added | Current upgrade evidence, comparison, audit or clearly labeled preliminary build diagnostic. |
| `integrated/reports/streaming/baseline_transport_tb.v.txt` | Added | Current upgrade evidence, comparison, audit or clearly labeled preliminary build diagnostic. |
| `integrated/reports/streaming/complete_run.log` | Added | Current upgrade evidence, comparison, audit or clearly labeled preliminary build diagnostic. |
| `integrated/reports/streaming/legacy_reference_inventory.json` | Added | Current upgrade evidence, comparison, audit or clearly labeled preliminary build diagnostic. |
| `integrated/reports/streaming/measurements.json` | Added | Current upgrade evidence, comparison, audit or clearly labeled preliminary build diagnostic. |
| `integrated/reports/streaming/preliminary_gcc_pch_failure.log` | Added | Current upgrade evidence, comparison, audit or clearly labeled preliminary build diagnostic. |
| `integrated/reports/streaming/validation.json` | Added | Current upgrade evidence, comparison, audit or clearly labeled preliminary build diagnostic. |
| `integrated/reports/tcl_paths_actual.log` | Added | Current test/build/provenance summary or explicit scope label for retained historical evidence. |
| `integrated/reports/tools.md` | Modified | Current test/build/provenance summary or explicit scope label for retained historical evidence. |
| `integrated/reports/upgrade/VALIDATION.md` | Modified | Current test/build/provenance summary or explicit scope label for retained historical evidence. |
| `integrated/results/README.md` | Added | Update current production documentation, commands, architecture or historical-evidence labeling. |
| `integrated/rtl/Abhishek/filter_datapath.v` | Modified | Replace serial accumulation with parallel signed products and six-stage sum/postprocessing pipeline. |
| `integrated/rtl/Abhishek/filter_mac.v` | Modified | Comment only: identify retained scalar primitive; arithmetic is unchanged. |
| `integrated/rtl/Gowtham/frame_controller.v` | Modified | Replace folded tap reads with sequential requests, synchronous response tags, zero-token drain, final-write DONE. |
| `integrated/rtl/Gowtham/neighbor_addr.v` | Modified | Comment only: identify legacy reusable neighbor-address unit, no longer the production scheduler. |
| `integrated/rtl/Gowtham/stream_window.v` | Added | Add two synchronous row buffers, sliding 3×3 window, ordered centre/border tags and valid-gap/reset handling. |
| `integrated/rtl/Gowtham/word_ram.v` | Modified | Comment only: correct production software image to 64 KiB / 16384 words. |
| `integrated/rtl/Srinivas/accel_regs.v` | Modified | Comment only: correct production WIDTH/HEIGHT to 256; registers/logic unchanged. |
| `integrated/rtl/g18_fabric.v` | Modified | Wire sequential pixel stream, window/border/address tags and pipelined results; external bus remains unchanged. |
| `integrated/scripts/audit_documentation.py` | Added | Check current documentation/ports and enumerate contextual legacy references. |
| `integrated/scripts/audit_sources.py` | Modified | Update explicit RTL-change allowlist; retain Verilog, pin and clock audits. |
| `integrated/scripts/build_firmware.py` | Modified | Build production/example RV32IM ELFs, verify encodings/bounds, generate matching memory/symbol files and provenance. |
| `integrated/scripts/check_upgrade.py` | Modified | Verify uploaded-baseline preservation, comment-only semantic identity and both ELF/source/initialization builds. |
| `integrated/scripts/generate_frames.py` | Modified | Preserve arithmetic fixtures, update frame-cycle expectation and include both firmware/symbol initializers. |
| `integrated/scripts/memory_files.tsv` | Modified | Refresh required initializer/golden length manifest. |
| `integrated/scripts/native_tests.py` | Modified | Compile/run both retained C regression and asynchronous lifecycle tests. |
| `integrated/scripts/rtl_files.txt` | Modified | Add stream_window to synthesis/XSim sources. |
| `integrated/scripts/run_all.py` | Modified | Add headless Tcl-path and documentation batches to the complete regression. |
| `integrated/scripts/run_tests.py` | Modified | Register window/stream/async benches; disable compiler-specific PCH inclusion for reliable GCC simulation builds. |
| `integrated/scripts/run_xsim.tcl` | Modified | Delegate compatibility entry point to the Windows-safe launcher. |
| `integrated/scripts/run_xsim_fixed.tcl` | Modified | Include new benches and correct usage comments; retain Windows response files and proper Tcl lists. |
| `integrated/scripts/test_vivado_paths.py` | Added | Restore missing 9-case headless Tcl regression for space paths, partial recovery and memory staging. |
| `integrated/scripts/verify_release.py` | Added | Add portable verification of every delivered file hash. |
| `integrated/sim/golden/frame_cycles.mem` | Modified | Change timing-only expected duration to 65802; arithmetic goldens preserved. |
| `integrated/sim/tb_async.v` | Added | Execute separate C example on real CPU/fabric and prove independent progress and exact frame output. |
| `integrated/sim/tb_fabric.v` | Modified | Reset test waits for the new window-valid interface; retain all original bus/BRAM/register/UART checks. |
| `integrated/sim/tb_filter.v` | Modified | Reuse independent arithmetic goldens with streaming rate/latency/tag/border/gap/reset checks. |
| `integrated/sim/tb_stream.v` | Added | Test 71 full production frames against direct convolution, exact ordered reads/writes and throughput. |
| `integrated/sim/tb_system.v` | Modified | Retain full UART integration and add MMIO, wait/check and end-to-end timing observations. |
| `integrated/sim/tb_window.v` | Added | Test synchronous row-window construction, valid gaps and stale-RAM reset recovery. |
| `standalone/Abhishek/README.md` | Modified | Explicitly label retained legacy fixture/contract/report scope; implementation is unchanged. |
| `standalone/Abhishek/contracts/G18_INTERFACE_CONTRACT.md` | Modified | Explicitly label retained legacy fixture/contract/report scope; implementation is unchanged. |
| `standalone/Abhishek/contracts/SHA256SUMS` | Modified | Refresh checksum manifest for the files covered; no functional change. |
| `standalone/Abhishek/reports/test_summary.md` | Modified | Explicitly label retained legacy fixture/contract/report scope; implementation is unchanged. |
| `standalone/Gowtham/README.md` | Modified | Explicitly label retained legacy fixture/contract/report scope; implementation is unchanged. |
| `standalone/Gowtham/contracts/G18_INTERFACE_CONTRACT.md` | Modified | Explicitly label retained legacy fixture/contract/report scope; implementation is unchanged. |
| `standalone/Gowtham/contracts/SHA256SUMS` | Modified | Refresh checksum manifest for the files covered; no functional change. |
| `standalone/Gowtham/reports/test_summary.md` | Modified | Explicitly label retained legacy fixture/contract/report scope; implementation is unchanged. |
| `standalone/Nachekketh/README.md` | Modified | Explicitly label retained legacy fixture/contract/report scope; implementation is unchanged. |
| `standalone/Nachekketh/contracts/G18_INTERFACE_CONTRACT.md` | Modified | Explicitly label retained legacy fixture/contract/report scope; implementation is unchanged. |
| `standalone/Nachekketh/contracts/SHA256SUMS` | Modified | Refresh checksum manifest for the files covered; no functional change. |
| `standalone/Nachekketh/reports/test_summary.md` | Modified | Explicitly label retained legacy fixture/contract/report scope; implementation is unchanged. |
| `standalone/README.md` | Added | Explicitly label retained legacy fixture/contract/report scope; implementation is unchanged. |
| `standalone/Santhosh/README.md` | Modified | Explicitly label retained legacy fixture/contract/report scope; implementation is unchanged. |
| `standalone/Santhosh/contracts/G18_INTERFACE_CONTRACT.md` | Modified | Explicitly label retained legacy fixture/contract/report scope; implementation is unchanged. |
| `standalone/Santhosh/contracts/SHA256SUMS` | Modified | Refresh checksum manifest for the files covered; no functional change. |
| `standalone/Santhosh/reports/test_summary.md` | Modified | Explicitly label retained legacy fixture/contract/report scope; implementation is unchanged. |
| `standalone/Srinivas/README.md` | Modified | Explicitly label retained legacy fixture/contract/report scope; implementation is unchanged. |
| `standalone/Srinivas/contracts/G18_INTERFACE_CONTRACT.md` | Modified | Explicitly label retained legacy fixture/contract/report scope; implementation is unchanged. |
| `standalone/Srinivas/contracts/SHA256SUMS` | Modified | Refresh checksum manifest for the files covered; no functional change. |
| `standalone/Srinivas/reports/test_summary.md` | Modified | Explicitly label retained legacy fixture/contract/report scope; implementation is unchanged. |
