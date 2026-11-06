# Rebuilt firmware and initialization data

`accel_driver.c/.h` implement the new lifecycle. `measure.c` keeps blocking
benchmark behavior and changes the timeout definition to elapsed clocks.
`workloads.c`, startup/main/protocol/UART/M self-check code, assembly bootstrap
and linker behavior are preserved from the uploaded production system.

```sh
python3 -m pip install ziglang==0.13.0
python3 scripts/build_firmware.py --zig
python3 scripts/build_firmware.py --zig --example async
```

Executed compiler: Zig 0.13.0 Clang, `riscv32-freestanding-none`,
`-mcpu=generic_rv32+m -mabi=ilp32 -O2`, freestanding/no libc. Production text is
4,928 bytes; separate async text is 1,948. The latter needs no M instructions
but uses only the permitted RV32IM instruction set. The production M self-test
still contains all eight M encodings. The builder validates every code word
against supported RV32I/M encodings and rejects compressed/CSR/FPU/custom ops.

| Artifact | Purpose |
|---|---|
| `firmware/firmware.elf`, `imem.mem`, `dmem.mem` | Production UART firmware; 8192 32-bit words per instruction/data initializer |
| `firmware/stored_image.mem` | 16384 32-bit words = 65536 unsigned image bytes |
| `firmware/driver_timing_addr.mem` | One ELF-resolved address for simulation-only driver profiling |
| `firmware/examples/async/{firmware.elf,imem.mem,dmem.mem,driver_timing_addr.mem}` | Separate independent-work demonstration, used only by `tb_async` |

IMEM is 32 KiB at 0; DMEM is 32 KiB at 0x10000. PT_LOAD segments must fit, and
the linker reserves at least 4 KiB for stack. `.data` is forbidden; `.bss` is
cleared at reset. The builder records code size, data/BSS end, ELF and memory
hashes, input-source hashes and exact commands in `reports/*firmware_provenance.json`.
`scripts/check_upgrade.py` compares both supplied ELF load images with the
initializers and checks the live source provenance. Simulation executes both
ELFs on the actual unchanged CPU RTL, not merely a native mock.

With a RISC-V GCC installation, omit `--zig`; `RISCV_GCC` selects a compiler if
needed. That alternative was not executed here. Different compilers may change
software cycles and symbol locations: always rebuild via the helper and rerun
the real firmware tests. The helper resolves timing symbols rather than using
a hardcoded private address in the testbench.

Vivado's `stage_memory.tcl` copies only production `imem.mem`, `dmem.mem` and
`stored_image.mem` into the actual synthesis run directory. `project.tcl` includes
these same files. Reset synthesis/implementation runs after a firmware change;
programming an old bitstream does not load new C or memory files.
