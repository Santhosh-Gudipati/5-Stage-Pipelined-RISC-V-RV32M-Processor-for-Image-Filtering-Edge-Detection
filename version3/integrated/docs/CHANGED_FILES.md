# Exact changed/new files

Paths are relative to the repository root. The numbered change archives
contain complete replacement files, a text diff for review, and an exact
`commit-files.txt` list for Git staging. Build caches and Git metadata
are excluded. No original source/test file was deleted.

Commit 1 contains **7 files**; Commit 2 contains **178 files**.
The final project differs from the uploaded project in **184 unique files**.
The source audit script changes once in each commit. Most image-size changes
below are generated fixtures or execution reports, not hardware algorithms.

## Commit 1 — single-cycle multiply

| File | Purpose |
|---|---|
| `integrated/docs/MUL_UPGRADE.md` | Multiplier explanation and measured same-workload comparison |
| `integrated/rtl/Santhosh/cpu_muldiv.v` | Parallel product registered on acceptance; same division logic |
| `integrated/scripts/audit_sources.py` | Explicit allowed changed RTL; intermediate then final allowlist |
| `integrated/sim/tb_muldiv.v` | Exact latency, original vectors, handshake/cancel/reset coverage |
| `standalone/Santhosh/README.md` | Document new latency and label old results historical |
| `standalone/Santhosh/rtl/cpu_muldiv.v` | Keep standalone CPU multiplier in sync |
| `standalone/Santhosh/sim/tb_cpu_muldiv.v` | Update both legacy multiply latency assertions to one cycle |

## Commit 2 — 256x256 platform and verification

### RTL / platform contracts

| File | Change |
|---|---|
| `integrated/contracts/G18_INTERFACE_CONTRACT.md` | Modified |
| `integrated/contracts/SHA256SUMS` | Added |
| `integrated/contracts/check_contract.py` | Modified |
| `integrated/contracts/g18_contract.h` | Modified |
| `integrated/contracts/g18_contract.py` | Modified |
| `integrated/contracts/g18_contract.vh` | Modified |
| `integrated/rtl/Gowtham/frame_controller.v` | Modified |
| `integrated/rtl/Gowtham/image_buffer.v` | Modified |
| `integrated/rtl/Gowtham/neighbor_addr.v` | Modified |
| `integrated/rtl/g18_fabric.v` | Modified |

### Firmware sources, tests and compiled images

| File | Change |
|---|---|
| `integrated/firmware/firmware.elf` | Modified |
| `integrated/firmware/imem.mem` | Modified |
| `integrated/firmware/include/platform.h` | Modified |
| `integrated/firmware/src/protocol.c` | Modified |
| `integrated/firmware/stored_image.mem` | Modified |
| `integrated/firmware/tests/data/edges_gauss_out.txt` | Modified |
| `integrated/firmware/tests/data/edges_in.txt` | Modified |
| `integrated/firmware/tests/data/edges_sharp_out.txt` | Modified |
| `integrated/firmware/tests/data/edges_sharp_shift2_out.txt` | Modified |
| `integrated/firmware/tests/data/edges_sobel_out.txt` | Modified |
| `integrated/firmware/tests/data/noise_custom_big_out.txt` | Modified |
| `integrated/firmware/tests/data/noise_custom_neg_out.txt` | Modified |
| `integrated/firmware/tests/data/noise_custom_shift31_out.txt` | Modified |
| `integrated/firmware/tests/data/noise_gauss_out.txt` | Modified |
| `integrated/firmware/tests/data/noise_in.txt` | Modified |
| `integrated/firmware/tests/data/noise_sharp_out.txt` | Modified |
| `integrated/firmware/tests/data/noise_sobel_out.txt` | Modified |
| `integrated/firmware/tests/data/noise_sobel_t0_out.txt` | Modified |
| `integrated/firmware/tests/data/noise_sobel_t2040_out.txt` | Modified |
| `integrated/firmware/tests/data/scalars.mem` | Modified |
| `integrated/firmware/tests/data/stored_gauss_out.txt` | Modified |
| `integrated/firmware/tests/data/stored_in.txt` | Modified |
| `integrated/firmware/tests/data/stored_sharp_out.txt` | Modified |
| `integrated/firmware/tests/data/stored_sobel_out.txt` | Modified |
| `integrated/firmware/tests/native_platform.c` | Modified |
| `integrated/firmware/tests/native_platform.h` | Modified |
| `integrated/firmware/tests/test_native.c` | Modified |

