#!/usr/bin/env python3
"""
rv32im_iss.py - independent architectural reference for the processor
Owner: Gudipati Santhosh

A plain instruction-set simulator (one instruction at a time, no pipeline)
written from the RISC-V Unprivileged ISA specification (RV32I base and the
"M" extension) plus the fault rules of contract section 2.3. It shares no
code with the Verilog. It produces the list of retired instructions that
the testbench compares with the processor, the final data memory and the
fault that ends the program.
"""

MASK = 0xFFFF_FFFF

FAULT_ILLEGAL = 1
FAULT_TARGET_ALIGN = 2
FAULT_DATA_ALIGN = 3
FAULT_BUS_ERROR = 4
FAULT_ECALL = 5
FAULT_EBREAK = 6


def to_signed(value, width=32):
    value &= (1 << width) - 1
    return value - (1 << width) if value >> (width - 1) else value


def field(word, high, low):
    return (word >> low) & ((1 << (high - low + 1)) - 1)


# ---- RV32M (M extension, spec chapter "M" Standard Extension) ----------------
def rv32m(funct3, a, b):
    sa, sb = to_signed(a), to_signed(b)
    if funct3 == 0:                                   # MUL
        return (a * b) & MASK
    if funct3 == 1:                                   # MULH  signed x signed
        return ((sa * sb) >> 32) & MASK
    if funct3 == 2:                                   # MULHSU signed x unsigned
        return ((sa * b) >> 32) & MASK
    if funct3 == 3:                                   # MULHU unsigned x unsigned
        return ((a * b) >> 32) & MASK
    if funct3 == 4:                                   # DIV
        if b == 0:
            return MASK
        if sa == -2 ** 31 and sb == -1:
            return a                                  # overflow: -2^31
        quotient = abs(sa) // abs(sb)
        return (-quotient if (sa < 0) != (sb < 0) else quotient) & MASK
    if funct3 == 5:                                   # DIVU
        return MASK if b == 0 else a // b
    if funct3 == 6:                                   # REM
        if b == 0:
            return a
        if sa == -2 ** 31 and sb == -1:
            return 0
        remainder = abs(sa) % abs(sb)
        return (-remainder if sa < 0 else remainder) & MASK
    return a if b == 0 else a % b                     # REMU


class Fault(Exception):
    def __init__(self, code, pc):
        super().__init__(f"fault {code} at {pc:#x}")
        self.code = code
        self.pc = pc


