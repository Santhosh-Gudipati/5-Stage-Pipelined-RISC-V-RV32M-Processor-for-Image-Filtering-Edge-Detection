.section .text
.globl _start
_start:
    li   x31, 0x10000
    addi x1, x0, 5
    add  x2, x1, x1
    sub  x3, x2, x1
    addi x4, x0, 9
    addi x20, x0, 1
    add  x5, x20, x4
    add  x6, x4, x20
    addi x7, x0, 11
    nop
    nop
    add  x8, x7, x7
    addi x9, x0, 1
    addi x9, x9, 2
    addi x9, x9, 4
    add  x10, x9, x9
    li   x11, 0x0000AAAA
    sw   x11, 0(x31)
    lw   x12, 0(x31)
    addi x13, x12, 1
    lw   x14, 0(x31)
    add  x15, x1, x14
    lw   x16, 0(x31)
    sw   x16, 4(x31)
    lw   x17, 4(x31)
    beq  x17, x11, l1
    sw   x0, 8(x31)
l1:
    la   x18, l2
    sw   x18, 12(x31)
    lw   x19, 12(x31)
    jalr x0, 0(x19)
    sw   x0, 16(x31)
l2:
    lw   x21, 0(x31)
    mul  x22, x21, x21
    lw   x23, 0(x31)
    lw   x24, 4(x31)
    add  x25, x23, x24
    sw   x31, 20(x31)
    lw   x26, 20(x31)
    lw   x27, 0(x26)
    mul  x28, x1, x2
    addi x29, x28, 1
    bne  x28, x29, l3
    sw   x0, 24(x31)
l3:
    addi x5, x0, 42
    sw   x0, 52(x31)
    add  x6, x5, x5
    addi x7, x0, 99
    lw   x8, 52(x31)
    sub  x9, x7, x5
    addi x12, x0, -3
    sw   x5, 56(x31)
    sw   x12, 60(x31)
    addi x0, x0, 77
    add  x30, x0, x0
    sw   x13, 28(x31)
    sw   x15, 32(x31)
    sw   x25, 36(x31)
    sw   x27, 40(x31)
    sw   x30, 44(x31)
    sw   x10, 48(x31)
    ebreak
