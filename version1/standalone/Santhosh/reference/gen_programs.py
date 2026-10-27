#!/usr/bin/env python3
"""
gen_programs.py - test programs for the processor and their expected results
Owner: Gudipati Santhosh

For every program it writes into sim/programs/:
    <name>.S            the assembly source
    <name>.hex          instruction memory image (one word per line, unused words 0)
    <name>_trace.txt    expected retirements:  pc instruction writes rd value
    <name>_mem.txt      expected final data memory: "word_index value" for every
                        non-zero word of 0x10000-0x1FFFF (all other words are 0)
    <name>_end.txt      expected stop:  fault_code fault_pc retired_count
    programs.txt        list of all program names

Assembling needs riscv64-unknown-elf-gcc (or riscv32-...). The expected
results come from rv32im_iss.py, never from the Verilog.
"""
import os
import random
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

from rv32im_iss import Machine

OUT = Path(__file__).resolve().parents[1] / "sim" / "programs"
ROM_WORDS = 8192          # 32 KiB, the size of IMEM

HEADER = [".section .text", ".globl _start", "_start:", "    li   x31, 0x10000"]


# =============================================================================
# Directed programs
# =============================================================================
def program_arith():
    return HEADER + [
        "    li   x1, 0x12345678", "    li   x2, -5", "    li   x3, 0x80000000",
        "    add  x4, x1, x2", "    sub  x5, x2, x1", "    sub  x6, x3, x1",
        "    xor  x7, x1, x2", "    or   x8, x1, x2", "    and  x9, x1, x2",
        "    slt  x10, x2, x1", "    slt  x11, x1, x2", "    sltu x12, x2, x1", "    sltu x13, x1, x2",
        "    sll  x14, x1, x2", "    srl  x15, x3, x2", "    sra  x16, x3, x2",
        "    addi x17, x1, -2048", "    addi x18, x1, 2047", "    slti x19, x2, -4",
        "    sltiu x20, x2, -1", "    sltiu x21, x0, 1", "    xori x22, x1, -1",
        "    ori  x23, x1, 0x7F0", "    andi x24, x1, -256",
        "    slli x25, x1, 31", "    srli x26, x3, 31", "    srai x27, x3, 31",
        "    slli x28, x1, 0", "    srai x29, x2, 1",
        "    lui  x1, 0xFFFFF", "    lui  x2, 0x00001", "    auipc x3, 0", "    auipc x4, 0x80000",
        "    add  x0, x1, x2",                       # write to x0 is ignored
        "    addi x5, x0, 0",
        "    fence",
        "    sw   x4, 0(x31)", "    sw   x3, 4(x31)", "    sw   x0, 8(x31)",
        "    ebreak",
    ]


def program_memory():
    return HEADER + [
        "    li   x1, 0x80FF7F01", "    sw   x1, 0(x31)",
        "    lb   x2, 0(x31)", "    lb   x3, 1(x31)", "    lb   x4, 2(x31)", "    lb   x5, 3(x31)",
        "    lbu  x6, 1(x31)", "    lbu  x7, 3(x31)",
        "    lh   x8, 0(x31)", "    lh   x9, 2(x31)", "    lhu  x10, 2(x31)", "    lhu  x11, 0(x31)",
        "    lw   x12, 0(x31)",
        "    li   x13, 0xA1B2C3D4",
        "    sb   x13, 16(x31)", "    sb   x13, 21(x31)", "    sb   x13, 26(x31)", "    sb   x13, 31(x31)",
        "    sh   x13, 32(x31)", "    sh   x13, 38(x31)",
        "    sw   x13, 40(x31)",
        "    lw   x14, 16(x31)", "    lw   x15, 20(x31)", "    lw   x16, 24(x31)", "    lw   x17, 28(x31)",
        "    lw   x18, 32(x31)", "    lw   x19, 36(x31)",
        "    addi x20, x31, 2047", "    sb   x13, 1(x20)", "    lbu  x21, 1(x20)",
        "    addi x22, x31, 64",
        "    sw   x1, -16(x22)", "    lw   x23, -16(x22)",
        "    li   x24, 0x1FFFC", "    sw   x1, 0(x24)", "    lw   x25, 0(x24)",   # last RAM word
        "    ebreak",
    ]


