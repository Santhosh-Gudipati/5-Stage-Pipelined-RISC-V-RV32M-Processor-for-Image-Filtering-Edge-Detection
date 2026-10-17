.section .text
.globl _start
_start:
    li   x31, 0x10000
    li   x1, 0x1111
    sw   x1, 0(x31)
    li   x2, 0x40000000
    sw   x1, 0(x2)
    sw   x1, 4(x31)
    sw   x1, 8(x31)
    ebreak
