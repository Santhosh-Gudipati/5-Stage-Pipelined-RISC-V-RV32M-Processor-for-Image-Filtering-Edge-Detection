#!/usr/bin/env python3
"""
build_firmware.py - compile the firmware for RV32IM and check the result.
Owner: Tadi Lakshmi Sai Srinivas

Needs a bare-metal RISC-V GCC (riscv64-unknown-elf-gcc or
riscv32-unknown-elf-gcc) in PATH, or RISCV_GCC=<full path>.

Outputs (build/firmware/):
    firmware.elf, firmware.dis (disassembly), firmware.map
    imem.hex  - 8192 words for the instruction memory (word_ram INIT_FILE)
    dmem.hex  - 8192 words for the data memory (constants)
    stored_image.hex / .pgm - start-up test image for IMG_IN

Checks: no compressed (16-bit) instructions, all eight RV32M instructions
present, code and data fit, entry point 0. Building proves the code is valid
RV32IM; it does NOT prove it runs correctly on our processor (integration).
"""
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
FW = ROOT / "firmware"
OUT = ROOT / "build" / "firmware"
SOURCES = ["start.S", "src/main.c", "src/startup.c", "src/protocol.c", "src/measure.c",
           "src/accel_driver.c", "src/workloads.c", "src/uart.c", "src/m_check.c"]
FLAGS = ["-march=rv32im", "-mabi=ilp32", "-O2", "-ffreestanding", "-fno-builtin",
         "-fno-tree-loop-distribute-patterns", "-nostdlib", "-nostartfiles",
         "-msmall-data-limit=0", "-mno-relax", "-std=c11", "-Wall", "-Wextra", "-Werror"]
M_INSTRUCTIONS = ["mul", "mulh", "mulhsu", "mulhu", "div", "divu", "rem", "remu"]


def find_gcc():
    for name in [os.environ.get("RISCV_GCC"), "riscv64-unknown-elf-gcc", "riscv32-unknown-elf-gcc"]:
        if name and shutil.which(name):
            return shutil.which(name)
    print("ERROR build_firmware: no RISC-V GCC found. Install riscv64-unknown-elf-gcc "
          "or set RISCV_GCC. The firmware was NOT built.")
    sys.exit(2)


def words_file(path, data, total_words):
    data = bytes(data) + bytes((-len(data)) % 4)
    words = [int.from_bytes(data[i:i + 4], "little") for i in range(0, len(data), 4)]
    if len(words) > total_words:
        raise SystemExit(f"FAIL build_firmware: {path.name} needs {len(words)} words")
    words += [0] * (total_words - len(words))
    path.write_text("".join(f"{w:08x}\n" for w in words))


def stored_image():
    """Deterministic start-up image: gradient, bright square and fine stripes."""
    pixels = []
    for row in range(64):
        for col in range(64):
            if 20 <= row < 44 and 18 <= col < 46:
                value = 220
            elif col >= 52:
                value = 255 if (row // 2) % 2 else 10
            else:
                value = (row * 2 + col * 3) % 200
            pixels.append(value)
    return bytes(pixels)


def main():
    gcc = find_gcc()
    prefix = gcc[:-3]
    OUT.mkdir(parents=True, exist_ok=True)
    elf = OUT / "firmware.elf"

    command = [gcc, *FLAGS, f"-I{FW / 'include'}", f"-I{ROOT / 'contracts'}",
               f"-T{FW / 'link.ld'}", f"-Wl,-Map,{OUT / 'firmware.map'}",
               *[str(FW / s) for s in SOURCES], "-o", str(elf)]
    result = subprocess.run(command, capture_output=True, text=True)
    print(result.stdout + result.stderr, end="")
    if result.returncode != 0:
        print("FAIL build_firmware: compilation failed")
        return 1

    disassembly = subprocess.run([prefix + "objdump", "-d", str(elf)],
                                 capture_output=True, text=True, check=True).stdout
    (OUT / "firmware.dis").write_text(disassembly)

    sections = {}
    for section in (".text", ".rodata"):
        binary = OUT / f"{section[1:]}.bin"
        subprocess.run([prefix + "objcopy", "-O", "binary", "-j", section, str(elf), str(binary)],
                       check=True)
        sections[section] = binary.read_bytes()
    text = sections[".text"]
    rodata = sections[".rodata"]

    words_file(OUT / "imem.hex", text, 8192)
    words_file(OUT / "dmem.hex", rodata, 8192)
    image = stored_image()
    words_file(OUT / "stored_image.hex", image, 1024)
    (OUT / "stored_image.pgm").write_bytes(b"P5\n64 64\n255\n" + image)

    # ---- Checks -------------------------------------------------------------------
    problems = []
    encodings = re.findall(r"^\s+[0-9a-f]+:\s+([0-9a-f]+)\s", disassembly, re.M)
    if any(len(e) != 8 for e in encodings):
        problems.append("compressed (16-bit) instructions found")
    mnemonics = set(re.findall(r"^\s+[0-9a-f]+:\s+[0-9a-f]{8}\s+(\w+)", disassembly, re.M))
    missing = [m for m in M_INSTRUCTIONS if m not in mnemonics]
    if missing:
        problems.append(f"RV32M instructions missing: {missing}")
    if not re.search(r"^00000000 <_start>:", disassembly, re.M):
        problems.append("_start is not at address 0")
    if len(text) > 32 * 1024:
        problems.append("code larger than 32 KiB")

    size = subprocess.run([prefix + "size", str(elf)], capture_output=True, text=True).stdout
    print(size, end="")
    print(f"COVER firmware code_bytes={len(text)} rodata_bytes={len(rodata)} "
          f"instructions={len(encodings)} m_instructions_present={8 - len(missing)}/8")
    if problems:
        for p in problems:
            print("ERROR", p)
        print("FAIL build_firmware")
        return 1
    print("PASS build_firmware: RV32IM ELF built, no compressed instructions, all 8 RV32M "
          "instructions present, imem/dmem hex written")
    return 0


if __name__ == "__main__":
    sys.exit(main())