def program_branches():
    lines = HEADER + ["    li   x1, -1", "    li   x2, 1", "    li   x3, 1",
                      "    li   x10, 0", "    li   x11, 0", "    li   x12, 0"]
    tests = [("beq", "x2", "x3", True), ("beq", "x1", "x2", False),
             ("bne", "x1", "x2", True), ("bne", "x2", "x3", False),
             ("blt", "x1", "x2", True), ("blt", "x2", "x1", False),
             ("bge", "x2", "x1", True), ("bge", "x1", "x2", False), ("bge", "x2", "x3", True),
             ("bltu", "x2", "x1", True), ("bltu", "x1", "x2", False),
             ("bgeu", "x1", "x2", True), ("bgeu", "x2", "x1", False), ("bgeu", "x2", "x3", True)]
    for number, (op, ra, rb, taken) in enumerate(tests):
        label = f"t{number}"
        lines += [f"    {op} {ra}, {rb}, {label}",
                  f"    addi x10, x10, {1 << (number % 10)}",       # runs only when not taken
                  f"    sw   x10, {4 * number}(x31)",
                  f"{label}:",
                  f"    addi x11, x11, 1"]
    lines += [
        # loop with a backward branch
        "    li   x5, 0", "    li   x6, 25",
        "loop:", "    addi x5, x5, 1", "    blt  x5, x6, loop",
        # call and return
        "    jal  x1, function", "    addi x12, x12, 7", "    j    after",
        "function:", "    addi x12, x0, 100", "    ret",
        "after:",
        # JALR with an odd target: bit 0 is cleared (spec), so this is legal
        "    la   x7, odd_target", "    addi x7, x7, 1", "    jalr x8, 0(x7)",
        "    sw   x7, 200(x31)",                        # skipped
        "odd_target:",
        "    jal  x0, skip_two", "    sw   x1, 204(x31)", "    sw   x1, 208(x31)",
        "skip_two:",
        # taken branch back-to-back with a store in its shadow
        "    beq  x0, x0, over", "    sw   x1, 212(x31)", "over:",
        "    sw   x5, 216(x31)",
        "    ebreak",
    ]
    return lines


def program_muldiv():
    values = ["0", "1", "-1", "2", "-2", "7", "-7", "0x7FFFFFFF", "0x80000000", "0x80000001",
              "0xFFFFFFFE", "12345", "-98765", "0x55555555", "0xAAAAAAAA"]
    ops = ["mul", "mulh", "mulhsu", "mulhu", "div", "divu", "rem", "remu"]
    lines = list(HEADER)
    rng = random.Random(1805)
    slot = 0
    for op in ops:
        for _ in range(14):
            a = rng.choice(values)
            b = rng.choice(values)
            lines += [f"    li   x5, {a}", f"    li   x6, {b}", f"    {op} x7, x5, x6",
                      f"    sw   x7, {4 * slot}(x31)"]
            slot += 1
        # specification corner cases for every op
        for a, b in [("0x80000000", "-1"), ("123", "0"), ("-123", "0"), ("0", "0")]:
            lines += [f"    li   x5, {a}", f"    li   x6, {b}", f"    {op} x7, x5, x6",
                      f"    sw   x7, {4 * slot}(x31)"]
            slot += 1
    lines += [
        # back-to-back and dependent M instructions
        "    li   x1, 1000", "    li   x2, 37",
        "    mul  x3, x1, x2", "    mul  x4, x3, x2", "    div  x5, x4, x2", "    rem  x6, x4, x1",
        "    divu x7, x5, x2", "    mulhu x8, x4, x4", "    add  x9, x7, x8",
        "    div  x10, x1, x0", "    beq  x10, x0, wrong",          # x10 = -1, not taken
        "    rem  x11, x1, x0", "    bne  x11, x1, wrong",
        "    mul  x12, x11, x11", "    sw   x12, 1020(x31)",
        "    j    done", "wrong:", "    sw   x1, 1016(x31)", "done:",
        "    ebreak",
    ]
    return lines


