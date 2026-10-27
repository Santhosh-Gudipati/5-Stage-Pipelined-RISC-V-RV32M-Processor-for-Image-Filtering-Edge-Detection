.section .text
.globl _start
_start:
    li   x31, 0x10000
    li   x1, 0x12345678
    li   x2, -5
    li   x3, 0x80000000
    add  x4, x1, x2
    sub  x5, x2, x1
    sub  x6, x3, x1
    xor  x7, x1, x2
    or   x8, x1, x2
    and  x9, x1, x2
    slt  x10, x2, x1
    slt  x11, x1, x2
    sltu x12, x2, x1
    sltu x13, x1, x2
    sll  x14, x1, x2
    srl  x15, x3, x2
    sra  x16, x3, x2
    addi x17, x1, -2048
    addi x18, x1, 2047
    slti x19, x2, -4
    sltiu x20, x2, -1
    sltiu x21, x0, 1
    xori x22, x1, -1
    ori  x23, x1, 0x7F0
    andi x24, x1, -256
    slli x25, x1, 31
    srli x26, x3, 31
    srai x27, x3, 31
    slli x28, x1, 0
    srai x29, x2, 1
    lui  x1, 0xFFFFF
    lui  x2, 0x00001
    auipc x3, 0
    auipc x4, 0x80000
    add  x0, x1, x2
    addi x5, x0, 0
    fence
    sw   x4, 0(x31)
    sw   x3, 4(x31)
    sw   x0, 8(x31)
    ebreak