### Host utility

| File | Change |
|---|---|
| `integrated/host/g18_host.py` | Modified |
| `integrated/host/g18_image.py` | Modified |
| `integrated/host/tests/test_host.py` | Modified |

### Simulation, reference models and scripts

| File | Change |
|---|---|
| `integrated/reference/filter_oracle.py` | Modified |
| `integrated/scripts/audit_sources.py` | Modified again after Commit 1 |
| `integrated/scripts/check_upgrade.py` | Added |
| `integrated/scripts/generate_frames.py` | Added |
| `integrated/scripts/memory_files.tsv` | Modified |
| `integrated/scripts/prepare_golden.py` | Modified |
| `integrated/scripts/run_all.py` | Modified |
| `integrated/scripts/verify_goldens.py` | Modified |
| `integrated/sim/check.vh` | Modified |
| `integrated/sim/golden/addresses.mem` | Modified |
| `integrated/sim/golden/controls.mem` | Modified |
| `integrated/sim/golden/edges_gauss_out.mem` | Modified |
| `integrated/sim/golden/edges_in.mem` | Modified |
| `integrated/sim/golden/edges_sharp_out.mem` | Modified |
| `integrated/sim/golden/edges_sharp_shift2_out.mem` | Modified |
| `integrated/sim/golden/edges_sobel_out.mem` | Modified |
| `integrated/sim/golden/frame_cycles.mem` | Modified |
| `integrated/sim/golden/noise_custom_big_out.mem` | Modified |
| `integrated/sim/golden/noise_custom_neg_out.mem` | Modified |
| `integrated/sim/golden/noise_custom_out.mem` | Modified |
| `integrated/sim/golden/noise_custom_shift31_out.mem` | Modified |
| `integrated/sim/golden/noise_gauss_out.mem` | Modified |
| `integrated/sim/golden/noise_in.mem` | Modified |
| `integrated/sim/golden/noise_sharp_out.mem` | Modified |
| `integrated/sim/golden/noise_sobel_out.mem` | Modified |
| `integrated/sim/golden/noise_sobel_t0_out.mem` | Modified |
| `integrated/sim/golden/noise_sobel_t2040_out.mem` | Modified |
| `integrated/sim/golden/stored_custom_out.mem` | Modified |
| `integrated/sim/golden/stored_gauss_out.mem` | Modified |
| `integrated/sim/golden/stored_in.mem` | Modified |
| `integrated/sim/golden/stored_sharp_out.mem` | Modified |
| `integrated/sim/golden/stored_sobel_out.mem` | Modified |
| `integrated/sim/tb_fabric.v` | Modified |
| `integrated/sim/tb_neighbors.v` | Modified |
| `integrated/sim/tb_system.v` | Modified |

### Documentation

| File | Change |
|---|---|
| `README.md` | Modified |
| `integrated/README.md` | Modified |
| `integrated/docs/CHANGED_FILES.md` | Added |
| `integrated/docs/README.md` | Added |
| `integrated/docs/TESTING.md` | Modified |
| `integrated/docs/UPGRADE_GUIDE.md` | Added |
| `integrated/docs/upgrade_preserved_sources.json` | Added |

### Current verification reports

