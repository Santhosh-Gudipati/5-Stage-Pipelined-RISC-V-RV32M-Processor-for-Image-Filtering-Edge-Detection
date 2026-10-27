.section .text
.globl _start
_start:
    li   x31, 0x10000
    li   x1, 0x1111
    sw   x1, 0(x31)
    la   x2, 1f
    jalr x0, 2(x2)
    nop
1:
    nop
    sw   x1, 4(x31)
    sw   x1, 8(x31)
    ebreak