def program_hazards():
    return HEADER + [
        # EX/MEM -> EX on operand A and B
        "    addi x1, x0, 5", "    add  x2, x1, x1", "    sub  x3, x2, x1",
        # MEM/WB -> EX (one instruction between)
        "    addi x4, x0, 9", "    addi x20, x0, 1", "    add  x5, x20, x4", "    add  x6, x4, x20",
        # WB -> ID through the register file (two between)
        "    addi x7, x0, 11", "    nop", "    nop", "    add  x8, x7, x7",
        # the youngest producer wins
        "    addi x9, x0, 1", "    addi x9, x9, 2", "    addi x9, x9, 4", "    add  x10, x9, x9",
        # load-use on rs1, rs2, store data, branch, jalr and MUL
        "    li   x11, 0x0000AAAA", "    sw   x11, 0(x31)",
        "    lw   x12, 0(x31)", "    addi x13, x12, 1",
        "    lw   x14, 0(x31)", "    add  x15, x1, x14",
        "    lw   x16, 0(x31)", "    sw   x16, 4(x31)",
        "    lw   x17, 4(x31)", "    beq  x17, x11, l1", "    sw   x0, 8(x31)", "l1:",
        "    la   x18, l2", "    sw   x18, 12(x31)", "    lw   x19, 12(x31)", "    jalr x0, 0(x19)",
        "    sw   x0, 16(x31)", "l2:",
        "    lw   x21, 0(x31)", "    mul  x22, x21, x21",
        "    lw   x23, 0(x31)", "    lw   x24, 4(x31)",
        "    add  x25, x23, x24",
        # load followed by a load that uses it as the address
        "    sw   x31, 20(x31)", "    lw   x26, 20(x31)", "    lw   x27, 0(x26)",
        # MUL result used at once by the next instruction and a branch
        "    mul  x28, x1, x2", "    addi x29, x28, 1", "    bne  x28, x29, l3", "    sw   x0, 24(x31)", "l3:",
        # producer in WB, memory access waiting in MEM, consumer held in EX:
        # the consumer must keep the forwarded value while the bus waits
        "    addi x5, x0, 42", "    sw   x0, 52(x31)", "    add  x6, x5, x5",
        "    addi x7, x0, 99", "    lw   x8, 52(x31)", "    sub  x9, x7, x5",
        "    addi x12, x0, -3", "    sw   x5, 56(x31)", "    sw   x12, 60(x31)",
        # writes to x0 never forward
        "    addi x0, x0, 77", "    add  x30, x0, x0",
        "    sw   x13, 28(x31)", "    sw   x15, 32(x31)", "    sw   x25, 36(x31)", "    sw   x27, 40(x31)",
        "    sw   x30, 44(x31)", "    sw   x10, 48(x31)",
        "    ebreak",
    ]


