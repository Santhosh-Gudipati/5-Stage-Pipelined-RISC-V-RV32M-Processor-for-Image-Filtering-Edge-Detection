.section .text
.globl _start
_start:
    li   x31, 0x10000
    li   x1, 0x1111
    sw   x1, 0(x31)
    li   x2, 77
    li   x3, 0x30000
    div  x4, x2, x1
    lw   x5, 0(x3)
    sw   x1, 4(x31)
    sw   x1, 8(x31)
    ebreak
