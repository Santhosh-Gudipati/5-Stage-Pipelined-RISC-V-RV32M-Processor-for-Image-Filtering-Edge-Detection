.section .text
.globl _start
_start:
    li   x31, 0x10000
    li   x1, 0x1111
    sw   x1, 0(x31)
    lw   x2, 0(x31)
    .word 0xFFFFFFFF
    sw   x1, 4(x31)
    sw   x1, 8(x31)
    ebreak
