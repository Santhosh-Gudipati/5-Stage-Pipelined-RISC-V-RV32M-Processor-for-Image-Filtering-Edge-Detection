.section .text
.globl _start
_start:
    li   x31, 0x10000
    li   x1, 0x80FF7F01
    sw   x1, 0(x31)
    lb   x2, 0(x31)
    lb   x3, 1(x31)
    lb   x4, 2(x31)
    lb   x5, 3(x31)
    lbu  x6, 1(x31)
    lbu  x7, 3(x31)
    lh   x8, 0(x31)
    lh   x9, 2(x31)
    lhu  x10, 2(x31)
    lhu  x11, 0(x31)
    lw   x12, 0(x31)
    li   x13, 0xA1B2C3D4
    sb   x13, 16(x31)
    sb   x13, 21(x31)
    sb   x13, 26(x31)
    sb   x13, 31(x31)
    sh   x13, 32(x31)
    sh   x13, 38(x31)
    sw   x13, 40(x31)
    lw   x14, 16(x31)
    lw   x15, 20(x31)
    lw   x16, 24(x31)
    lw   x17, 28(x31)
    lw   x18, 32(x31)
    lw   x19, 36(x31)
    addi x20, x31, 2047
    sb   x13, 1(x20)
    lbu  x21, 1(x20)
    addi x22, x31, 64
    sw   x1, -16(x22)
    lw   x23, -16(x22)
    li   x24, 0x1FFFC
    sw   x1, 0(x24)
    lw   x25, 0(x24)
    ebreak
