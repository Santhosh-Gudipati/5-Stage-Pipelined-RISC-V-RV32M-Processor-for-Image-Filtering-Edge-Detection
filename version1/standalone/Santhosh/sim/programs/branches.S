.section .text
.globl _start
_start:
    li   x31, 0x10000
    li   x1, -1
    li   x2, 1
    li   x3, 1
    li   x10, 0
    li   x11, 0
    li   x12, 0
    beq x2, x3, t0
    addi x10, x10, 1
    sw   x10, 0(x31)
t0:
    addi x11, x11, 1
    beq x1, x2, t1
    addi x10, x10, 2
    sw   x10, 4(x31)
t1:
    addi x11, x11, 1
    bne x1, x2, t2
    addi x10, x10, 4
    sw   x10, 8(x31)
t2:
    addi x11, x11, 1
    bne x2, x3, t3
    addi x10, x10, 8
    sw   x10, 12(x31)
t3:
    addi x11, x11, 1
    blt x1, x2, t4
    addi x10, x10, 16
    sw   x10, 16(x31)
t4:
    addi x11, x11, 1
    blt x2, x1, t5
    addi x10, x10, 32
    sw   x10, 20(x31)
t5:
    addi x11, x11, 1
    bge x2, x1, t6
    addi x10, x10, 64
    sw   x10, 24(x31)
t6:
    addi x11, x11, 1
    bge x1, x2, t7
    addi x10, x10, 128
    sw   x10, 28(x31)
t7:
    addi x11, x11, 1
    bge x2, x3, t8
    addi x10, x10, 256
    sw   x10, 32(x31)
t8:
    addi x11, x11, 1
    bltu x2, x1, t9
    addi x10, x10, 512
    sw   x10, 36(x31)
t9:
    addi x11, x11, 1
    bltu x1, x2, t10
    addi x10, x10, 1
    sw   x10, 40(x31)
t10:
    addi x11, x11, 1
    bgeu x1, x2, t11
    addi x10, x10, 2
    sw   x10, 44(x31)
t11:
    addi x11, x11, 1
    bgeu x2, x1, t12
    addi x10, x10, 4
    sw   x10, 48(x31)
t12:
    addi x11, x11, 1
    bgeu x2, x3, t13
    addi x10, x10, 8
    sw   x10, 52(x31)
t13:
    addi x11, x11, 1
    li   x5, 0
    li   x6, 25
loop:
    addi x5, x5, 1
    blt  x5, x6, loop
    jal  x1, function
    addi x12, x12, 7
    j    after
function:
    addi x12, x0, 100
    ret
after:
    la   x7, odd_target
    addi x7, x7, 1
    jalr x8, 0(x7)
    sw   x7, 200(x31)
odd_target:
    jal  x0, skip_two
    sw   x1, 204(x31)
    sw   x1, 208(x31)
skip_two:
    beq  x0, x0, over
    sw   x1, 212(x31)
over:
    sw   x5, 216(x31)
    ebreak
