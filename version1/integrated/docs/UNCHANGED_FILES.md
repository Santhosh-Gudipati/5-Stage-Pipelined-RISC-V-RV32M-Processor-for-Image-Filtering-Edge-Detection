# Byte-identical implementation and support files

- `firmware/include/accel_driver.h`
- `firmware/include/m_check.h`
- `firmware/include/measure.h`
- `firmware/include/platform.h`
- `firmware/include/protocol.h`
- `firmware/include/startup.h`
- `firmware/include/uart.h`
- `firmware/include/workloads.h`
- `firmware/link.ld`
- `firmware/src/accel_driver.c`
- `firmware/src/m_check.c`
- `firmware/src/main.c`
- `firmware/src/measure.c`
- `firmware/src/protocol.c`
- `firmware/src/startup.c`
- `firmware/src/uart.c`
- `firmware/src/workloads.c`
- `firmware/start.S`
- `firmware/tests/data/cases.txt`
- `firmware/tests/native_platform.c`
- `firmware/tests/native_platform.h`
- `host/g18_host.py`
- `host/g18_image.py`
- `host/g18_protocol.py`
- `host/sim_endpoint.py`
- `host/tests/run_host_tests.py`
- `host/tests/test_host.py`
- `rtl/Abhishek/filter_datapath.v`
- `rtl/Abhishek/filter_kernel_rom.v`
- `rtl/Abhishek/filter_mac.v`
- `rtl/Abhishek/filter_postproc.v`
- `rtl/Gowtham/frame_controller.v`
- `rtl/Gowtham/image_buffer.v`
- `rtl/Gowtham/neighbor_addr.v`
- `rtl/Gowtham/word_ram.v`
- `rtl/Nachekketh/board/reset_sync.v`
- `rtl/Nachekketh/uart_fifo.v`
- `rtl/Nachekketh/uart_periph.v`
- `rtl/Nachekketh/uart_rx.v`
- `rtl/Nachekketh/uart_tx.v`
- `rtl/Santhosh/cpu_alu.v`
- `rtl/Santhosh/cpu_branch_unit.v`
- `rtl/Santhosh/cpu_decoder.v`
- `rtl/Santhosh/cpu_defs.vh`
- `rtl/Santhosh/cpu_hazard_unit.v`
- `rtl/Santhosh/cpu_load_store.v`
- `rtl/Santhosh/cpu_muldiv.v`
- `rtl/Santhosh/cpu_regfile.v`
- `rtl/Santhosh/rv32im_core.v`
- `rtl/Srinivas/accel_regs.v`
- `rtl/Srinivas/perf_counters.v`
- `rtl/Srinivas/scratch_regs.v`
- `rtl/Srinivas/soc_interconnect.v`

The native golden data files change only from decimal to hex formatting.

Additional unchanged contract/reference/build-support files:

- `constraints/nexys_a7_100t.xdc`
- `contracts/G18_INTERFACE_CONTRACT.md`
- `contracts/SHA256SUMS`
- `contracts/check_contract.py`
- `contracts/g18_contract.h`
- `contracts/g18_contract.py`
- `contracts/g18_contract.vh`
- `reference/filter_oracle.py`
- `reference/rv32im_iss.py`
- `scripts/native_tests.py`