| File | Change |
|---|---|
| `integrated/reports/README.md` | Added |
| `integrated/reports/all_tests_actual.log` | Modified |
| `integrated/reports/executed/board.log` | Modified |
| `integrated/reports/executed/compile_board.log` | Modified |
| `integrated/reports/executed/compile_cpu.log` | Modified |
| `integrated/reports/executed/compile_fabric.log` | Modified |
| `integrated/reports/executed/compile_filter.log` | Modified |
| `integrated/reports/executed/compile_muldiv.log` | Modified |
| `integrated/reports/executed/compile_neighbors.log` | Modified |
| `integrated/reports/executed/compile_soc_fault.log` | Modified |
| `integrated/reports/executed/compile_system.log` | Modified |
| `integrated/reports/executed/cpu_PROG_arith_WAIT_0.log` | Modified |
| `integrated/reports/executed/cpu_PROG_arith_WAIT_3.log` | Modified |
| `integrated/reports/executed/cpu_PROG_branches_WAIT_0.log` | Modified |
| `integrated/reports/executed/cpu_PROG_branches_WAIT_3.log` | Modified |
| `integrated/reports/executed/cpu_PROG_fault_bus_after_div_WAIT_0.log` | Modified |
| `integrated/reports/executed/cpu_PROG_fault_bus_after_div_WAIT_3.log` | Modified |
| `integrated/reports/executed/cpu_PROG_fault_bus_load_WAIT_0.log` | Modified |
| `integrated/reports/executed/cpu_PROG_fault_bus_load_WAIT_3.log` | Modified |
| `integrated/reports/executed/cpu_PROG_fault_bus_store_WAIT_0.log` | Modified |
| `integrated/reports/executed/cpu_PROG_fault_bus_store_WAIT_3.log` | Modified |
| `integrated/reports/executed/cpu_PROG_fault_ebreak_WAIT_0.log` | Modified |
| `integrated/reports/executed/cpu_PROG_fault_ebreak_WAIT_3.log` | Modified |
| `integrated/reports/executed/cpu_PROG_fault_ecall_WAIT_0.log` | Modified |
| `integrated/reports/executed/cpu_PROG_fault_ecall_WAIT_3.log` | Modified |
| `integrated/reports/executed/cpu_PROG_fault_illegal_after_load_WAIT_0.log` | Modified |
| `integrated/reports/executed/cpu_PROG_fault_illegal_after_load_WAIT_3.log` | Modified |
| `integrated/reports/executed/cpu_PROG_fault_illegal_branch_WAIT_0.log` | Modified |
| `integrated/reports/executed/cpu_PROG_fault_illegal_branch_WAIT_3.log` | Modified |
| `integrated/reports/executed/cpu_PROG_fault_illegal_csr_WAIT_0.log` | Modified |
| `integrated/reports/executed/cpu_PROG_fault_illegal_csr_WAIT_3.log` | Modified |
| `integrated/reports/executed/cpu_PROG_fault_illegal_fencei_WAIT_0.log` | Modified |
| `integrated/reports/executed/cpu_PROG_fault_illegal_fencei_WAIT_3.log` | Modified |
| `integrated/reports/executed/cpu_PROG_fault_illegal_funct7_WAIT_0.log` | Modified |
| `integrated/reports/executed/cpu_PROG_fault_illegal_funct7_WAIT_3.log` | Modified |
| `integrated/reports/executed/cpu_PROG_fault_illegal_load_WAIT_0.log` | Modified |
| `integrated/reports/executed/cpu_PROG_fault_illegal_load_WAIT_3.log` | Modified |
| `integrated/reports/executed/cpu_PROG_fault_illegal_slli_WAIT_0.log` | Modified |
| `integrated/reports/executed/cpu_PROG_fault_illegal_slli_WAIT_3.log` | Modified |
| `integrated/reports/executed/cpu_PROG_fault_illegal_zero_WAIT_0.log` | Modified |
| `integrated/reports/executed/cpu_PROG_fault_illegal_zero_WAIT_3.log` | Modified |
| `integrated/reports/executed/cpu_PROG_fault_load_then_illegal_use_WAIT_0.log` | Modified |
| `integrated/reports/executed/cpu_PROG_fault_load_then_illegal_use_WAIT_3.log` | Modified |
| `integrated/reports/executed/cpu_PROG_fault_misaligned_branch_WAIT_0.log` | Modified |
| `integrated/reports/executed/cpu_PROG_fault_misaligned_branch_WAIT_3.log` | Modified |
| `integrated/reports/executed/cpu_PROG_fault_misaligned_jal_WAIT_0.log` | Modified |
| `integrated/reports/executed/cpu_PROG_fault_misaligned_jal_WAIT_3.log` | Modified |
| `integrated/reports/executed/cpu_PROG_fault_misaligned_jalr_WAIT_0.log` | Modified |
| `integrated/reports/executed/cpu_PROG_fault_misaligned_jalr_WAIT_3.log` | Modified |
| `integrated/reports/executed/cpu_PROG_fault_misaligned_lh_WAIT_0.log` | Modified |
| `integrated/reports/executed/cpu_PROG_fault_misaligned_lh_WAIT_3.log` | Modified |
| `integrated/reports/executed/cpu_PROG_fault_misaligned_lw_WAIT_0.log` | Modified |
| `integrated/reports/executed/cpu_PROG_fault_misaligned_lw_WAIT_3.log` | Modified |
| `integrated/reports/executed/cpu_PROG_fault_misaligned_sh_WAIT_0.log` | Modified |
| `integrated/reports/executed/cpu_PROG_fault_misaligned_sh_WAIT_3.log` | Modified |
| `integrated/reports/executed/cpu_PROG_fault_misaligned_sw_WAIT_0.log` | Modified |
| `integrated/reports/executed/cpu_PROG_fault_misaligned_sw_WAIT_3.log` | Modified |
| `integrated/reports/executed/cpu_PROG_hazards_WAIT_0.log` | Modified |
| `integrated/reports/executed/cpu_PROG_hazards_WAIT_3.log` | Modified |
| `integrated/reports/executed/cpu_PROG_memory_WAIT_0.log` | Modified |
| `integrated/reports/executed/cpu_PROG_memory_WAIT_3.log` | Modified |
| `integrated/reports/executed/cpu_PROG_muldiv_WAIT_0.log` | Modified |
| `integrated/reports/executed/cpu_PROG_muldiv_WAIT_3.log` | Modified |
| `integrated/reports/executed/cpu_PROG_random_WAIT_0.log` | Modified |
| `integrated/reports/executed/cpu_PROG_random_WAIT_3.log` | Modified |
| `integrated/reports/executed/fabric.log` | Modified |
| `integrated/reports/executed/filter.log` | Modified |
| `integrated/reports/executed/muldiv.log` | Modified |
| `integrated/reports/executed/neighbors.log` | Modified |
| `integrated/reports/executed/results.json` | Modified |
| `integrated/reports/executed/soc_fault_CASE_data.log` | Modified |
| `integrated/reports/executed/soc_fault_CASE_fetch.log` | Modified |
| `integrated/reports/executed/system.log` | Modified |
| `integrated/reports/firmware_provenance.json` | Modified |
| `integrated/reports/golden_reproduction_actual.log` | Modified |
| `integrated/reports/host_actual.log` | Modified |
| `integrated/reports/native_actual.log` | Modified |
| `integrated/reports/source_clock_audit.json` | Modified |
| `integrated/reports/upgrade/FINAL_RESULTS.txt` | Added |
| `integrated/reports/upgrade/VALIDATION.md` | Added |
| `integrated/reports/upgrade/all_tests_actual.log` | Added |
| `integrated/reports/upgrade/before_muldiv.log` | Added |
| `integrated/reports/upgrade/before_results.json` | Added |
| `integrated/reports/upgrade/before_system.log` | Added |
| `integrated/reports/upgrade/consistency.log` | Added |
| `integrated/reports/upgrade/firmware_provenance.json` | Added |
| `integrated/reports/upgrade/golden_reproduction_actual.log` | Added |
| `integrated/reports/upgrade/hdl_256_results.json` | Added |
| `integrated/reports/upgrade/host_actual.log` | Added |
| `integrated/reports/upgrade/mul1_256_system.log` | Added |
| `integrated/reports/upgrade/mul1_64_muldiv.log` | Added |
| `integrated/reports/upgrade/mul1_64_results.json` | Added |
| `integrated/reports/upgrade/mul1_64_system.log` | Added |
| `integrated/reports/upgrade/native_actual.log` | Added |
| `integrated/reports/upgrade/performance.json` | Added |
| `integrated/reports/upgrade/standalone_muldiv.log` | Added |

## Verified unchanged source scope

`upgrade_preserved_sources.json` records 33 source files from the uploaded
project, including the CPU pipeline/decoder/forwarding/hazards, all four filter
RTL files (including MAC), UART, MMIO/counters, word RAM, top/clock/reset,
constraints, C filtering/driver/measurement/startup code. The divider state
logic is also hash-checked. The three geometry modules only add width parameters;
their original 64x64 defaults and the frame-state schedule are retained.
