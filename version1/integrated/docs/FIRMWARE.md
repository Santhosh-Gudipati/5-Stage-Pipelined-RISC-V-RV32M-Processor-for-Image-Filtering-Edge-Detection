# Real C firmware and instruction initialization

Production C, startup assembly and linker script are byte-identical to Srinivas's
attachment. Only native verification input parsers change for the hex golden rule.
The startup assembly and linker script are the required bare-metal C bootstrap;
they are not extra HDL or an operating system. All hardware remains Verilog.

## Actual executed compiler

RISC-V GCC is unavailable here. The firmware WAS compiled, using Zig 0.13.0's
Clang with the RV32IM CPU target. The resulting ELF and memory files execute on
the actual RV32IM CPU RTL in tb_system, rather than on a native/mock platform.
No hand-written fallback program was needed. Two tiny hand-encoded memory-boundary
programs are separately included for fault regression; they do not replace the C firmware. ELF entry is zero, text size is
3672 bytes, instructions are all 32-bit and all eight M operation encodings occur.

The actual command, with the Python executable shortened for readability, was:

```sh
python3 -m ziglang cc \
  -target riscv32-freestanding-none -mcpu=generic_rv32+m -mabi=ilp32 \
  -O2 -ffreestanding -fno-builtin -nostdlib \
  -msmall-data-limit=0 -mno-relax -std=c11 -Wall -Wextra -Werror \
  -Ifirmware/include -Icontracts -Wl,-T,firmware/link.ld \
  firmware/start.S firmware/src/main.c firmware/src/startup.c \
  firmware/src/protocol.c firmware/src/measure.c firmware/src/accel_driver.c \
  firmware/src/workloads.c firmware/src/uart.c firmware/src/m_check.c \
  -o firmware/firmware.elf
```

The full original executed argument array and ELF SHA256 are in
reports/firmware_provenance.json. To repeat the command plus ELF-to-memory steps:

```sh
python3 -m pip install ziglang==0.13.0
python3 scripts/build_firmware.py --zig
```

The helper reads ELF32 PT_LOAD segments. Code goes into imem.mem at 0x0; data
constants go into dmem.mem at 0x10000. It checks memory bounds, entry point,
32-bit instruction encodings and M operation presence. BSS starts zero and the
startup assembly clears it on every reset. No libc, loader, OS or DMA is needed.

## Equivalent RISC-V GCC command

This exact GCC form is provided for your installation; it was NOT run here:

```sh
riscv64-unknown-elf-gcc \
  -march=rv32im -mabi=ilp32 -O2 -ffreestanding -fno-builtin \
  -fno-tree-loop-distribute-patterns -nostdlib -nostartfiles \
  -msmall-data-limit=0 -mno-relax -std=c11 -Wall -Wextra -Werror \
  -Ifirmware/include -Icontracts -Tfirmware/link.ld \
  firmware/start.S firmware/src/main.c firmware/src/startup.c \
  firmware/src/protocol.c firmware/src/measure.c firmware/src/accel_driver.c \
  firmware/src/workloads.c firmware/src/uart.c firmware/src/m_check.c \
  -o firmware/firmware.elf
```

Then use the helper to compile and serialize in one step:

```sh
python3 scripts/build_firmware.py
```

RISCV_GCC may select another executable, including riscv32-unknown-elf-gcc.
The riscv64 tool name still generates RV32 code with -march=rv32im -mabi=ilp32.
Different compiler versions can change code size and measured software cycles.
Image results, M self-checks, memory map and accelerator body cycles must remain
correct. Re-run the system test after rebuilding; do not assume the old simulation
cycle measurements apply to a different binary.

## Memory files used by HDL

| File | Words | Address represented by word 0 |
|---|---:|---|
| firmware/imem.mem | 8192 x 32 bits | 0x00000000, instruction-only |
| firmware/dmem.mem | 8192 x 32 bits | 0x00010000, data/constants/stack region |
| firmware/stored_image.mem | 1024 x 32 bits | 0x00020000, pixels 0..3 little-endian |

The real word_ram/image_buffer modules load these files with $readmemh.
The synthesis pre-hook stages the same files in the real synthesis run folder;
there is no placeholder instruction ROM. After a firmware edit, reset the
synthesis/implementation runs before rebuilding so the initialized BRAMs update.