class Machine:
    """RAM_BASE..RAM_BASE+RAM_SIZE is data memory; any other data address is a bus error."""

    RAM_BASE = 0x0001_0000
    RAM_SIZE = 0x0001_0000

    def __init__(self, program_words):
        self.program = list(program_words)
        self.x = [0] * 32
        self.pc = 0
        self.ram = bytearray(self.RAM_SIZE)
        self.trace = []

    # ---- memory -------------------------------------------------------------------
    def fetch(self, pc):
        index = pc // 4
        return self.program[index] if 0 <= index < len(self.program) else 0

    def check_data(self, address, size, pc):
        if address % size:
            raise Fault(FAULT_DATA_ALIGN, pc)
        if not self.RAM_BASE <= address < self.RAM_BASE + self.RAM_SIZE:
            raise Fault(FAULT_BUS_ERROR, pc)

    def load(self, address, size, pc):
        self.check_data(address, size, pc)
        offset = address - self.RAM_BASE
        return int.from_bytes(self.ram[offset:offset + size], "little")

    def store(self, address, size, value, pc):
        self.check_data(address, size, pc)
        offset = address - self.RAM_BASE
        self.ram[offset:offset + size] = (value & ((1 << (8 * size)) - 1)).to_bytes(size, "little")

    # ---- one instruction -------------------------------------------------------------
    def step(self):
        pc = self.pc
        word = self.fetch(pc)
        opcode = field(word, 6, 0)
        rd = field(word, 11, 7)
        funct3 = field(word, 14, 12)
        funct7 = field(word, 31, 25)
        a = self.x[field(word, 19, 15)]
        b = self.x[field(word, 24, 20)]
        imm_i = to_signed(field(word, 31, 20), 12)
        imm_s = to_signed((field(word, 31, 25) << 5) | field(word, 11, 7), 12)
        imm_b = to_signed((field(word, 31, 31) << 12) | (field(word, 7, 7) << 11) |
                          (field(word, 30, 25) << 5) | (field(word, 11, 8) << 1), 13)
        imm_u = word & 0xFFFF_F000
        imm_j = to_signed((field(word, 31, 31) << 20) | (field(word, 19, 12) << 12) |
                          (field(word, 20, 20) << 11) | (field(word, 30, 21) << 1), 21)

        result = None
        next_pc = (pc + 4) & MASK

        def jump_to(target):
            if target & 3:
                raise Fault(FAULT_TARGET_ALIGN, pc)
            return target & MASK

        if opcode == 0x37:                                          # LUI
            result = imm_u
        elif opcode == 0x17:                                        # AUIPC
            result = (pc + imm_u) & MASK
        elif opcode == 0x6F:                                        # JAL
            next_pc = jump_to(pc + imm_j)
            result = (pc + 4) & MASK
        elif opcode == 0x67 and funct3 == 0:                        # JALR
            next_pc = jump_to((a + imm_i) & ~1)
            result = (pc + 4) & MASK
        elif opcode == 0x63 and funct3 not in (2, 3):               # branches
            taken = {0: a == b, 1: a != b,
                     4: to_signed(a) < to_signed(b), 5: to_signed(a) >= to_signed(b),
                     6: a < b, 7: a >= b}[funct3]
            if taken:
                next_pc = jump_to(pc + imm_b)
        elif opcode == 0x03 and funct3 in (0, 1, 2, 4, 5):          # loads
            size = {0: 1, 1: 2, 2: 4, 4: 1, 5: 2}[funct3]
            value = self.load((a + imm_i) & MASK, size, pc)
            result = to_signed(value, 8 * size) & MASK if funct3 in (0, 1) else value
        elif opcode == 0x23 and funct3 in (0, 1, 2):                # stores
            self.store((a + imm_s) & MASK, 1 << funct3, b, pc)
        elif opcode == 0x13:                                        # OP-IMM
            shamt = field(word, 24, 20)
            if funct3 == 0:
                result = a + imm_i
            elif funct3 == 2:
                result = int(to_signed(a) < imm_i)
            elif funct3 == 3:
                result = int(a < (imm_i & MASK))
            elif funct3 == 4:
                result = a ^ (imm_i & MASK)
            elif funct3 == 6:
                result = a | (imm_i & MASK)
            elif funct3 == 7:
                result = a & (imm_i & MASK)
            elif funct3 == 1 and funct7 == 0:
                result = a << shamt
            elif funct3 == 5 and funct7 == 0:
                result = a >> shamt
            elif funct3 == 5 and funct7 == 0x20:
                result = to_signed(a) >> shamt
            else:
                raise Fault(FAULT_ILLEGAL, pc)
        elif opcode == 0x33:                                        # OP and M
            shamt = b & 31
            if funct7 == 0x01:
                result = rv32m(funct3, a, b)
            elif funct7 == 0x00:
                result = {0: a + b, 1: a << shamt, 2: int(to_signed(a) < to_signed(b)),
                          3: int(a < b), 4: a ^ b, 5: a >> shamt, 6: a | b, 7: a & b}[funct3]
            elif funct7 == 0x20 and funct3 == 0:
                result = a - b
            elif funct7 == 0x20 and funct3 == 5:
                result = to_signed(a) >> shamt
            else:
                raise Fault(FAULT_ILLEGAL, pc)
        elif opcode == 0x0F and funct3 == 0:                        # FENCE: no operation
            pass
        elif word == 0x0000_0073:
            raise Fault(FAULT_ECALL, pc)
        elif word == 0x0010_0073:
            raise Fault(FAULT_EBREAK, pc)
        else:
            raise Fault(FAULT_ILLEGAL, pc)

        writes = result is not None and rd != 0
        if writes:
            self.x[rd] = result & MASK
        self.trace.append((pc, word, int(writes), rd if writes else 0,
                           (result & MASK) if writes else 0))
        self.pc = next_pc

    def run(self, limit=200_000):
        """Run until a fault (EBREAK ends normal programs). Returns (code, pc)."""
        for _ in range(limit):
            try:
                self.step()
            except Fault as fault:
                return fault.code, fault.pc
        raise RuntimeError("program did not stop")


if __name__ == "__main__":
    # Spec examples (RISC-V M extension, division table).
    assert rv32m(4, 7, 0) == MASK and rv32m(6, 7, 0) == 7
    assert rv32m(4, 0x8000_0000, MASK) == 0x8000_0000 and rv32m(6, 0x8000_0000, MASK) == 0
    assert rv32m(5, 7, 0) == MASK and rv32m(7, 7, 0) == 7
    assert rv32m(4, to_signed(-7) & MASK, 2) == to_signed(-3) & MASK
    assert rv32m(6, to_signed(-7) & MASK, 2) == to_signed(-1) & MASK
    assert rv32m(1, MASK, MASK) == 0 and rv32m(3, MASK, MASK) == 0xFFFF_FFFE
    assert rv32m(2, MASK, MASK) == MASK
    print("PASS iss_selfcheck: RV32M results match the specification examples")