def program_random(seed=1806, count=3000):
    rng = random.Random(seed)
    lines = list(HEADER)
    for reg in range(1, 30):
        lines.append(f"    li   x{reg}, 0x{rng.getrandbits(32):08x}")
    alu = ["add", "sub", "sll", "slt", "sltu", "xor", "srl", "sra", "or", "and"]
    m_ops = ["mul", "mulh", "mulhsu", "mulhu", "div", "divu", "rem", "remu"]
    imm_ops = ["addi", "slti", "sltiu", "xori", "ori", "andi"]
    label = 0
    for _ in range(count):
        rd, ra, rb = (rng.randrange(1, 30) for _ in range(3))
        kind = rng.random()
        if kind < 0.35:
            lines.append(f"    {rng.choice(alu)} x{rd}, x{ra}, x{rb}")
        elif kind < 0.50:
            lines.append(f"    {rng.choice(m_ops)} x{rd}, x{ra}, x{rb}")
        elif kind < 0.60:
            lines.append(f"    {rng.choice(imm_ops)} x{rd}, x{ra}, {rng.randrange(-2048, 2048)}")
        elif kind < 0.65:
            lines.append(f"    {rng.choice(['slli', 'srli', 'srai'])} x{rd}, x{ra}, {rng.randrange(32)}")
        elif kind < 0.80:
            size = rng.choice([("sw", "lw", 4), ("sh", "lh", 2), ("sh", "lhu", 2),
                               ("sb", "lb", 1), ("sb", "lbu", 1)])
            offset = rng.randrange(0, 512, size[2])
            lines += [f"    {size[0]} x{ra}, {offset}(x31)", f"    {size[1]} x{rd}, {offset}(x31)"]
            if rng.random() < 0.5:
                lines.append(f"    add  x{rb}, x{rd}, x{rb}")         # load-use
        elif kind < 0.92:
            branch = rng.choice(["beq", "bne", "blt", "bge", "bltu", "bgeu"])
            lines += [f"    {branch} x{ra}, x{rb}, r{label}",
                      f"    addi x{rd}, x{rd}, 1",
                      f"    xor  x{ra}, x{ra}, x{rd}",
                      f"r{label}:"]
            label += 1
        else:
            lines.append(f"    lui  x{rd}, 0x{rng.getrandbits(20):05x}")
    for reg in range(1, 30):
        lines.append(f"    sw   x{reg}, {1024 + 4 * reg}(x31)")
    lines.append("    ebreak")
    return lines


# =============================================================================
# Fault programs: an older store must happen, a younger store must not.
# =============================================================================
def fault_program(body):
    return HEADER + ["    li   x1, 0x1111", "    sw   x1, 0(x31)"] + body + \
        ["    sw   x1, 4(x31)", "    sw   x1, 8(x31)", "    ebreak"]


def encode_branch(funct3, rs1, rs2, offset):
    imm = offset & 0x1FFF
    return ((imm >> 12 & 1) << 31) | ((imm >> 5 & 0x3F) << 25) | (rs2 << 20) | (rs1 << 15) | \
           (funct3 << 12) | ((imm >> 1 & 0xF) << 8) | ((imm >> 11 & 1) << 7) | 0x63


FAULT_PROGRAMS = {
    "fault_illegal_zero":    ["    .word 0x00000000"],
    "fault_illegal_funct7":  ["    .word 0x04208033"],                 # OP with funct7 = 0x02
    "fault_illegal_load":    ["    .word 0x0000B103"],                 # load funct3 = 3
    "fault_illegal_branch":  [f"    .word 0x{encode_branch(2, 0, 0, 8):08x}"],
    "fault_illegal_csr":     ["    csrrw x2, mscratch, x1"],
    "fault_illegal_fencei":  ["    .word 0x0000100F"],
    "fault_illegal_slli":    ["    .word 0x04109093"],                 # SLLI with imm[11:5] != 0
    "fault_ecall":           ["    ecall"],
    "fault_ebreak":          ["    ebreak"],
    "fault_misaligned_lw":   ["    lw   x2, 2(x31)"],
    "fault_misaligned_lh":   ["    lh   x2, 1(x31)"],
    "fault_misaligned_sw":   ["    sw   x1, 1(x31)"],
    "fault_misaligned_sh":   ["    sh   x1, 3(x31)"],
    "fault_misaligned_jalr": ["    la   x2, 1f", "    jalr x0, 2(x2)", "    nop", "1:", "    nop"],
    "fault_misaligned_branch": [f"    .word 0x{encode_branch(0, 0, 0, 6):08x}", "    nop", "    nop"],
    "fault_misaligned_jal":  ["    .word 0x0060006F", "    nop", "    nop"],   # jal x0, +6
    "fault_bus_load":        ["    li   x2, 0x30000", "    lw   x3, 0(x2)"],
    "fault_bus_store":       ["    li   x2, 0x40000000", "    sw   x1, 0(x2)"],
    "fault_bus_after_div":   ["    li   x2, 77", "    li   x3, 0x30000", "    div  x4, x2, x1",
                              "    lw   x5, 0(x3)"],
    "fault_illegal_after_load": ["    lw   x2, 0(x31)", "    .word 0xFFFFFFFF"],
    "fault_load_then_illegal_use": ["    lw   x2, 0(x31)", "    add  x3, x2, x2", "    .word 0x00000000"],
}


# =============================================================================
def find_gcc():
    for name in [os.environ.get("RISCV_GCC"), "riscv64-unknown-elf-gcc", "riscv32-unknown-elf-gcc"]:
        if name and shutil.which(name):
            return shutil.which(name)
    sys.exit("ERROR gen_programs: a RISC-V GCC is needed to assemble the programs")


def assemble(gcc, source_text, name):
    prefix = gcc[:-3]
    with tempfile.TemporaryDirectory() as tmp:
        source = Path(tmp) / f"{name}.S"
        source.write_text(source_text)
        elf = Path(tmp) / f"{name}.elf"
        binary = Path(tmp) / f"{name}.bin"
        subprocess.run([gcc, "-march=rv32im_zicsr", "-mabi=ilp32", "-nostdlib", "-mno-relax",
                        "-Wl,--no-relax", "-Wl,-Ttext=0", "-Wl,-e,_start", "-Wl,--build-id=none",
                        str(source), "-o", str(elf)], check=True)
        subprocess.run([prefix + "objcopy", "-O", "binary", "-j", ".text", str(elf), str(binary)],
                       check=True)
        code = binary.read_bytes()
    return [int.from_bytes(code[i:i + 4], "little") for i in range(0, len(code), 4)]


def write_program(gcc, name, lines):
    source_text = "\n".join(lines) + "\n"
    (OUT / f"{name}.S").write_text(source_text)
    words = assemble(gcc, source_text, name)
    if len(words) > ROM_WORDS:
        raise SystemExit(f"{name}: program too large")
    (OUT / f"{name}.hex").write_text("".join(f"{w:08x}\n" for w in words))

    machine = Machine(words)
    code, pc = machine.run()
    (OUT / f"{name}_trace.txt").write_text(
        "".join(f"{p:08x} {i:08x} {w} {r} {v:08x}\n" for p, i, w, r, v in machine.trace))
    memory_words = [int.from_bytes(machine.ram[i:i + 4], "little") for i in range(0, len(machine.ram), 4)]
    (OUT / f"{name}_mem.txt").write_text("".join(f"{index} {w:08x}\n"
                                                 for index, w in enumerate(memory_words) if w))
    (OUT / f"{name}_end.txt").write_text(f"{code} {pc:08x} {len(machine.trace)}\n")
    return code, len(machine.trace)


def main():
    gcc = find_gcc()
    OUT.mkdir(parents=True, exist_ok=True)
    programs = {
        "arith": program_arith(),
        "memory": program_memory(),
        "branches": program_branches(),
        "muldiv": program_muldiv(),
        "hazards": program_hazards(),
        "random": program_random(),
    }
    for name, body in FAULT_PROGRAMS.items():
        programs[name] = fault_program(body)

    for name, lines in programs.items():
        code, retired = write_program(gcc, name, lines)
        expected_end = 6 if not name.startswith("fault_") else None
        if expected_end is not None and code != expected_end:
            raise SystemExit(f"{name}: reference stopped with fault {code}, expected EBREAK")
        print(f"  {name:28s} {retired:6d} instructions, ends with fault {code}")
    (OUT / "programs.txt").write_text("\n".join(programs) + "\n")
    print(f"Generated {len(programs)} programs in {OUT}")


if __name__ == "__main__":
    main()
