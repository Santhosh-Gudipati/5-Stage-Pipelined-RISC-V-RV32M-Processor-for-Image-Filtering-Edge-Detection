.section .text
.globl _start
_start:
    li   x31, 0x10000
    li   x1, 0x10aded22
    li   x2, 0x823b90f7
    li   x3, 0xfbdaff32
    li   x4, 0xf54178b0
    li   x5, 0x4331229f
    li   x6, 0x447c1daa
    li   x7, 0x3e60b34d
    li   x8, 0xa9374f5e
    li   x9, 0xa0bc4905
    li   x10, 0x56285783
    li   x11, 0xc21c4ab2
    li   x12, 0x8535661f
    li   x13, 0xbe546ac1
    li   x14, 0xaa61f5aa
    li   x15, 0x1468ec39
    li   x16, 0x94c8a43c
    li   x17, 0xa4e2ee8a
    li   x18, 0xac9fc05b
    li   x19, 0x167ec503
    li   x20, 0x90c9b3af
    li   x21, 0x3f29215f
    li   x22, 0x9a389e9d
    li   x23, 0x8705b73b
    li   x24, 0x64c96245
    li   x25, 0x11901951
    li   x26, 0xf66eb8bd
    li   x27, 0x817e1232
    li   x28, 0xfa2c1cf1
    li   x29, 0x22265a78
    sb x28, 180(x31)
    lbu x20, 180(x31)
    and x13, x23, x24
    sra x19, x23, x18
    add x9, x10, x16
    andi x13, x3, 853
    sltiu x25, x10, 1353
    bltu x21, x10, r0
    addi x16, x16, 1
    xor  x21, x21, x16
r0:
    remu x29, x24, x21
    slt x25, x3, x11
    mulhu x3, x12, x29
    andi x29, x29, 1950
    sh x1, 448(x31)
    lh x12, 448(x31)
    sb x18, 256(x31)
    lbu x9, 256(x31)
    sb x25, 186(x31)
    lb x28, 186(x31)
    add  x19, x28, x19
    sh x20, 118(x31)
    lhu x21, 118(x31)
    add  x25, x21, x25
    sltu x6, x1, x21
    bne x16, x29, r1
    addi x5, x5, 1
    xor  x16, x16, x5
r1:
    slt x2, x21, x26
    mulh x6, x9, x21
    and x25, x20, x2
    or x17, x5, x25
    sw x2, 24(x31)
    lw x9, 24(x31)
    add  x18, x9, x18
    sltu x3, x26, x17
    sub x2, x29, x1
    slt x14, x4, x2
    or x13, x22, x22
    bltu x5, x14, r2
    addi x28, x28, 1
    xor  x5, x5, x28
r2:
    or x4, x23, x10
    and x9, x20, x14
    mul x20, x23, x1
    or x16, x22, x13
    lui  x9, 0x362a2
    lui  x1, 0x54b02
    mul x27, x28, x2
    sub x22, x14, x10
    bltu x24, x23, r3
    addi x21, x21, 1
    xor  x24, x24, x21
r3:
    sra x12, x18, x7
    sb x16, 47(x31)
    lbu x3, 47(x31)
    sh x21, 40(x31)
    lh x4, 40(x31)
    add  x4, x4, x4
    srli x9, x12, 13
    rem x3, x12, x29
    slli x14, x25, 12
    sh x1, 248(x31)
    lhu x1, 248(x31)
    rem x4, x15, x19
    srli x28, x24, 17
    sll x11, x21, x23
    sll x4, x26, x20
    slt x4, x14, x14
    and x10, x5, x26
    lui  x6, 0xa8c46
    srai x23, x5, 13
    ori x16, x8, -477
    div x27, x14, x22
    sb x18, 438(x31)
    lb x8, 438(x31)
    add  x16, x8, x16
    sltiu x27, x5, -279
    srai x15, x2, 0
    sub x15, x27, x13
    ori x13, x12, 1037
    andi x3, x28, -821
    and x1, x14, x25
    sub x6, x8, x15
    and x16, x20, x15
    sh x25, 22(x31)
    lh x4, 22(x31)
    add x5, x10, x11
    mulhsu x17, x23, x26
    addi x23, x19, -1454
    blt x10, x24, r4
    addi x3, x3, 1
    xor  x10, x10, x3
r4:
    sltiu x19, x6, 1658
    sb x6, 394(x31)
    lb x26, 394(x31)
    add  x22, x26, x22
    xor x25, x21, x7
    mulhu x12, x27, x25
    slti x6, x27, 1706
    slti x7, x19, -1622
    bgeu x3, x7, r5
    addi x21, x21, 1
    xor  x3, x3, x21
r5:
    sub x23, x18, x29
    sub x1, x16, x14
    sw x13, 168(x31)
    lw x27, 168(x31)
    add  x2, x27, x2
    or x13, x6, x16
    sll x21, x17, x23
    mulhsu x4, x5, x11
    slt x9, x10, x23
    bge x2, x28, r6
    addi x24, x24, 1
    xor  x2, x2, x24
r6:
    beq x18, x2, r7
    addi x22, x22, 1
    xor  x18, x18, x22
r7:
    sub x26, x11, x16
    or x18, x7, x5
    add x18, x13, x14
    srai x24, x10, 22
    sll x11, x21, x18
    sb x9, 102(x31)
    lb x22, 102(x31)
    sb x24, 86(x31)
    lbu x7, 86(x31)
    sll x18, x29, x21
    sltiu x20, x29, -194
    divu x13, x2, x1
    sra x16, x29, x17
    lui  x5, 0x5e91d
    xor x3, x22, x7
    bne x17, x29, r8
    addi x11, x11, 1
    xor  x17, x17, x11
r8:
    lui  x17, 0x687a3
    add x20, x15, x24
    slli x26, x3, 1
    bgeu x23, x3, r9
    addi x15, x15, 1
    xor  x23, x23, x15
r9:
    srai x19, x9, 3
    ori x4, x10, 1814
    ori x27, x12, 1538
    srli x22, x7, 1
    remu x4, x25, x17
    andi x4, x2, -2005
    sw x12, 492(x31)
    lw x26, 492(x31)
    add  x8, x26, x8
    slli x1, x13, 11
    slli x15, x15, 0
    sltu x9, x11, x14
    and x27, x5, x21
    divu x28, x14, x22
    srai x15, x15, 24
    sltu x14, x1, x5
    sw x12, 272(x31)
    lw x16, 272(x31)
    sh x9, 288(x31)
    lh x4, 288(x31)
    add  x29, x4, x29
    mulh x8, x20, x11
    or x25, x16, x14
    slti x17, x26, 1158
    sra x17, x20, x14
    sltiu x4, x21, 765
    sw x22, 284(x31)
    lw x9, 284(x31)
    sb x27, 456(x31)
    lb x20, 456(x31)
    add  x1, x20, x1
    or x6, x19, x2
    or x7, x16, x2
    xor x8, x21, x13
    lui  x9, 0x7a4c4
    sh x28, 152(x31)
    lhu x27, 152(x31)
    add  x22, x27, x22
    sltu x8, x2, x1
    addi x6, x15, -52
    remu x13, x11, x14
    sh x29, 50(x31)
    lh x16, 50(x31)
    add  x5, x16, x5
    xori x6, x8, -1676
    sb x22, 248(x31)
    lbu x20, 248(x31)
    divu x29, x12, x8
    bltu x1, x2, r10
    addi x11, x11, 1
    xor  x1, x1, x11
r10:
    bgeu x9, x16, r11
    addi x10, x10, 1
    xor  x9, x9, x10
r11:
    blt x21, x20, r12
    addi x15, x15, 1
    xor  x21, x21, x15
r12:
    sh x18, 406(x31)
    lh x26, 406(x31)
    mulhsu x3, x15, x26
    bgeu x11, x23, r13
    addi x27, x27, 1
    xor  x11, x11, x27
r13:
    lui  x22, 0xc5680
    mulhsu x13, x7, x10
    sb x20, 273(x31)
    lbu x7, 273(x31)
    addi x3, x7, -184
    andi x21, x5, -693
    xori x18, x22, 246
    or x9, x17, x25
    mulhsu x6, x14, x17
    remu x14, x22, x14
    remu x10, x27, x18
    mulhsu x21, x26, x4
    mulhu x15, x4, x9
    sltu x14, x29, x15
    ori x7, x16, 1383
    sltiu x7, x14, -1195
    slt x20, x2, x23
    mulhu x29, x13, x26
    and x5, x27, x28
    beq x24, x15, r14
    addi x4, x4, 1
    xor  x24, x24, x4
r14:
    sltiu x10, x5, 1109
    sh x4, 440(x31)
    lh x14, 440(x31)
    add  x4, x14, x4
    lui  x24, 0xa2fc1
    bge x20, x28, r15
    addi x1, x1, 1
    xor  x20, x20, x1
r15:
    remu x27, x16, x12
    beq x3, x21, r16
    addi x12, x12, 1
    xor  x3, x3, x12
r16:
    rem x2, x6, x20
    add x26, x20, x21
    sb x9, 252(x31)
    lbu x21, 252(x31)
    add  x25, x21, x25
    remu x19, x14, x18
    addi x14, x26, -1013
    bgeu x13, x5, r17
    addi x15, x15, 1
    xor  x13, x13, x15
r17:
    srli x1, x17, 14
    xor x3, x27, x29
    mul x1, x24, x27
    lui  x5, 0x895cf
    andi x4, x16, 1975
    divu x2, x22, x17
    srl x7, x7, x20
    sub x5, x25, x17
    add x21, x11, x29
    rem x4, x5, x12
    sb x9, 140(x31)
    lbu x2, 140(x31)
    xor x4, x29, x15
    mulhu x28, x18, x13
    lui  x17, 0x9b662
    sh x5, 118(x31)
    lh x3, 118(x31)
    add  x14, x3, x14
    beq x19, x14, r18
    addi x20, x20, 1
    xor  x19, x19, x20
r18:
    sh x18, 236(x31)
    lh x10, 236(x31)
    add x3, x10, x2
    slli x29, x20, 6
    sb x18, 283(x31)
    lb x22, 283(x31)
    add  x10, x22, x10
    sb x1, 169(x31)
    lbu x11, 169(x31)
    add  x20, x11, x20
    addi x27, x1, -1061
    xor x2, x23, x3
    bge x8, x10, r19
    addi x26, x26, 1
    xor  x8, x8, x26
r19:
    sll x20, x6, x4
    sll x5, x7, x17
    srl x6, x9, x29
    lui  x6, 0xdc060
    srl x20, x18, x7
    sll x14, x24, x29
    blt x13, x12, r20
    addi x23, x23, 1
    xor  x13, x13, x23
r20:
    sub x21, x6, x21
    srli x17, x17, 31
    and x25, x3, x20
    lui  x7, 0x45975
    rem x11, x2, x4
    and x9, x13, x25
    xor x28, x16, x18
    lui  x18, 0xc9d4b
    sra x23, x25, x25
    mul x5, x4, x20
    remu x21, x19, x15
    sub x12, x20, x17
    sll x15, x14, x22
    ori x21, x9, 552
    blt x28, x15, r21
    addi x25, x25, 1
    xor  x28, x28, x25
r21:
    srli x10, x14, 27
    srl x28, x15, x15
    xor x10, x13, x1
    sra x29, x7, x12
    sh x21, 340(x31)
    lh x28, 340(x31)
    add  x19, x28, x19
    remu x25, x29, x19
    bgeu x8, x9, r22
    addi x26, x26, 1
    xor  x8, x8, x26
r22:
    lui  x26, 0xdbd57
    sll x16, x22, x2
    rem x11, x29, x18
    srl x2, x11, x12
    sh x27, 222(x31)
    lhu x13, 222(x31)
    slti x19, x7, 830
    srl x17, x8, x29
    lui  x1, 0xdeeb0
    sw x16, 340(x31)
    lw x4, 340(x31)
    add  x19, x4, x19
    xor x26, x5, x19
    lui  x4, 0x9919d
    sw x28, 88(x31)
    lw x5, 88(x31)
    add  x20, x5, x20
    sb x7, 483(x31)
    lbu x10, 483(x31)
    bge x24, x15, r23
    addi x22, x22, 1
    xor  x24, x24, x22
r23:
    add x15, x2, x29
    sltu x6, x24, x21
    add x17, x5, x17
    sh x19, 112(x31)
    lh x9, 112(x31)
    add  x24, x9, x24
    beq x20, x19, r24
    addi x18, x18, 1
    xor  x20, x20, x18
r24:
    add x7, x7, x12
    sra x9, x15, x6
    sltu x25, x5, x24
    mulhu x10, x14, x6
    sh x3, 114(x31)
    lh x4, 114(x31)
    add  x22, x4, x22
    sh x5, 140(x31)
    lh x15, 140(x31)
    add  x29, x15, x29
    sb x4, 189(x31)
    lbu x22, 189(x31)
    add  x29, x22, x29
    srai x2, x15, 9
    sh x25, 6(x31)
    lhu x24, 6(x31)
    mul x23, x29, x11
    bne x22, x19, r25
    addi x4, x4, 1
    xor  x22, x22, x4
r25:
    mulh x26, x20, x12
    slt x18, x13, x22
    bge x16, x4, r26
    addi x13, x13, 1
    xor  x16, x16, x13
r26:
    mul x20, x5, x5
    sh x5, 472(x31)
    lhu x2, 472(x31)
    add  x6, x2, x6
    mulhu x3, x24, x19
    srl x19, x4, x29
    xor x1, x16, x2
    mulhu x20, x28, x29
    bgeu x28, x19, r27
    addi x15, x15, 1
    xor  x28, x28, x15
r27:
    sb x5, 421(x31)
    lb x1, 421(x31)
    sh x4, 144(x31)
    lh x14, 144(x31)
    srai x13, x28, 21
    blt x3, x17, r28
    addi x28, x28, 1
    xor  x3, x3, x28
r28:
    lui  x27, 0xc9681
    mulhsu x6, x12, x3
    xor x3, x16, x6
    sub x22, x24, x24
    remu x22, x27, x20
    sra x29, x11, x3
    lui  x6, 0xd2def
    beq x12, x25, r29
    addi x2, x2, 1
    xor  x12, x12, x2
r29:
    sb x11, 237(x31)
    lbu x28, 237(x31)
    add  x3, x28, x3
    sltiu x20, x12, 1729
    mul x3, x6, x13
    bge x10, x26, r30
    addi x12, x12, 1
    xor  x10, x10, x12
r30:
    divu x22, x19, x2
    srl x9, x14, x12
    xor x23, x25, x4
    andi x4, x8, 1552
    sh x19, 506(x31)
    lh x17, 506(x31)
    mulh x3, x8, x17
    bge x19, x6, r31
    addi x8, x8, 1
    xor  x19, x19, x8
r31:
    sh x19, 470(x31)
    lh x4, 470(x31)
    add  x23, x4, x23
    srli x11, x28, 19
    addi x3, x16, 489
    sb x2, 270(x31)
    lbu x17, 270(x31)
    mulhsu x20, x2, x21
    srli x20, x21, 4
    xori x2, x19, 127
    sb x8, 51(x31)
    lbu x23, 51(x31)
    add  x27, x23, x27
    ori x19, x21, 1062
    lui  x18, 0x66306
    sh x18, 14(x31)
    lh x6, 14(x31)
    add  x1, x6, x1
    lui  x13, 0x1cc16
    remu x13, x6, x19
    sltiu x11, x5, 67
    add x23, x26, x29
    and x28, x18, x21
    lui  x3, 0x33068
    srl x13, x12, x4
    sb x3, 370(x31)
    lbu x19, 370(x31)
    add  x29, x19, x29
    slli x28, x3, 17
    slti x28, x9, 2035
    add x19, x22, x8
    slli x8, x24, 29
    bltu x14, x6, r32
    addi x5, x5, 1
    xor  x14, x14, x5
r32:
    beq x22, x6, r33
    addi x12, x12, 1
    xor  x22, x22, x12
r33:
    bne x25, x24, r34
    addi x4, x4, 1
    xor  x25, x25, x4
r34:
    div x4, x29, x16
    slti x6, x11, 282
    or x13, x3, x18
    bge x27, x23, r35
    addi x14, x14, 1
    xor  x27, x27, x14
r35:
    srli x8, x12, 28
    sll x13, x19, x11
    slt x26, x8, x22
    add x2, x15, x10
    addi x4, x24, -688
    sw x1, 112(x31)
    lw x18, 112(x31)
    add  x5, x18, x5
    divu x21, x9, x17
    and x4, x3, x23
    sub x14, x12, x28
    or x29, x6, x18
    lui  x25, 0xd44d4
    srl x24, x24, x7
    sll x20, x2, x26
    sh x4, 452(x31)
    lhu x16, 452(x31)
    add  x15, x16, x15
    mulh x21, x10, x5
    sb x5, 297(x31)
    lbu x26, 297(x31)
    beq x23, x23, r36
    addi x20, x20, 1
    xor  x23, x23, x20
r36:
    lui  x22, 0xa77ef
    divu x26, x1, x17
    srl x7, x10, x27
    xor x5, x21, x12
    rem x21, x28, x11
    mul x19, x4, x29
    div x1, x6, x21
    slt x27, x29, x2
    sltiu x5, x20, -336
    xor x17, x9, x15
    lui  x9, 0xba18f
    sb x19, 31(x31)
    lbu x7, 31(x31)
    add  x11, x7, x11
    divu x10, x20, x25
    srl x5, x28, x17
    or x12, x10, x7
    bltu x10, x14, r37
    addi x25, x25, 1
    xor  x10, x10, x25
r37:
    div x17, x8, x1
    and x25, x20, x1
    slli x28, x17, 1
    sh x7, 56(x31)
    lh x2, 56(x31)
    add  x20, x2, x20
    srl x23, x29, x2
    lui  x8, 0x03330
    add x27, x2, x10
    sb x4, 356(x31)
    lbu x18, 356(x31)
    xor x27, x23, x8
    sra x18, x18, x4
    sll x4, x19, x16
    sra x10, x22, x26
    xor x28, x10, x25
    sb x19, 40(x31)
    lb x4, 40(x31)
    xor x29, x6, x17
    srli x5, x14, 13
    mulh x24, x21, x10
    and x14, x28, x3
    rem x1, x4, x8
    xor x9, x7, x8
    sh x4, 484(x31)
    lh x9, 484(x31)
    lui  x7, 0x3d663
    sh x6, 324(x31)
    lh x17, 324(x31)
    add  x19, x17, x19
    slt x7, x8, x16
    lui  x1, 0x7640e
    sra x12, x18, x11
    sub x21, x28, x21
    ori x2, x2, 1677
    bgeu x16, x21, r38
    addi x26, x26, 1
    xor  x16, x16, x26
r38:
    sh x16, 260(x31)
    lh x4, 260(x31)
    xor x5, x21, x13
    sb x13, 202(x31)
    lb x11, 202(x31)
    add  x28, x11, x28
    beq x26, x15, r39
    addi x1, x1, 1
    xor  x26, x26, x1
r39:
    lui  x5, 0xcb76d
    ori x3, x13, 1077
    xori x21, x16, -1185
    bgeu x10, x4, r40
    addi x14, x14, 1
    xor  x10, x10, x14
r40:
    sub x23, x4, x25
    sub x13, x1, x18
    andi x28, x6, -1622
    or x2, x7, x26
    remu x24, x14, x7
    ori x29, x20, -808
    ori x1, x27, 1006
    xori x20, x15, -1210
    sh x4, 194(x31)
    lhu x2, 194(x31)
    beq x23, x20, r41
    addi x23, x23, 1
    xor  x23, x23, x23
r41:
    remu x2, x1, x18
    addi x4, x9, -1218
    slt x22, x22, x14
    sb x19, 125(x31)
    lb x22, 125(x31)
    add  x10, x22, x10
    lui  x12, 0xeb069
    srl x8, x18, x22
    sltu x27, x26, x13
    add x11, x17, x24
    addi x13, x20, -100
    sll x24, x9, x17
    sra x22, x4, x21
    sltu x13, x22, x20
    bgeu x21, x18, r42
    addi x18, x18, 1
    xor  x21, x21, x18
r42:
    sh x26, 2(x31)
    lhu x1, 2(x31)
    add  x25, x1, x25
    sb x20, 458(x31)
    lbu x16, 458(x31)
    add  x2, x16, x2
    sub x9, x5, x9
    bne x27, x2, r43
    addi x16, x16, 1
    xor  x27, x27, x16
r43:
    sh x18, 446(x31)
    lhu x13, 446(x31)
    add  x13, x13, x13
    add x16, x18, x4
    sh x13, 378(x31)
    lh x24, 378(x31)
    sltu x4, x5, x17
    or x21, x2, x11
    sra x14, x26, x14
    bge x27, x10, r44
    addi x2, x2, 1
    xor  x27, x27, x2
r44:
    rem x9, x5, x14
    bltu x7, x5, r45
    addi x21, x21, 1
    xor  x7, x7, x21
r45:
    blt x18, x15, r46
    addi x9, x9, 1
    xor  x18, x18, x9
r46:
    bltu x1, x14, r47
    addi x20, x20, 1
    xor  x1, x1, x20
r47:
    sh x12, 484(x31)
    lhu x23, 484(x31)
    add  x1, x23, x1
    divu x7, x19, x9
    bge x15, x2, r48
    addi x29, x29, 1
    xor  x15, x15, x29
r48:
    sb x3, 31(x31)
    lbu x12, 31(x31)
    mulhsu x20, x6, x18
    sh x4, 158(x31)
    lh x12, 158(x31)
    blt x2, x2, r49
    addi x29, x29, 1
    xor  x2, x2, x29
r49:
    bge x4, x14, r50
    addi x14, x14, 1
    xor  x4, x4, x14
r50:
    slli x22, x13, 26
    xor x9, x13, x28
    and x24, x15, x2
    rem x21, x11, x17
    srai x18, x29, 29
    sra x23, x20, x8
    sb x7, 266(x31)
    lb x14, 266(x31)
    sh x26, 90(x31)
    lhu x29, 90(x31)
    add  x17, x29, x17
    sll x16, x29, x26
    addi x13, x3, 1254
    slti x7, x12, -1918
    mulhu x13, x20, x24
    sltiu x24, x6, -1471
    sub x28, x17, x17
    or x26, x20, x1
    sltu x12, x4, x1
    sh x27, 328(x31)
    lh x11, 328(x31)
    bgeu x2, x8, r51
    addi x28, x28, 1
    xor  x2, x2, x28
r51:
    lui  x12, 0x4fba5
    mulhu x9, x15, x13
    xori x18, x3, -1349
    bltu x7, x6, r52
    addi x19, x19, 1
    xor  x7, x7, x19
r52:
    lui  x26, 0xd6bb0
    sh x4, 100(x31)
    lh x19, 100(x31)
    lui  x23, 0xd0bb8
    srl x21, x27, x28
    or x9, x22, x1
    blt x12, x22, r53
    addi x9, x9, 1
    xor  x12, x12, x9
r53:
    mulh x2, x15, x1
    xor x11, x8, x5
    mul x12, x15, x28
    beq x20, x11, r54
    addi x20, x20, 1
    xor  x20, x20, x20
r54:
    sub x11, x7, x17
    srli x29, x16, 9
    sltu x11, x18, x27
    sb x16, 186(x31)
    lb x27, 186(x31)
    add  x21, x27, x21
    mulh x29, x21, x11
    sll x5, x2, x8
    mulh x13, x28, x3
    slt x8, x16, x12
    sll x2, x1, x12
    sw x28, 44(x31)
    lw x17, 44(x31)
    add  x27, x17, x27
    bgeu x15, x18, r55
    addi x24, x24, 1
    xor  x15, x15, x24
r55:
    andi x7, x2, 1314
    slt x24, x22, x22
    srl x23, x22, x5
    sh x21, 474(x31)
    lh x6, 474(x31)
    add  x12, x6, x12
    and x18, x13, x5
    srl x25, x25, x14
    sub x25, x18, x12
    bge x3, x10, r56
    addi x10, x10, 1
    xor  x3, x3, x10
r56:
    andi x26, x20, 1175
    sb x3, 392(x31)
    lb x13, 392(x31)
    slt x11, x3, x25
    lui  x2, 0xd60c8
    and x2, x11, x24
    sh x15, 500(x31)
    lh x21, 500(x31)
    add  x3, x21, x3
    and x6, x29, x27
    srl x26, x25, x10
    slli x19, x18, 6
    srai x27, x13, 24
    sltu x26, x29, x15
    lui  x6, 0x8c2dc
    sb x17, 263(x31)
    lb x5, 263(x31)
    add  x12, x5, x12
    sh x15, 16(x31)
    lh x4, 16(x31)
    sltu x23, x16, x18
    mulhsu x9, x17, x10
    sb x14, 218(x31)
    lbu x14, 218(x31)
    add  x25, x14, x25
    mul x24, x2, x28
    sh x18, 248(x31)
    lh x5, 248(x31)
    add  x10, x5, x10
    sll x22, x13, x19
    sra x4, x26, x23
    sb x8, 362(x31)
    lb x17, 362(x31)
    add  x24, x17, x24
    sh x10, 408(x31)
    lhu x18, 408(x31)
    divu x2, x6, x8
    bne x20, x26, r57
    addi x19, x19, 1
    xor  x20, x20, x19
r57:
    sw x16, 412(x31)
    lw x18, 412(x31)
    beq x2, x13, r58
    addi x24, x24, 1
    xor  x2, x2, x24
r58:
    sw x22, 72(x31)
    lw x23, 72(x31)
    sh x12, 64(x31)
    lhu x20, 64(x31)
    add  x8, x20, x8
    xor x6, x14, x8
    sh x28, 458(x31)
    lh x29, 458(x31)
    add  x6, x29, x6
    rem x21, x29, x6
    addi x18, x9, 1391
    sltu x2, x12, x27
    xor x23, x11, x19
    sb x29, 116(x31)
    lb x9, 116(x31)
    add  x28, x9, x28
    add x16, x29, x16
    bge x13, x7, r59
    addi x6, x6, 1
    xor  x13, x13, x6
r59:
    slti x19, x6, -446
    sll x20, x17, x22
    and x1, x28, x28
    lui  x2, 0x9806b
    andi x9, x15, -204
    ori x9, x18, -591
    xor x10, x10, x19
    sw x17, 348(x31)
    lw x29, 348(x31)
    sra x13, x22, x15
    xor x12, x2, x12
    slti x15, x5, -1032
    xor x24, x15, x27
    sw x25, 260(x31)
    lw x19, 260(x31)
    or x1, x17, x26
    bltu x4, x11, r60
    addi x5, x5, 1
    xor  x4, x4, x5
r60:
    bgeu x17, x23, r61
    addi x9, x9, 1
    xor  x17, x17, x9
r61:
    add x23, x16, x23
    bgeu x14, x24, r62
    addi x2, x2, 1
    xor  x14, x14, x2
r62:
    sra x12, x19, x18
    xori x7, x28, 431
    add x19, x21, x14
    sltiu x20, x2, 2017
    slt x7, x2, x8
    slt x26, x15, x23
    or x11, x6, x21
    xori x19, x13, -265
    sh x16, 444(x31)
    lhu x19, 444(x31)
    lui  x4, 0x59a71
    sub x4, x12, x27
    slt x4, x5, x10
    xor x15, x16, x2
    sltu x9, x20, x17
    or x12, x11, x12
    lui  x9, 0xd401c
    sw x1, 172(x31)
    lw x14, 172(x31)
    add  x20, x14, x20
    bne x17, x20, r63
    addi x23, x23, 1
    xor  x17, x17, x23
r63:
    sll x21, x23, x8
    mulh x27, x11, x23
    slt x7, x18, x11
    sw x8, 264(x31)
    lw x21, 264(x31)
    add  x1, x21, x1
    xor x15, x17, x9
    mul x6, x18, x23
    add x17, x18, x28
    xor x15, x11, x25
    add x26, x19, x13
    sb x20, 179(x31)
    lbu x14, 179(x31)
    add  x22, x14, x22
    and x28, x2, x23
    xori x6, x14, -803
    bge x23, x4, r64
    addi x21, x21, 1
    xor  x23, x23, x21
r64:
    sb x24, 346(x31)
    lb x5, 346(x31)
    add  x20, x5, x20
    sb x19, 87(x31)
    lbu x26, 87(x31)
    add  x23, x26, x23
    bge x20, x7, r65
    addi x9, x9, 1
    xor  x20, x20, x9
r65:
    mulhu x19, x8, x26
    sub x20, x14, x2
    sh x24, 392(x31)
    lhu x13, 392(x31)
    remu x5, x28, x27
    lui  x25, 0xf0a64
    add x21, x22, x10
    sltiu x1, x20, 1905
    lui  x5, 0x71d94
    bgeu x6, x4, r66
    addi x2, x2, 1
    xor  x6, x6, x2
r66:
    remu x10, x19, x19
    sra x16, x16, x29
    lui  x23, 0xf0dc9
    andi x28, x11, 2030
    lui  x9, 0xd7fca
    or x16, x11, x4
    sb x17, 251(x31)
    lbu x4, 251(x31)
    add  x8, x4, x8
    sh x11, 0(x31)
    lh x18, 0(x31)
    add  x21, x18, x21
    srl x2, x25, x12
    sub x6, x16, x22
    sh x1, 222(x31)
    lhu x29, 222(x31)
    add x16, x20, x19
    srl x23, x3, x28
    beq x27, x13, r67
    addi x1, x1, 1
    xor  x27, x27, x1
r67:
    xor x3, x16, x4
    xor x1, x17, x13
    and x21, x18, x22
    or x5, x29, x22
    xor x11, x11, x24
    sb x10, 222(x31)
    lbu x29, 222(x31)
    add  x20, x29, x20
    bne x8, x21, r68
    addi x5, x5, 1
    xor  x8, x8, x5
r68:
    or x9, x10, x24
    mulh x4, x5, x14
    lui  x25, 0xb94b6
    bne x19, x19, r69
    addi x8, x8, 1
    xor  x19, x19, x8
r69:
    sb x8, 49(x31)
    lbu x16, 49(x31)
    srli x10, x19, 22
    srl x9, x29, x4
    xor x29, x6, x16
    sw x12, 48(x31)
    lw x4, 48(x31)
    add  x19, x4, x19
    add x2, x25, x23
    add x13, x7, x1
    xor x20, x26, x9
    srli x14, x28, 0
    sb x14, 118(x31)
    lbu x16, 118(x31)
    add  x8, x16, x8
    andi x13, x21, 1221
    sb x18, 323(x31)
    lbu x22, 323(x31)
    add  x16, x22, x16
    lui  x23, 0x1aeb6
    blt x27, x10, r70
    addi x11, x11, 1
    xor  x27, x27, x11
r70:
    sh x26, 172(x31)
    lh x12, 172(x31)
    sll x10, x24, x14
    rem x29, x3, x26
    divu x3, x19, x2
    remu x17, x19, x14
    mul x25, x24, x20
    divu x19, x22, x3
    rem x20, x27, x5
    slt x26, x27, x12
    sub x25, x13, x9
    bne x18, x7, r71
    addi x9, x9, 1
    xor  x18, x18, x9
r71:
    sra x21, x27, x9
    div x5, x5, x22
    sb x1, 337(x31)
    lbu x15, 337(x31)
    add  x29, x15, x29
    add x15, x28, x9
    sw x18, 408(x31)
    lw x3, 408(x31)
    add  x8, x3, x8
    andi x18, x22, 801
    sw x1, 48(x31)
    lw x8, 48(x31)
    lui  x29, 0x255c9
    add x14, x15, x7
    lui  x6, 0x44931
    sw x27, 440(x31)
    lw x17, 440(x31)
    add  x9, x17, x9
    bne x13, x18, r72
    addi x29, x29, 1
    xor  x13, x13, x29
r72:
    sh x14, 334(x31)
    lhu x6, 334(x31)
    lui  x6, 0x5028a
    lui  x1, 0x2382f
    slti x5, x27, 823
    lui  x16, 0x2ae09
    xor x26, x7, x20
    sb x28, 378(x31)
    lb x21, 378(x31)
    and x19, x19, x14
    div x22, x1, x21
    mulhsu x1, x10, x9
    sh x26, 260(x31)
    lhu x9, 260(x31)
    add  x24, x9, x24
    lui  x25, 0xa60d8
    bgeu x17, x3, r73
    addi x2, x2, 1
    xor  x17, x17, x2
r73:
    sh x25, 448(x31)
    lh x15, 448(x31)
    add  x3, x15, x3
    sh x4, 472(x31)
    lhu x2, 472(x31)
    sb x28, 440(x31)
    lb x11, 440(x31)
    divu x7, x22, x4
    srl x4, x11, x27
    slt x12, x21, x17
    or x16, x20, x28
    sb x13, 208(x31)
    lb x24, 208(x31)
    add  x27, x24, x27
    sh x10, 424(x31)
    lh x25, 424(x31)
    add  x27, x25, x27
    andi x29, x15, 1034
    sw x28, 428(x31)
    lw x26, 428(x31)
    sh x27, 140(x31)
    lhu x4, 140(x31)
    add  x14, x4, x14
    mulhsu x9, x26, x19
    sll x15, x17, x8
    srl x7, x16, x25
    mul x3, x12, x25
    sltu x26, x28, x24
    blt x15, x2, r74
    addi x16, x16, 1
    xor  x15, x15, x16
r74:
    andi x24, x26, 102
    lui  x17, 0x10d38
    lui  x19, 0x1d6d7
    bltu x5, x2, r75
    addi x7, x7, 1
    xor  x5, x5, x7
r75:
    mul x26, x19, x3
    sll x16, x24, x5
    blt x23, x28, r76
    addi x5, x5, 1
    xor  x23, x23, x5
r76:
    sll x16, x7, x14
    srl x1, x13, x11
    mulhu x9, x8, x21
    slti x27, x13, 583
    ori x7, x17, -1242
    sb x4, 185(x31)
    lb x22, 185(x31)
    bne x5, x18, r77
    addi x3, x3, 1
    xor  x5, x5, x3
r77:
    addi x11, x17, -1967
    slti x19, x23, 676
    div x19, x16, x13
    sb x26, 32(x31)
    lbu x22, 32(x31)
    add  x21, x22, x21
    divu x8, x6, x1
    rem x27, x2, x27
    sra x10, x2, x18
    mulhsu x7, x9, x13
    mulhsu x26, x16, x4
    remu x13, x24, x19
    xori x28, x13, -802
    andi x11, x18, -184
    sra x24, x20, x25
    sw x8, 64(x31)
    lw x12, 64(x31)
    add  x16, x12, x16
    srai x15, x8, 25
    mulhu x15, x17, x26
    sh x8, 34(x31)
    lhu x29, 34(x31)
    add  x24, x29, x24
    xor x22, x5, x25
    xor x7, x26, x26
    lui  x21, 0x361ab
    slli x21, x29, 12
    bne x28, x24, r78
    addi x22, x22, 1
    xor  x28, x28, x22
r78:
    add x6, x15, x5
    slti x2, x6, 1979
    lui  x21, 0x70d42
    andi x3, x12, 1286
    sltu x21, x1, x7
    srai x14, x21, 23
    sra x25, x8, x12
    sra x14, x5, x22
    mulh x11, x11, x4
    sra x14, x25, x13
    lui  x8, 0x9a6cb
    and x23, x29, x4
    slt x27, x15, x25
    sltu x26, x10, x11
    slt x11, x2, x15
    srl x11, x19, x27
    sra x26, x4, x9
    sub x12, x29, x12
    divu x10, x22, x27
    rem x21, x7, x1
    add x4, x20, x2
    sra x10, x25, x10
    or x24, x13, x2
    mul x26, x15, x7
    srli x26, x12, 9
    divu x2, x29, x18
    sb x15, 18(x31)
    lb x29, 18(x31)
    add  x18, x29, x18
    sltu x12, x13, x20
    bgeu x9, x19, r79
    addi x18, x18, 1
    xor  x9, x9, x18
r79:
    divu x20, x22, x6
    blt x22, x2, r80
    addi x23, x23, 1
    xor  x22, x22, x23
r80:
    and x24, x8, x17
    beq x1, x15, r81
    addi x13, x13, 1
    xor  x1, x1, x13
r81:
    mulhu x28, x17, x19
    sltiu x9, x1, 2032
    or x25, x20, x17
    srli x17, x16, 18
    sb x15, 348(x31)
    lb x23, 348(x31)
    add  x8, x23, x8
    sub x2, x10, x29
    sb x8, 232(x31)
    lb x21, 232(x31)
    lui  x16, 0xc12d4
    slt x3, x26, x19
    sub x21, x23, x9
    sw x10, 448(x31)
    lw x28, 448(x31)
    sw x16, 368(x31)
    lw x3, 368(x31)
    add  x22, x3, x22
    mulhsu x8, x24, x15
    divu x22, x12, x27
    mulhsu x16, x18, x6
    lui  x1, 0xd3ff0
    srl x7, x8, x15
    lui  x20, 0xb5198
    add x3, x9, x14
    lui  x17, 0x7e7c2
    sltu x25, x6, x5
    lui  x18, 0xc0bb4
    addi x12, x1, -1087
    sra x14, x12, x14
    sb x22, 432(x31)
    lb x26, 432(x31)
    add  x10, x26, x10
    slt x26, x6, x22
    lui  x11, 0xdaa6a
    and x1, x2, x18
    rem x3, x21, x5
    and x23, x13, x19
    bltu x3, x27, r82
    addi x21, x21, 1
    xor  x3, x3, x21
r82:
    sub x29, x21, x9
    and x20, x8, x9
    sll x3, x20, x12
    addi x26, x16, -452
    and x15, x11, x10
    sub x17, x27, x6
    sltu x4, x24, x2
    remu x10, x7, x4
    lui  x21, 0x00180
    sh x28, 32(x31)
    lh x6, 32(x31)
    add  x18, x6, x18
    or x6, x21, x25
    bge x13, x29, r83
    addi x4, x4, 1
    xor  x13, x13, x4
r83:
    sra x1, x26, x2
    blt x27, x3, r84
    addi x5, x5, 1
    xor  x27, x27, x5
r84:
    ori x23, x18, 700
    sb x8, 162(x31)
    lb x10, 162(x31)
    remu x23, x7, x28
    lui  x12, 0xaaf1f
    sltu x3, x29, x20
    sra x5, x21, x4
    bge x7, x7, r85
    addi x17, x17, 1
    xor  x7, x7, x17
r85:
    sra x18, x19, x12
    lui  x15, 0xe8341
    and x7, x4, x27
    srl x27, x13, x23
    sub x8, x11, x5
    add x29, x6, x1
    slti x22, x16, -2009
    addi x14, x11, 382
    srli x19, x2, 12
    bgeu x16, x28, r86
    addi x17, x17, 1
    xor  x16, x16, x17
r86:
    srl x26, x24, x2
    sltu x23, x14, x29
    slt x8, x21, x5
    sltu x27, x2, x20
    remu x2, x9, x12
    andi x12, x29, 360
    bgeu x11, x14, r87
    addi x6, x6, 1
    xor  x11, x11, x6
r87:
    sub x20, x2, x26
    remu x7, x22, x5
    sltiu x26, x23, 176
    slt x20, x12, x27
    mulhsu x17, x7, x27
    lui  x22, 0x787b8
    and x27, x23, x21
    sltu x6, x24, x3
    srli x14, x20, 11
    srai x9, x18, 22
    blt x2, x18, r88
    addi x11, x11, 1
    xor  x2, x2, x11
r88:
    and x12, x20, x16
    or x15, x23, x9
    lui  x19, 0x7e9af
    sub x13, x27, x9
    bge x22, x23, r89
    addi x22, x22, 1
    xor  x22, x22, x22
r89:
    xor x4, x6, x29
    srl x20, x1, x2
    xor x28, x4, x12
    slt x26, x15, x23
    mulh x22, x18, x1
    mul x8, x4, x19
    sh x8, 288(x31)
    lh x5, 288(x31)
    add x1, x28, x16
    sltu x17, x29, x2
    or x5, x21, x24
    or x5, x13, x29
    add x14, x14, x24
    srli x13, x16, 17
    sll x26, x13, x11
    and x4, x9, x3
    sb x23, 508(x31)
    lb x27, 508(x31)
    add  x7, x27, x7
    mulh x2, x3, x8
    andi x6, x2, 216
    sra x21, x10, x19
    and x21, x10, x9
    sll x16, x27, x3
    sra x21, x24, x15
    beq x9, x4, r90
    addi x19, x19, 1
    xor  x9, x9, x19
r90:
    blt x19, x9, r91
    addi x16, x16, 1
    xor  x19, x19, x16
r91:
    xor x2, x21, x1
    slt x15, x13, x8
    or x14, x8, x15
    mulh x1, x16, x8
    ori x12, x21, 1308
    sb x24, 478(x31)
    lbu x27, 478(x31)
    slt x15, x12, x16
    lui  x10, 0x0e1d8
    sub x25, x14, x24
    add x14, x6, x13
    lui  x18, 0x2d588
    srli x18, x1, 8
    slti x3, x1, -1987
    sb x20, 307(x31)
    lbu x9, 307(x31)
    sll x4, x24, x20
    srli x5, x15, 0
    slt x27, x7, x3
    rem x7, x21, x7
    sra x14, x7, x29
    sll x2, x17, x2
    srl x11, x22, x29
    add x18, x1, x17
    bne x6, x7, r92
    addi x29, x29, 1
    xor  x6, x6, x29
r92:
    or x4, x27, x19
    blt x15, x8, r93
    addi x26, x26, 1
    xor  x15, x15, x26
r93:
    mul x26, x27, x7
    mul x24, x21, x9
    ori x15, x28, 44
    sra x5, x11, x5
    sw x13, 60(x31)
    lw x1, 60(x31)
    add  x15, x1, x15
    sw x22, 404(x31)
    lw x17, 404(x31)
    add  x10, x17, x10
    lui  x23, 0x2160e
    sll x10, x16, x18
    sub x25, x26, x27
    beq x1, x23, r94
    addi x6, x6, 1
    xor  x1, x1, x6
r94:
    blt x26, x10, r95
    addi x21, x21, 1
    xor  x26, x26, x21
r95:
    blt x15, x24, r96
    addi x7, x7, 1
    xor  x15, x15, x7
r96:
    divu x8, x15, x24
    srli x21, x10, 17
    xor x5, x14, x12
    sh x3, 174(x31)
    lhu x1, 174(x31)
    add  x19, x1, x19
    add x11, x2, x28
    and x12, x2, x13
    mulhsu x5, x22, x3
    slti x16, x18, -1039
    andi x25, x16, -1951
    lui  x29, 0xe3922
    sra x10, x3, x1
    sh x7, 284(x31)
    lhu x13, 284(x31)
    beq x3, x16, r97
    addi x29, x29, 1
    xor  x3, x3, x29
r97:
    mulh x12, x26, x27
    lui  x26, 0xc0d0a
    or x6, x6, x18
    lui  x23, 0xf7f69
    sh x25, 410(x31)
    lh x16, 410(x31)
    add  x7, x16, x7
    sb x5, 350(x31)
    lb x27, 350(x31)
    blt x18, x18, r98
    addi x6, x6, 1
    xor  x18, x18, x6
r98:
    sh x7, 408(x31)
    lhu x8, 408(x31)
    add  x4, x8, x4
    sh x2, 500(x31)
    lh x29, 500(x31)
    lui  x16, 0xa1214
    mulhsu x23, x9, x19
    mulhu x8, x20, x21
    xor x17, x23, x21
    lui  x20, 0x7553f
    andi x4, x29, -31
    sb x22, 59(x31)
    lb x10, 59(x31)
    slti x11, x5, 1790
    sh x21, 20(x31)
    lh x28, 20(x31)
    sll x19, x9, x26
    remu x8, x12, x5
    lui  x18, 0x114b7
    div x1, x5, x7
    mulhsu x2, x27, x24
    sb x10, 416(x31)
    lb x16, 416(x31)
    add  x14, x16, x14
    sub x23, x3, x17
    sb x3, 179(x31)
    lbu x25, 179(x31)
    sb x6, 8(x31)
    lbu x25, 8(x31)
    sw x14, 500(x31)
    lw x28, 500(x31)
    add  x24, x28, x24
    ori x7, x11, -1569
    or x12, x25, x12
    lui  x6, 0x91a29
    srl x17, x10, x2
    sb x29, 83(x31)
    lbu x7, 83(x31)
    add  x18, x7, x18
    lui  x2, 0xc2f0e
    bltu x28, x23, r99
    addi x18, x18, 1
    xor  x28, x28, x18
r99:
    xor x3, x9, x14
    sh x19, 38(x31)
    lh x19, 38(x31)
    add  x4, x19, x4
    lui  x29, 0xbe0be
    or x1, x1, x4
    slt x10, x25, x28
    xor x8, x25, x15
    sh x27, 76(x31)
    lh x23, 76(x31)
    sw x20, 20(x31)
    lw x20, 20(x31)
    or x4, x26, x18
    or x24, x25, x28
    sltu x19, x27, x14
    sltu x3, x13, x23
    mulh x2, x18, x5
    blt x12, x28, r100
    addi x20, x20, 1
    xor  x12, x12, x20
r100:
    sb x10, 403(x31)
    lb x18, 403(x31)
    bltu x2, x27, r101
    addi x28, x28, 1
    xor  x2, x2, x28
r101:
    rem x16, x28, x5
    mulhu x1, x27, x2
    slti x14, x18, -1209
    beq x19, x5, r102
    addi x11, x11, 1
    xor  x19, x19, x11
r102:
    bgeu x3, x5, r103
    addi x20, x20, 1
    xor  x3, x3, x20
r103:
    ori x26, x1, 1859
    or x26, x19, x23
    blt x14, x29, r104
    addi x15, x15, 1
    xor  x14, x14, x15
r104:
    beq x6, x15, r105
    addi x13, x13, 1
    xor  x6, x6, x13
r105:
    rem x18, x23, x8
    sltiu x22, x25, 1901
    ori x11, x24, -1061
    add x14, x25, x21
    or x27, x23, x6
    sh x20, 184(x31)
    lhu x2, 184(x31)
    sh x20, 200(x31)
    lh x28, 200(x31)
    slti x22, x19, -1365
    mul x24, x21, x10
    srl x25, x6, x2
    or x2, x12, x16
    add x7, x9, x14
    bge x28, x17, r106
    addi x26, x26, 1
    xor  x28, x28, x26
r106:
    srli x27, x9, 14
    mulhu x23, x3, x29
    lui  x6, 0x054f2
    sltu x11, x6, x27
    bge x14, x5, r107
    addi x1, x1, 1
    xor  x14, x14, x1
r107:
    slt x23, x20, x9
    beq x8, x25, r108
    addi x13, x13, 1
    xor  x8, x8, x13
r108:
    and x5, x5, x5
    sw x13, 280(x31)
    lw x5, 280(x31)
    lui  x29, 0x53079
    sra x8, x6, x12
    beq x8, x2, r109
    addi x8, x8, 1
    xor  x8, x8, x8
r109:
    andi x24, x23, 856
    xori x2, x8, -1595
    mulhu x23, x8, x16
    xor x11, x23, x4
    lui  x10, 0x58dd5
    and x24, x10, x12
    lui  x11, 0x7ccfa
    sb x14, 101(x31)
    lbu x11, 101(x31)
    mulh x17, x13, x29
    sra x9, x20, x12
    sra x24, x20, x20
    mulhsu x1, x16, x17
    blt x7, x12, r110
    addi x24, x24, 1
    xor  x7, x7, x24
r110:
    sltu x16, x2, x5
    bge x13, x5, r111
    addi x29, x29, 1
    xor  x13, x13, x29
r111:
    lui  x22, 0xfbf49
    srli x24, x18, 16
    sw x11, 192(x31)
    lw x1, 192(x31)
    slli x7, x8, 17
    add x29, x3, x15
    srl x23, x11, x16
    xor x23, x20, x19
    sll x20, x9, x22
    sh x5, 24(x31)
    lh x29, 24(x31)
    blt x3, x8, r112
    addi x6, x6, 1
    xor  x3, x3, x6
r112:
    beq x18, x9, r113
    addi x21, x21, 1
    xor  x18, x18, x21
r113:
    bge x8, x29, r114
    addi x1, x1, 1
    xor  x8, x8, x1
r114:
    andi x5, x3, 161
    srl x22, x15, x28
    slt x3, x10, x22
    lui  x2, 0x4f287
    sub x5, x1, x19
    sltiu x20, x10, -1244
    beq x5, x16, r115
    addi x12, x12, 1
    xor  x5, x5, x12
r115:
    slti x2, x15, -1481
    sh x29, 4(x31)
    lh x5, 4(x31)
    slt x26, x24, x20
    sb x28, 463(x31)
    lbu x3, 463(x31)
    add  x13, x3, x13
    blt x23, x4, r116
    addi x23, x23, 1
    xor  x23, x23, x23
r116:
    bne x22, x20, r117
    addi x15, x15, 1
    xor  x22, x22, x15
r117:
    lui  x7, 0x764dd
    div x3, x25, x17
    xor x27, x5, x10
    addi x19, x4, 182
    srl x18, x25, x13
    srli x2, x13, 30
    lui  x9, 0x3bb31
    srai x28, x19, 25
    lui  x18, 0xd12fc
    or x9, x29, x16
    bltu x17, x9, r118
    addi x7, x7, 1
    xor  x17, x17, x7
r118:
    srai x6, x3, 30
    add x3, x2, x1
    xor x29, x16, x24
    srai x16, x4, 27
    sw x17, 4(x31)
    lw x4, 4(x31)
    ori x25, x1, -154
    sb x21, 386(x31)
    lb x17, 386(x31)
    add  x14, x17, x14
    add x3, x17, x12
    add x19, x16, x10
    sub x29, x15, x10
    sb x24, 211(x31)
    lb x24, 211(x31)
    add  x7, x24, x7
    sltu x28, x20, x10
    lui  x7, 0x39904
    slli x12, x4, 23
    sltu x4, x17, x23
    blt x9, x19, r119
    addi x12, x12, 1
    xor  x9, x9, x12
r119:
    rem x16, x13, x15
    slt x18, x9, x3
    andi x4, x21, -1854
    srai x23, x1, 1
    sh x17, 432(x31)
    lhu x21, 432(x31)
    beq x8, x25, r120
    addi x18, x18, 1
    xor  x8, x8, x18
r120:
    sll x22, x27, x6
    slti x3, x20, 466
    blt x23, x10, r121
    addi x17, x17, 1
    xor  x23, x23, x17
r121:
    sb x27, 181(x31)
    lb x7, 181(x31)
    xori x15, x24, 1229
    sw x16, 432(x31)
    lw x10, 432(x31)
    sw x29, 384(x31)
    lw x8, 384(x31)
    add x28, x11, x3
    rem x16, x1, x16
    sra x23, x14, x8
    sb x11, 488(x31)
    lbu x22, 488(x31)
    and x4, x4, x26
    mul x15, x17, x1
    sll x10, x28, x11
    srai x7, x24, 31
    slli x8, x26, 11
    xor x5, x22, x23
    mul x2, x27, x9
    lui  x9, 0x65e3e
    srl x13, x20, x11
    srl x25, x27, x8
    sh x15, 170(x31)
    lhu x21, 170(x31)
    add  x7, x21, x7
    mulhu x2, x13, x11
    xor x5, x26, x7
    slti x13, x2, -1943
    lui  x4, 0x9c7b0
    addi x7, x3, 970
    sb x20, 171(x31)
    lb x26, 171(x31)
    add  x14, x26, x14
    remu x2, x3, x7
    sub x7, x7, x20
    and x18, x10, x2
    sw x5, 276(x31)
    lw x17, 276(x31)
    add  x12, x17, x12
    slti x23, x2, -576
    beq x4, x23, r122
    addi x18, x18, 1
    xor  x4, x4, x18
r122:
    sw x29, 236(x31)
    lw x17, 236(x31)
    xor x22, x17, x19
    sw x1, 168(x31)
    lw x7, 168(x31)
    lui  x5, 0xeda4d
    xori x9, x15, 1733
    sb x18, 400(x31)
    lbu x20, 400(x31)
    add  x25, x20, x25
    or x15, x1, x7
    lui  x1, 0x7fc67
    xori x27, x9, -201
    mulhsu x15, x23, x18
    mul x7, x9, x2
    lui  x9, 0x60dcb
    sltu x19, x28, x1
    sra x6, x22, x5
    sw x10, 348(x31)
    lw x5, 348(x31)
    add  x19, x5, x19
    remu x26, x2, x7
    or x11, x6, x21
    sll x21, x15, x17
    sb x9, 25(x31)
    lbu x12, 25(x31)
    ori x20, x14, 1031
    andi x4, x9, 216
    bge x10, x17, r123
    addi x21, x21, 1
    xor  x10, x10, x21
r123:
    lui  x21, 0xf9330
    lui  x25, 0x8c021
    mulh x27, x24, x2
    sb x16, 16(x31)
    lb x3, 16(x31)
    add  x25, x3, x25
    sb x21, 186(x31)
    lb x14, 186(x31)
    add  x10, x14, x10
    sw x8, 140(x31)
    lw x21, 140(x31)
    sltu x3, x21, x20
    bge x28, x18, r124
    addi x1, x1, 1
    xor  x28, x28, x1
r124:
    srl x28, x15, x20
    bge x1, x13, r125
    addi x8, x8, 1
    xor  x1, x1, x8
r125:
    mulhu x15, x21, x3
    mulhu x10, x27, x11
    and x7, x26, x17
    srl x24, x16, x25
    slti x5, x29, -1343
    xor x24, x4, x21
    sh x13, 440(x31)
    lhu x24, 440(x31)
    add  x28, x24, x28
    mulhsu x21, x17, x18
    sll x4, x4, x29
    mulh x12, x2, x2
    slti x6, x12, -1747
    bgeu x8, x9, r126
    addi x1, x1, 1
    xor  x8, x8, x1
r126:
    bltu x10, x6, r127
    addi x10, x10, 1
    xor  x10, x10, x10
r127:
    sub x8, x25, x15
    beq x10, x29, r128
    addi x29, x29, 1
    xor  x10, x10, x29
r128:
    lui  x11, 0x1cd7e
    mulhsu x8, x5, x29
    sb x24, 44(x31)
    lbu x16, 44(x31)
    add  x1, x16, x1
    add x28, x17, x17
    div x21, x2, x16
    sub x26, x28, x15
    or x19, x23, x2
    srl x19, x25, x14
    sltiu x21, x2, -1561
    bltu x26, x19, r129
    addi x9, x9, 1
    xor  x26, x26, x9
r129:
    slti x5, x15, -842
    blt x19, x28, r130
    addi x27, x27, 1
    xor  x19, x19, x27
r130:
    and x9, x29, x27
    sltu x18, x25, x6
    mul x7, x27, x21
    sw x2, 472(x31)
    lw x4, 472(x31)
    blt x27, x18, r131
    addi x10, x10, 1
    xor  x27, x27, x10
r131:
    slli x18, x11, 15
    sll x7, x15, x23
    sub x21, x25, x25
    sh x24, 178(x31)
    lhu x4, 178(x31)
    add  x3, x4, x3
    xor x12, x21, x24
    xori x12, x6, -2028
    or x5, x18, x25
    sw x5, 444(x31)
    lw x22, 444(x31)
    add  x2, x22, x2
    bgeu x9, x18, r132
    addi x1, x1, 1
    xor  x9, x9, x1
r132:
    addi x10, x3, 607
    add x12, x17, x13
    sh x18, 198(x31)
    lh x4, 198(x31)
    sll x28, x10, x29
    add x5, x25, x21
    sra x17, x24, x17
    add x28, x26, x20
    sll x18, x25, x26
    sub x2, x2, x21
    sh x4, 16(x31)
    lhu x22, 16(x31)
    divu x28, x18, x15
    sb x25, 343(x31)
    lb x10, 343(x31)
    sub x4, x17, x17
    sub x1, x5, x16
    sh x15, 510(x31)
    lhu x16, 510(x31)
    divu x8, x20, x7
    sw x23, 132(x31)
    lw x26, 132(x31)
    add  x18, x26, x18
    lui  x26, 0xd9c5f
    sub x27, x4, x18
    or x1, x17, x29
    slt x1, x28, x22
    and x19, x21, x18
    add x12, x6, x6
    sb x11, 200(x31)
    lbu x10, 200(x31)
    add  x8, x10, x8
    sra x9, x10, x21
    lui  x8, 0x7605f
    slli x3, x17, 1
    bne x17, x11, r133
    addi x18, x18, 1
    xor  x17, x17, x18
r133:
    sub x11, x15, x14
    sltu x10, x25, x8
    lui  x5, 0x40c2b
    srl x26, x3, x8
    add x16, x15, x9
    sh x11, 176(x31)
    lhu x21, 176(x31)
    sltu x16, x3, x9
    addi x18, x7, -1561
    mul x22, x28, x28
    xor x15, x12, x10
    div x8, x19, x6
    sra x23, x17, x26
    xori x3, x25, -1536
    rem x6, x25, x22
    lui  x20, 0xe8421
    blt x26, x17, r134
    addi x5, x5, 1
    xor  x26, x26, x5
r134:
    sll x3, x4, x8
    bge x2, x29, r135
    addi x4, x4, 1
    xor  x2, x2, x4
r135:
    slt x10, x18, x7
    xor x26, x26, x14
    bgeu x6, x22, r136
    addi x20, x20, 1
    xor  x6, x6, x20
r136:
    addi x20, x16, 1052
    sw x9, 44(x31)
    lw x24, 44(x31)
    add  x3, x24, x3
    beq x29, x15, r137
    addi x17, x17, 1
    xor  x29, x29, x17
r137:
    remu x6, x26, x18
    bge x15, x16, r138
    addi x2, x2, 1
    xor  x15, x15, x2
r138:
    srai x25, x1, 21
    sub x7, x28, x17
    sra x29, x21, x6
    or x13, x7, x9
    srli x17, x16, 19
    sh x5, 186(x31)
    lhu x20, 186(x31)
    sb x15, 149(x31)
    lbu x1, 149(x31)
    and x23, x8, x28
    rem x20, x17, x8
    bge x2, x28, r139
    addi x24, x24, 1
    xor  x2, x2, x24
r139:
    bltu x5, x8, r140
    addi x22, x22, 1
    xor  x5, x5, x22
r140:
    sh x29, 118(x31)
    lhu x11, 118(x31)
    add  x7, x11, x7
    xor x29, x16, x27
    sb x18, 308(x31)
    lbu x15, 308(x31)
    add  x6, x15, x6
    bltu x24, x23, r141
    addi x14, x14, 1
    xor  x24, x24, x14
r141:
    lui  x17, 0xaa54e
    bge x3, x22, r142
    addi x6, x6, 1
    xor  x3, x3, x6
r142:
    sub x11, x7, x14
    lui  x22, 0x4bcbf
    sra x7, x4, x15
    sw x16, 320(x31)
    lw x24, 320(x31)
    slli x2, x7, 29
    mul x2, x26, x20
    sh x12, 52(x31)
    lh x2, 52(x31)
    add  x20, x2, x20
    bne x28, x20, r143
    addi x9, x9, 1
    xor  x28, x28, x9
r143:
    bge x17, x11, r144
    addi x17, x17, 1
    xor  x17, x17, x17
r144:
    lui  x10, 0xd2917
    sltu x14, x4, x22
    sltu x21, x14, x20
    sub x22, x23, x28
    slti x8, x2, 1330
    remu x22, x15, x4
    srli x16, x13, 5
    slt x15, x29, x2
    addi x26, x2, -1790
    div x5, x15, x4
    sb x18, 271(x31)
    lb x13, 271(x31)
    add  x29, x13, x29
    xor x26, x23, x16
    xor x12, x3, x7
    sra x17, x11, x2
    remu x9, x16, x1
    and x2, x16, x2
    bge x19, x10, r145
    addi x11, x11, 1
    xor  x19, x19, x11
r145:
    srl x4, x27, x21
    slti x2, x27, 1987
    sltiu x12, x11, 850
    sh x21, 340(x31)
    lh x6, 340(x31)
    add  x2, x6, x2
    mulh x25, x25, x26
    add x5, x8, x20
    bgeu x5, x1, r146
    addi x13, x13, 1
    xor  x5, x5, x13
r146:
    sw x15, 352(x31)
    lw x19, 352(x31)
    add  x5, x19, x5
    sltu x23, x26, x25
    lui  x2, 0xafb80
    mulhsu x19, x11, x20
    and x21, x13, x10
    and x12, x8, x24
    sb x14, 32(x31)
    lbu x27, 32(x31)
    div x2, x6, x17
    srai x26, x14, 22
    lui  x6, 0xda388
    xor x27, x14, x22
    srai x20, x25, 4
    sw x6, 32(x31)
    lw x10, 32(x31)
    remu x19, x24, x29
    and x3, x29, x19
    sltiu x9, x19, -170
    mul x29, x23, x16
    bltu x19, x27, r147
    addi x7, x7, 1
    xor  x19, x19, x7
r147:
    and x2, x28, x29
    mulhsu x8, x13, x12
    ori x10, x10, -1598
    div x24, x20, x26
    slli x11, x19, 16
    mulh x29, x3, x14
    xor x18, x24, x5
    mulhu x12, x19, x20
    or x15, x1, x20
    srl x6, x11, x21
    or x10, x10, x14
    or x2, x19, x29
    bne x3, x22, r148
    addi x28, x28, 1
    xor  x3, x3, x28
r148:
    divu x2, x19, x21
    div x26, x12, x28
    beq x5, x23, r149
    addi x17, x17, 1
    xor  x5, x5, x17
r149:
    and x11, x4, x28
    sw x19, 104(x31)
    lw x2, 104(x31)
    add  x28, x2, x28
    ori x23, x17, -1197
    sb x9, 105(x31)
    lbu x14, 105(x31)
    blt x26, x10, r150
    addi x15, x15, 1
    xor  x26, x26, x15
r150:
    sra x3, x28, x5
    rem x16, x19, x14
    divu x3, x4, x8
    lui  x8, 0xaaa81
    xor x28, x10, x18
    slt x26, x6, x26
    xor x8, x29, x14
    slli x12, x19, 6
    sh x26, 40(x31)
    lhu x18, 40(x31)
    add x22, x6, x9
    lui  x11, 0x11d42
    bge x16, x6, r151
    addi x28, x28, 1
    xor  x16, x16, x28
r151:
    slt x4, x26, x12
    sh x16, 40(x31)
    lhu x27, 40(x31)
    sub x23, x18, x22
    sh x8, 350(x31)
    lhu x3, 350(x31)
    sb x28, 510(x31)
    lb x27, 510(x31)
    add  x29, x27, x29
    lui  x24, 0xc8dd7
    sh x11, 22(x31)
    lh x17, 22(x31)
    div x1, x9, x28
    or x3, x3, x26
    bgeu x21, x1, r152
    addi x3, x3, 1
    xor  x21, x21, x3
r152:
    sw x27, 352(x31)
    lw x8, 352(x31)
    add  x3, x8, x3
    sra x12, x7, x7
    and x9, x17, x5
    sb x8, 484(x31)
    lbu x6, 484(x31)
    mulhsu x23, x8, x12
    sw x24, 328(x31)
    lw x8, 328(x31)
    add  x7, x8, x7
    divu x8, x20, x24
    sltu x25, x20, x25
    xor x22, x20, x16
    bltu x22, x29, r153
    addi x23, x23, 1
    xor  x22, x22, x23
r153:
    or x25, x23, x16
    sra x2, x11, x14
    sll x13, x6, x26
    lui  x14, 0xb53cc
    srli x19, x3, 13
    srai x23, x17, 22
    srl x12, x25, x12
    srli x10, x5, 2
    mulhu x21, x4, x28
    blt x6, x9, r154
    addi x19, x19, 1
    xor  x6, x6, x19
r154:
    sb x15, 277(x31)
    lbu x17, 277(x31)
    add  x23, x17, x23
    bne x7, x5, r155
    addi x27, x27, 1
    xor  x7, x7, x27
r155:
    lui  x18, 0x05b8f
    srai x4, x4, 5
    rem x6, x21, x12
    lui  x5, 0x11889
    sh x4, 272(x31)
    lh x2, 272(x31)
    rem x5, x19, x6
    sh x17, 276(x31)
    lhu x25, 276(x31)
    srl x25, x21, x9
    beq x28, x17, r156
    addi x11, x11, 1
    xor  x28, x28, x11
r156:
    sh x6, 144(x31)
    lh x16, 144(x31)
    add  x16, x16, x16
    bne x22, x23, r157
    addi x2, x2, 1
    xor  x22, x22, x2
r157:
    xor x6, x20, x6
    and x29, x16, x1
    sll x22, x2, x12
    blt x14, x28, r158
    addi x20, x20, 1
    xor  x14, x14, x20
r158:
    sh x25, 166(x31)
    lhu x18, 166(x31)
    and x14, x3, x15
    lui  x14, 0x80de7
    andi x7, x3, -2026
    sra x27, x21, x16
    andi x15, x20, -1088
    sh x1, 502(x31)
    lh x14, 502(x31)
    sltu x19, x25, x13
    and x21, x29, x25
    slt x12, x14, x26
    sra x4, x8, x6
    sh x22, 400(x31)
    lh x4, 400(x31)
    add  x10, x4, x10
    add x19, x6, x4
    sll x27, x13, x11
    xor x18, x14, x15
    rem x3, x20, x7
    lui  x27, 0x61aba
    slli x22, x25, 17
    sltiu x22, x29, -723
    rem x12, x5, x24
    sub x24, x16, x28
    bgeu x26, x28, r159
    addi x4, x4, 1
    xor  x26, x26, x4
r159:
    srl x4, x10, x1
    sltu x24, x15, x29
    mul x21, x25, x1
    sb x10, 122(x31)
    lbu x18, 122(x31)
    add  x29, x18, x29
    slli x4, x16, 28
    div x25, x15, x17
    sh x17, 136(x31)
    lh x6, 136(x31)
    add  x20, x6, x20
    sll x19, x11, x6
    lui  x27, 0xe1c6e
    sh x26, 192(x31)
    lh x27, 192(x31)
    bgeu x3, x15, r160
    addi x2, x2, 1
    xor  x3, x3, x2
r160:
    beq x21, x26, r161
    addi x4, x4, 1
    xor  x21, x21, x4
r161:
    sra x26, x18, x27
    sltu x19, x10, x17
    sll x2, x22, x8
    srl x29, x19, x9
    add x12, x18, x2
    sw x11, 484(x31)
    lw x1, 484(x31)
    add  x24, x1, x24
    sltiu x20, x17, -2043
    sb x29, 394(x31)
    lb x29, 394(x31)
    mulh x2, x21, x28
    addi x2, x2, 826
    sb x20, 339(x31)
    lbu x19, 339(x31)
    add  x26, x19, x26
    lui  x4, 0xe03a4
    lui  x21, 0x7d014
    sb x29, 109(x31)
    lbu x3, 109(x31)
    add  x15, x3, x15
    xor x20, x1, x3
    addi x21, x22, -928
    sb x15, 407(x31)
    lb x10, 407(x31)
    add  x5, x10, x5
    sub x29, x11, x5
    addi x4, x4, -980
    lui  x22, 0x7bde7
    xor x16, x2, x13
    blt x17, x27, r162
    addi x26, x26, 1
    xor  x17, x17, x26
r162:
    bgeu x17, x25, r163
    addi x29, x29, 1
    xor  x17, x17, x29
r163:
    bne x20, x25, r164
    addi x25, x25, 1
    xor  x20, x20, x25
r164:
    lui  x3, 0x5bc2f
    sb x28, 400(x31)
    lb x14, 400(x31)
    div x17, x16, x12
    addi x15, x26, 504
    bge x15, x9, r165
    addi x2, x2, 1
    xor  x15, x15, x2
r165:
    and x26, x3, x6
    slt x10, x19, x10
    srli x18, x17, 18
    srai x29, x11, 5
    srl x4, x27, x5
    bge x12, x6, r166
    addi x2, x2, 1
    xor  x12, x12, x2
r166:
    sb x7, 298(x31)
    lb x20, 298(x31)
    sh x23, 82(x31)
    lhu x7, 82(x31)
    remu x4, x27, x15
    bne x13, x23, r167
    addi x27, x27, 1
    xor  x13, x13, x27
r167:
    lui  x6, 0x5ba2b
    mulhsu x3, x27, x15
    remu x9, x23, x9
    beq x9, x26, r168
    addi x16, x16, 1
    xor  x9, x9, x16
r168:
    sb x20, 145(x31)
    lb x6, 145(x31)
    divu x5, x8, x25
    srl x8, x14, x19
    mulhsu x8, x20, x15
    bge x2, x22, r169
    addi x18, x18, 1
    xor  x2, x2, x18
r169:
    xori x13, x29, -532
    slt x28, x3, x18
    sb x16, 409(x31)
    lb x19, 409(x31)
    sra x19, x2, x5
    sll x14, x2, x12
    xor x3, x21, x2
    sub x10, x14, x15
    div x7, x20, x20
    blt x6, x19, r170
    addi x6, x6, 1
    xor  x6, x6, x6
r170:
    sw x22, 104(x31)
    lw x2, 104(x31)
    sltu x18, x22, x23
    or x28, x4, x25
    slt x18, x25, x15
    mulh x17, x18, x3
    addi x12, x10, 657
    sra x13, x16, x24
    mulh x9, x2, x8
    remu x28, x17, x13
    lui  x23, 0x01a82
    bltu x11, x28, r171
    addi x19, x19, 1
    xor  x11, x11, x19
r171:
    sb x12, 315(x31)
    lb x6, 315(x31)
    add  x3, x6, x3
    add x3, x10, x26
    or x16, x4, x22
    sra x1, x25, x16
    and x3, x2, x29
    sll x4, x11, x14
    sb x22, 355(x31)
    lbu x13, 355(x31)
    lui  x3, 0x6fd4b
    sltu x16, x6, x28
    andi x10, x17, -1283
    sh x13, 442(x31)
    lh x8, 442(x31)
    add  x11, x8, x11
    addi x14, x17, 850
    lui  x16, 0x28dc1
    sub x18, x3, x20
    beq x20, x17, r172
    addi x25, x25, 1
    xor  x20, x20, x25
r172:
    srli x12, x22, 18
    srli x9, x14, 21
    lui  x4, 0x39bdc
    remu x25, x1, x14
    remu x22, x17, x3
    bne x1, x9, r173
    addi x13, x13, 1
    xor  x1, x1, x13
r173:
    lui  x10, 0xc9b9d
    sb x26, 340(x31)
    lb x9, 340(x31)
    div x5, x3, x7
    div x20, x7, x2
    srl x23, x13, x12
    lui  x10, 0xb8b68
    sh x20, 498(x31)
    lhu x1, 498(x31)
    srli x3, x2, 19
    or x5, x21, x8
    sb x27, 430(x31)
    lbu x14, 430(x31)
    srli x29, x4, 6
    lui  x5, 0x9fc83
    or x6, x3, x13
    sltu x20, x2, x13
    sll x25, x5, x13
    and x1, x23, x23
    add x11, x26, x10
    mulhu x26, x17, x22
    sltu x28, x22, x13
    and x5, x21, x1
    andi x19, x18, -215
    beq x11, x12, r174
    addi x21, x21, 1
    xor  x11, x11, x21
r174:
    mulh x19, x4, x11
    sh x4, 48(x31)
    lhu x18, 48(x31)
    sh x22, 34(x31)
    lh x7, 34(x31)
    remu x8, x1, x16
    slti x17, x11, -121
    beq x14, x7, r175
    addi x11, x11, 1
    xor  x14, x14, x11
r175:
    sltu x18, x27, x22
    mul x17, x3, x20
    srai x28, x12, 25
    sub x12, x20, x6
    addi x5, x21, -331
    divu x11, x12, x29
    srli x13, x9, 29
    add x23, x21, x27
    bltu x3, x16, r176
    addi x18, x18, 1
    xor  x3, x3, x18
r176:
    addi x28, x26, 998
    lui  x16, 0x103ed
    blt x7, x13, r177
    addi x14, x14, 1
    xor  x7, x7, x14
r177:
    bne x20, x24, r178
    addi x12, x12, 1
    xor  x20, x20, x12
r178:
    mulh x4, x17, x19
    srl x15, x14, x10
    sub x7, x25, x24
    sll x13, x13, x14
    add x2, x17, x29
    sh x29, 434(x31)
    lh x20, 434(x31)
    add  x26, x20, x26
    blt x7, x20, r179
    addi x3, x3, 1
    xor  x7, x7, x3
r179:
    srli x27, x8, 18
    slti x11, x27, 560
    add x20, x10, x21
    lui  x10, 0x96503
    addi x14, x8, -1558
    srai x13, x3, 2
    sb x26, 10(x31)
    lb x6, 10(x31)
    sh x21, 20(x31)
    lhu x8, 20(x31)
    sll x4, x9, x10
    lui  x13, 0x43e8e
    sb x9, 376(x31)
    lb x3, 376(x31)
    add  x6, x3, x6
    sb x9, 139(x31)
    lbu x21, 139(x31)
    add  x25, x21, x25
    or x16, x10, x26
    mulhsu x27, x24, x17
    sb x18, 106(x31)
    lbu x22, 106(x31)
    add  x1, x22, x1
    srli x26, x7, 22
    bne x17, x21, r180
    addi x18, x18, 1
    xor  x17, x17, x18
r180:
    mulhu x27, x29, x26
    lui  x8, 0xebead
    sll x12, x8, x8
    sltiu x20, x10, -417
    sw x28, 368(x31)
    lw x12, 368(x31)
    add  x21, x12, x21
    sh x5, 344(x31)
    lhu x9, 344(x31)
    add  x11, x9, x11
    slt x22, x23, x25
    bgeu x13, x23, r181
    addi x13, x13, 1
    xor  x13, x13, x13
r181:
    slt x9, x11, x5
    divu x6, x26, x29
    sh x19, 396(x31)
    lh x6, 396(x31)
    sh x7, 476(x31)
    lh x20, 476(x31)
    add  x15, x20, x15
    sw x23, 16(x31)
    lw x4, 16(x31)
    or x11, x9, x29
    sltiu x13, x7, 1779
    sw x20, 472(x31)
    lw x1, 472(x31)
    add  x17, x1, x17
    srai x14, x8, 19
    or x9, x4, x8
    bge x8, x20, r182
    addi x24, x24, 1
    xor  x8, x8, x24
r182:
    rem x27, x28, x11
    div x2, x26, x13
    mulhsu x4, x24, x17
    and x4, x5, x14
    xor x29, x23, x29
    mulh x4, x1, x1
    mulh x1, x24, x2
    and x29, x19, x10
    rem x15, x17, x9
    and x24, x10, x8
    remu x16, x8, x2
    rem x8, x8, x18
    slti x15, x25, -1071
    sub x15, x13, x21
    or x14, x12, x1
    remu x24, x6, x27
    xori x21, x5, 1228
    beq x6, x8, r183
    addi x10, x10, 1
    xor  x6, x6, x10
r183:
    sltu x19, x13, x8
    srli x7, x11, 6
    sb x12, 353(x31)
    lbu x10, 353(x31)
    div x28, x28, x18
    sub x26, x15, x21
    mulhu x15, x4, x21
    xori x3, x1, 1481
    sra x23, x25, x27
    lui  x23, 0xfccc9
    bne x2, x8, r184
    addi x16, x16, 1
    xor  x2, x2, x16
r184:
    sub x26, x16, x23
    mulh x6, x25, x12
    remu x24, x15, x8
    div x2, x14, x25
    or x14, x23, x13
    sub x19, x13, x3
    andi x3, x27, -1644
    beq x10, x17, r185
    addi x7, x7, 1
    xor  x10, x10, x7
r185:
    andi x4, x21, -875
    sw x2, 368(x31)
    lw x21, 368(x31)
    slt x20, x21, x26
    srai x13, x10, 15
    bge x4, x1, r186
    addi x21, x21, 1
    xor  x4, x4, x21
r186:
    lui  x16, 0x4a746
    sw x18, 436(x31)
    lw x9, 436(x31)
    bgeu x29, x18, r187
    addi x1, x1, 1
    xor  x29, x29, x1
r187:
    sltu x29, x15, x18
    rem x27, x25, x24
    div x13, x19, x12
    sltu x1, x15, x6
    srl x5, x7, x12
    bne x16, x29, r188
    addi x22, x22, 1
    xor  x16, x16, x22
r188:
    div x10, x24, x16
    slt x22, x22, x18
    slt x22, x2, x20
    srl x13, x14, x13
    sb x11, 114(x31)
    lb x3, 114(x31)
    divu x6, x25, x24
    bgeu x16, x27, r189
    addi x17, x17, 1
    xor  x16, x16, x17
r189:
    srai x4, x4, 4
    xor x12, x18, x20
    srli x25, x24, 16
    bltu x24, x8, r190
    addi x29, x29, 1
    xor  x24, x24, x29
r190:
    or x17, x8, x9
    sh x17, 246(x31)
    lhu x1, 246(x31)
    sll x25, x25, x17
    sub x10, x1, x29
    mulhsu x9, x17, x9
    lui  x3, 0x90dba
    xor x25, x13, x1
    sh x5, 364(x31)
    lhu x22, 364(x31)
    lui  x11, 0x66f00
    sw x1, 132(x31)
    lw x13, 132(x31)
    sb x13, 124(x31)
    lb x27, 124(x31)
    sh x16, 340(x31)
    lhu x3, 340(x31)
    add  x18, x3, x18
    slli x23, x20, 27
    slt x9, x15, x3
    lui  x2, 0x0d925
    slt x10, x5, x9
    mulhsu x28, x13, x25
    sra x1, x4, x19
    sll x2, x11, x2
    bltu x2, x2, r191
    addi x17, x17, 1
    xor  x2, x2, x17
r191:
    and x10, x24, x7
    bne x16, x9, r192
    addi x3, x3, 1
    xor  x16, x16, x3
r192:
    sb x3, 62(x31)
    lbu x7, 62(x31)
    sub x7, x20, x26
    andi x22, x18, 485
    sw x26, 360(x31)
    lw x11, 360(x31)
    add  x16, x11, x16
    srl x23, x18, x18
    andi x7, x12, 1132
    srli x1, x7, 31
    divu x3, x9, x17
    and x20, x2, x10
    bltu x7, x4, r193
    addi x22, x22, 1
    xor  x7, x7, x22
r193:
    and x14, x14, x2
    sltu x29, x13, x11
    sll x22, x1, x9
    and x25, x25, x5
    srl x8, x29, x1
    xor x20, x5, x23
    sltu x6, x10, x24
    sra x18, x29, x13
    ori x17, x28, -1844
    sltiu x2, x2, 1055
    add x21, x21, x3
    sub x11, x5, x25
    sw x21, 372(x31)
    lw x6, 372(x31)
    add  x1, x6, x1
    sb x1, 153(x31)
    lbu x27, 153(x31)
    sltu x14, x29, x13
    sb x20, 233(x31)
    lb x5, 233(x31)
    add  x28, x5, x28
    sw x11, 240(x31)
    lw x16, 240(x31)
    sh x14, 324(x31)
    lh x7, 324(x31)
    add  x7, x7, x7
    srai x12, x27, 7
    sh x14, 460(x31)
    lhu x3, 460(x31)
    divu x4, x15, x17
    or x6, x10, x9
    lui  x25, 0xb8fb5
    add x9, x20, x19
    sltiu x11, x17, -21
    srli x14, x24, 2
    srl x22, x26, x19
    remu x29, x27, x21
    or x22, x18, x2
    sra x1, x9, x26
    sll x26, x26, x11
    sll x15, x13, x3
    slli x27, x8, 1
    divu x8, x1, x12
    rem x18, x23, x15
    mulhsu x29, x4, x12
    slt x20, x22, x14
    xor x12, x9, x27
    sra x24, x4, x29
    rem x17, x21, x7
    addi x26, x24, -403
    and x27, x8, x1
    srl x7, x28, x28
    or x27, x24, x23
    and x25, x17, x23
    ori x11, x22, 579
    ori x8, x2, -438
    sra x6, x1, x11
    and x2, x3, x9
    slt x23, x24, x25
    slt x19, x20, x3
    sw x17, 448(x31)
    lw x8, 448(x31)
    add  x20, x8, x20
    div x11, x2, x27
    lui  x19, 0xc8d99
    sw x22, 48(x31)
    lw x28, 48(x31)
    srl x29, x12, x15
    mul x2, x25, x7
    sltiu x17, x28, 1156
    sb x18, 361(x31)
    lbu x21, 361(x31)
    div x14, x18, x4
    sltu x26, x18, x20
    bgeu x4, x11, r194
    addi x23, x23, 1
    xor  x4, x4, x23
r194:
    sll x11, x7, x25
    lui  x27, 0x9593c
    divu x5, x5, x29
    add x13, x14, x12
    blt x1, x24, r195
    addi x18, x18, 1
    xor  x1, x1, x18
r195:
    sltiu x21, x28, -701
    bge x20, x4, r196
    addi x11, x11, 1
    xor  x20, x20, x11
r196:
    slli x27, x29, 12
    sh x7, 64(x31)
    lh x25, 64(x31)
    xor x2, x4, x15
    addi x3, x17, -1947
    and x29, x12, x12
    srl x17, x17, x19
    sra x17, x10, x13
    and x9, x28, x12
    bge x24, x4, r197
    addi x29, x29, 1
    xor  x24, x24, x29
r197:
    xor x23, x28, x3
    sra x4, x28, x2
    sb x20, 212(x31)
    lbu x10, 212(x31)
    add  x9, x10, x9
    sb x20, 96(x31)
    lb x11, 96(x31)
    add  x25, x11, x25
    lui  x19, 0x409ce
    divu x22, x21, x24
    slli x9, x12, 8
    srai x2, x23, 18
    slt x23, x17, x12
    sw x22, 124(x31)
    lw x27, 124(x31)
    add  x16, x27, x16
    add x8, x10, x17
    addi x1, x23, 579
    sb x10, 27(x31)
    lbu x5, 27(x31)
    sb x4, 165(x31)
    lbu x23, 165(x31)
    ori x8, x23, -11
    srl x24, x27, x15
    addi x3, x7, -604
    xor x20, x14, x20
    sltu x29, x1, x26
    sub x25, x28, x3
    div x17, x18, x19
    sh x20, 344(x31)
    lh x13, 344(x31)
    add  x3, x13, x3
    mul x4, x3, x3
    srl x8, x2, x12
    add x12, x25, x5
    beq x17, x29, r198
    addi x6, x6, 1
    xor  x17, x17, x6
r198:
    lui  x5, 0x56559
    blt x2, x4, r199
    addi x11, x11, 1
    xor  x2, x2, x11
r199:
    srai x27, x23, 16
    sra x3, x11, x17
    sub x5, x25, x20
    xori x3, x18, -934
    bltu x16, x26, r200
    addi x4, x4, 1
    xor  x16, x16, x4
r200:
    mul x4, x12, x8
    srl x12, x21, x19
    lui  x8, 0x86589
    slli x18, x29, 19
    slti x2, x11, -1359
    bltu x6, x22, r201
    addi x26, x26, 1
    xor  x6, x6, x26
r201:
    sb x20, 407(x31)
    lbu x25, 407(x31)
    add  x12, x25, x12
    divu x11, x26, x3
    sb x23, 177(x31)
    lb x11, 177(x31)
    sra x18, x17, x8
    slt x25, x7, x23
    or x11, x6, x9
    sll x7, x12, x18
    sh x23, 446(x31)
    lhu x21, 446(x31)
    lui  x26, 0x76169
    srai x21, x7, 21
    sltiu x4, x27, -858
    rem x18, x8, x21
    xor x7, x7, x23
    xori x15, x23, -212
    sb x19, 253(x31)
    lbu x16, 253(x31)
    add  x16, x16, x16
    sra x21, x11, x3
    andi x25, x1, 232
    lui  x16, 0x5f70d
    sltiu x17, x5, 365
    srli x24, x27, 12
    add x28, x5, x22
    srl x19, x2, x11
    mul x4, x13, x13
    and x4, x9, x15
    sh x10, 268(x31)
    lhu x16, 268(x31)
    add  x10, x16, x10
    sb x18, 87(x31)
    lb x10, 87(x31)
    add  x28, x10, x28
    and x4, x16, x26
    sh x29, 368(x31)
    lh x16, 368(x31)
    add  x25, x16, x25
    sltu x28, x27, x1
    mul x9, x26, x23
    sb x28, 371(x31)
    lbu x21, 371(x31)
    add  x28, x21, x28
    xor x17, x14, x14
    lui  x22, 0x1e4a7
    ori x1, x11, -1171
    sh x18, 188(x31)
    lhu x25, 188(x31)
    add  x10, x25, x10
    sw x14, 420(x31)
    lw x3, 420(x31)
    add  x26, x3, x26
    sra x15, x15, x23
    bgeu x26, x20, r202
    addi x26, x26, 1
    xor  x26, x26, x26
r202:
    sw x9, 352(x31)
    lw x12, 352(x31)
    add  x29, x12, x29
    or x28, x8, x7
    rem x5, x15, x25
    beq x11, x5, r203
    addi x25, x25, 1
    xor  x11, x11, x25
r203:
    xor x24, x5, x24
    slt x11, x19, x22
    sra x25, x26, x7
    bne x19, x8, r204
    addi x12, x12, 1
    xor  x19, x19, x12
r204:
    and x18, x25, x15
    sltu x20, x26, x22
    srl x1, x23, x12
    add x1, x24, x13
    and x25, x16, x4
    slt x19, x29, x11
    mul x27, x1, x3
    remu x28, x17, x27
    sb x10, 458(x31)
    lbu x13, 458(x31)
    add  x1, x13, x1
    divu x24, x17, x15
    blt x29, x2, r205
    addi x26, x26, 1
    xor  x29, x29, x26
r205:
    sltu x12, x5, x3
    srl x18, x8, x13
    div x16, x21, x27
    ori x11, x22, 1759
    mulh x11, x6, x19
    and x19, x9, x19
    bltu x2, x28, r206
    addi x4, x4, 1
    xor  x2, x2, x4
r206:
    srl x6, x15, x27
    sra x20, x15, x12
    mulhu x16, x21, x10
    sw x5, 344(x31)
    lw x3, 344(x31)
    rem x23, x2, x4
    add x2, x10, x10
    slli x26, x27, 16
    sra x27, x8, x26
    add x26, x24, x17
    ori x11, x21, -649
    bgeu x1, x29, r207
    addi x2, x2, 1
    xor  x1, x1, x2
r207:
    bltu x17, x16, r208
    addi x5, x5, 1
    xor  x17, x17, x5
r208:
    xor x2, x29, x6
    sll x11, x9, x10
    sltu x12, x5, x17
    srl x27, x1, x7
    or x25, x7, x4
    sll x13, x20, x28
    remu x14, x16, x23
    sll x7, x23, x23
    sb x24, 360(x31)
    lbu x17, 360(x31)
    add  x10, x17, x10
    or x9, x20, x13
    srl x16, x12, x1
    lui  x13, 0x8ad7a
    beq x15, x6, r209
    addi x4, x4, 1
    xor  x15, x15, x4
r209:
    slt x13, x24, x21
    srl x4, x7, x2
    lui  x10, 0x0a7dc
    sw x24, 44(x31)
    lw x16, 44(x31)
    add  x21, x16, x21
    lui  x10, 0x95e6c
    bne x29, x13, r210
    addi x4, x4, 1
    xor  x29, x29, x4
r210:
    sltu x10, x16, x27
    xor x9, x27, x8
    mul x6, x21, x22
    sh x24, 504(x31)
    lh x19, 504(x31)
    add  x21, x19, x21
    sh x10, 446(x31)
    lhu x15, 446(x31)
    add  x23, x15, x23
    srai x13, x16, 11
    or x29, x24, x11
    sltiu x2, x14, -1238
    and x5, x22, x22
    slt x21, x27, x2
    slt x11, x26, x15
    sltu x24, x14, x14
    addi x9, x2, -986
    sltiu x10, x15, -35
    lui  x2, 0x2d684
    add x9, x28, x3
    sb x21, 233(x31)
    lb x15, 233(x31)
    add  x13, x15, x13
    bne x13, x7, r211
    addi x2, x2, 1
    xor  x13, x13, x2
r211:
    lui  x29, 0x813d2
    ori x24, x11, -1979
    add x26, x12, x5
    andi x19, x22, -430
    mul x11, x18, x4
    xor x23, x29, x18
    sltu x2, x15, x5
    sub x4, x12, x14
    rem x26, x27, x8
    sh x17, 224(x31)
    lhu x22, 224(x31)
    sltu x5, x6, x2
    sw x15, 388(x31)
    lw x26, 388(x31)
    add  x7, x26, x7
    sh x19, 392(x31)
    lhu x14, 392(x31)
    sra x24, x18, x28
    beq x29, x13, r212
    addi x21, x21, 1
    xor  x29, x29, x21
r212:
    div x20, x8, x9
    mulhsu x21, x13, x23
    sub x6, x22, x8
    mul x24, x28, x12
    sub x1, x9, x9
    sh x5, 318(x31)
    lhu x6, 318(x31)
    ori x23, x29, 1589
    xor x11, x21, x5
    slt x19, x11, x5
    bgeu x13, x17, r213
    addi x21, x21, 1
    xor  x13, x13, x21
r213:
    bge x3, x8, r214
    addi x27, x27, 1
    xor  x3, x3, x27
r214:
    lui  x11, 0x9c9c2
    sh x12, 468(x31)
    lhu x15, 468(x31)
    add  x28, x15, x28
    ori x4, x7, 63
    sra x15, x8, x7
    sh x23, 488(x31)
    lhu x21, 488(x31)
    add  x9, x21, x9
    slli x12, x3, 31
    xori x10, x20, -1495
    addi x17, x22, -1555
    sh x19, 430(x31)
    lh x20, 430(x31)
    add  x28, x20, x28
    sb x20, 264(x31)
    lbu x28, 264(x31)
    and x17, x22, x10
    mul x24, x13, x11
    sh x29, 504(x31)
    lhu x2, 504(x31)
    add  x22, x2, x22
    divu x9, x16, x27
    lui  x6, 0xe73a0
    bltu x8, x4, r215
    addi x19, x19, 1
    xor  x8, x8, x19
r215:
    slt x29, x8, x18
    and x17, x5, x29
    lui  x20, 0xc95db
    lui  x27, 0xbad7c
    remu x10, x15, x2
    lui  x22, 0xbe59f
    and x11, x18, x12
    sra x2, x16, x7
    srli x1, x4, 19
    ori x1, x16, 440
    bltu x9, x19, r216
    addi x29, x29, 1
    xor  x9, x9, x29
r216:
    sub x8, x3, x29
    lui  x25, 0xfe2dc
    bge x9, x15, r217
    addi x25, x25, 1
    xor  x9, x9, x25
r217:
    div x17, x19, x7
    and x23, x5, x21
    mulhu x14, x10, x17
    and x15, x2, x20
    sb x18, 55(x31)
    lb x21, 55(x31)
    add  x19, x21, x19
    remu x11, x16, x12
    xor x9, x26, x9
    mulhsu x12, x1, x26
    lui  x2, 0x2d600
    srli x16, x4, 21
    xori x18, x22, 194
    andi x5, x29, -1584
    sh x17, 440(x31)
    lh x5, 440(x31)
    add  x1, x5, x1
    lui  x26, 0x53dea
    sh x1, 104(x31)
    lh x26, 104(x31)
    slt x22, x5, x11
    or x26, x5, x11
    sh x3, 386(x31)
    lhu x17, 386(x31)
    xor x6, x13, x13
    sub x2, x27, x27
    addi x27, x14, -1756
    sub x26, x9, x19
    mulhsu x1, x6, x27
    sltu x15, x19, x8
    srli x19, x29, 2
    srl x26, x12, x24
    mulhsu x14, x1, x9
    srli x18, x11, 17
    sub x19, x28, x27
    sub x11, x2, x17
    add x4, x24, x19
    add x19, x9, x13
    lui  x17, 0xff469
    divu x26, x3, x28
    lui  x16, 0xfaf86
    mulhsu x13, x11, x10
    lui  x19, 0x016f4
    bltu x12, x29, r218
    addi x17, x17, 1
    xor  x12, x12, x17
r218:
    and x23, x24, x22
    sll x29, x28, x22
    mulhu x13, x13, x9
    mulhu x28, x9, x11
    lui  x7, 0x9eafe
    bltu x27, x22, r219
    addi x8, x8, 1
    xor  x27, x27, x8
r219:
    sh x24, 390(x31)
    lh x1, 390(x31)
    add  x18, x1, x18
    divu x28, x4, x29
    srl x29, x19, x9
    sll x18, x25, x4
    mulh x13, x21, x21
    sb x21, 490(x31)
    lb x12, 490(x31)
    add  x3, x12, x3
    sh x5, 400(x31)
    lhu x17, 400(x31)
    add  x15, x17, x15
    bltu x1, x11, r220
    addi x5, x5, 1
    xor  x1, x1, x5
r220:
    bne x23, x3, r221
    addi x6, x6, 1
    xor  x23, x23, x6
r221:
    sw x7, 440(x31)
    lw x3, 440(x31)
    add  x21, x3, x21
    slli x18, x14, 30
    sltu x29, x3, x2
    remu x8, x4, x21
    slti x9, x4, -177
    sw x6, 244(x31)
    lw x8, 244(x31)
    add  x16, x8, x16
    sra x13, x10, x18
    mul x17, x17, x13
    beq x15, x8, r222
    addi x20, x20, 1
    xor  x15, x15, x20
r222:
    add x29, x6, x24
    rem x16, x10, x6
    bltu x26, x14, r223
    addi x27, x27, 1
    xor  x26, x26, x27
r223:
    sltu x6, x22, x3
    sltiu x29, x6, -603
    rem x15, x8, x4
    lui  x1, 0x54704
    lui  x2, 0xa5fe2
    sh x12, 20(x31)
    lhu x2, 20(x31)
    or x23, x12, x4
    sltiu x20, x26, 884
    mul x20, x26, x16
    andi x23, x5, 1707
    sb x10, 347(x31)
    lb x17, 347(x31)
    add  x2, x17, x2
    bltu x13, x19, r224
    addi x27, x27, 1
    xor  x13, x13, x27
r224:
    lui  x13, 0x1d224
    mulh x7, x2, x12
    sub x1, x7, x27
    and x3, x2, x5
    sb x26, 130(x31)
    lbu x29, 130(x31)
    mul x25, x28, x18
    sll x3, x6, x19
    bltu x9, x21, r225
    addi x1, x1, 1
    xor  x9, x9, x1
r225:
    sltu x13, x20, x21
    add x10, x14, x8
    sh x10, 156(x31)
    lhu x29, 156(x31)
    add  x2, x29, x2
    bne x11, x3, r226
    addi x8, x8, 1
    xor  x11, x11, x8
r226:
    or x26, x5, x20
    add x7, x7, x21
    slt x13, x25, x11
    addi x24, x13, 1409
    slti x10, x24, 696
    lui  x28, 0x7fec2
    beq x5, x20, r227
    addi x20, x20, 1
    xor  x5, x5, x20
r227:
    beq x7, x25, r228
    addi x2, x2, 1
    xor  x7, x7, x2
r228:
    sltu x6, x20, x17
    xori x29, x3, -1140
    sra x8, x21, x7
    sra x6, x26, x6
    srai x21, x27, 15
    and x23, x29, x2
    sll x6, x12, x6
    and x17, x17, x25
    rem x6, x9, x17
    slli x1, x20, 3
    bltu x10, x15, r229
    addi x1, x1, 1
    xor  x10, x10, x1
r229:
    or x12, x17, x26
    bne x2, x7, r230
    addi x2, x2, 1
    xor  x2, x2, x2
r230:
    add x29, x18, x26
    sltiu x28, x12, 1975
    div x13, x5, x29
    sh x21, 204(x31)
    lh x14, 204(x31)
    add  x7, x14, x7
    slt x10, x23, x5
    remu x25, x23, x12
    xor x15, x25, x29
    sltu x3, x20, x5
    or x5, x24, x25
    divu x10, x6, x4
    lui  x15, 0xa3c57
    mulhu x12, x20, x21
    or x16, x21, x24
    beq x16, x24, r231
    addi x10, x10, 1
    xor  x16, x16, x10
r231:
    slt x8, x29, x24
    sh x23, 466(x31)
    lh x3, 466(x31)
    div x3, x26, x20
    lui  x4, 0xb5a24
    lui  x7, 0x936ba
    lui  x19, 0x4ad83
    bne x2, x13, r232
    addi x8, x8, 1
    xor  x2, x2, x8
r232:
    mul x2, x19, x10
    sw x16, 368(x31)
    lw x14, 368(x31)
    rem x21, x18, x2
    sub x24, x1, x26
    lui  x11, 0x592aa
    mulhsu x15, x4, x18
    sub x21, x10, x29
    mul x23, x5, x22
    sh x2, 132(x31)
    lhu x4, 132(x31)
    add  x10, x4, x10
    xor x7, x29, x17
    div x25, x20, x10
    slli x14, x18, 4
    sltu x13, x17, x17
    lui  x17, 0x8764e
    sh x2, 72(x31)
    lhu x18, 72(x31)
    add  x21, x18, x21
    mulhsu x8, x20, x4
    bne x22, x9, r233
    addi x17, x17, 1
    xor  x22, x22, x17
r233:
    sltiu x19, x9, 177
    addi x2, x15, 15
    add x21, x28, x27
    sltu x13, x10, x23
    lui  x18, 0x7a846
    sh x23, 56(x31)
    lhu x20, 56(x31)
    srli x18, x20, 4
    sra x26, x17, x12
    andi x19, x13, -2044
    sub x27, x19, x28
    beq x8, x4, r234
    addi x3, x3, 1
    xor  x8, x8, x3
r234:
    remu x29, x28, x11
    sw x12, 92(x31)
    lw x14, 92(x31)
    add  x13, x14, x13
    sub x12, x3, x25
    bne x22, x3, r235
    addi x6, x6, 1
    xor  x22, x22, x6
r235:
    sll x2, x5, x14
    mulhsu x19, x17, x23
    srai x9, x7, 3
    sb x3, 141(x31)
    lb x23, 141(x31)
    add  x13, x23, x13
    blt x28, x15, r236
    addi x8, x8, 1
    xor  x28, x28, x8
r236:
    and x29, x29, x4
    sh x23, 146(x31)
    lh x11, 146(x31)
    xori x27, x20, -1273
    beq x27, x12, r237
    addi x10, x10, 1
    xor  x27, x27, x10
r237:
    remu x16, x22, x16
    slt x14, x2, x17
    sltu x23, x2, x4
    sra x13, x1, x27
    xori x8, x27, 78
    mulhsu x4, x8, x9
    mul x28, x27, x27
    xor x2, x17, x20
    sh x28, 252(x31)
    lhu x24, 252(x31)
    add x8, x25, x3
    addi x24, x4, 395
    sra x24, x22, x28
    sub x15, x26, x7
    sltu x10, x10, x4
    srai x9, x5, 2
    mulhsu x18, x10, x14
    xor x27, x24, x24
    slt x19, x15, x18
    lui  x13, 0xa2def
    slli x18, x18, 29
    bgeu x27, x5, r238
    addi x26, x26, 1
    xor  x27, x27, x26
r238:
    mulhu x9, x5, x21
    remu x21, x1, x20
    xor x20, x28, x10
    srai x15, x12, 4
    sub x26, x15, x4
    xor x26, x15, x11
    mul x11, x18, x10
    slti x16, x8, -1458
    sll x12, x24, x17
    beq x12, x14, r239
    addi x9, x9, 1
    xor  x12, x12, x9
r239:
    or x25, x29, x5
    and x24, x20, x20
    sh x22, 50(x31)
    lhu x27, 50(x31)
    lui  x6, 0x55877
    sb x6, 30(x31)
    lbu x26, 30(x31)
    add  x6, x26, x6
    mul x13, x21, x21
    srai x8, x11, 28
    or x13, x21, x10
    andi x17, x5, 467
    lui  x4, 0x7169f
    lui  x24, 0x62982
    bgeu x2, x4, r240
    addi x20, x20, 1
    xor  x2, x2, x20
r240:
    sltu x3, x14, x19
    lui  x2, 0x5bc38
    srli x18, x10, 13
    sb x17, 117(x31)
    lb x21, 117(x31)
    add  x18, x21, x18
    and x7, x14, x4
    ori x8, x26, 1331
    mul x10, x12, x10
    bge x2, x17, r241
    addi x6, x6, 1
    xor  x2, x2, x6
r241:
    srli x23, x7, 7
    slt x21, x16, x15
    srl x27, x29, x15
    bgeu x6, x12, r242
    addi x8, x8, 1
    xor  x6, x6, x8
r242:
    srai x5, x1, 31
    sra x14, x18, x9
    sh x6, 344(x31)
    lh x3, 344(x31)
    add  x13, x3, x13
    bge x13, x8, r243
    addi x19, x19, 1
    xor  x13, x13, x19
r243:
    sw x17, 252(x31)
    lw x10, 252(x31)
    beq x4, x23, r244
    addi x15, x15, 1
    xor  x4, x4, x15
r244:
    mulhu x22, x19, x7
    mulhsu x26, x21, x29
    add x1, x11, x23
    blt x14, x28, r245
    addi x22, x22, 1
    xor  x14, x14, x22
r245:
    sub x23, x24, x19
    srli x14, x28, 2
    sra x9, x3, x19
    sll x25, x6, x8
    slt x2, x23, x1
    lui  x29, 0x65d7b
    slti x17, x18, -1968
    sb x4, 352(x31)
    lbu x12, 352(x31)
    add  x14, x12, x14
    bne x12, x19, r246
    addi x9, x9, 1
    xor  x12, x12, x9
r246:
    sh x17, 502(x31)
    lhu x27, 502(x31)
    add x3, x26, x16
    add x29, x22, x26
    sh x12, 222(x31)
    lhu x20, 222(x31)
    sw x27, 132(x31)
    lw x18, 132(x31)
    sll x9, x3, x8
    srl x27, x9, x2
    or x19, x17, x5
    divu x10, x29, x1
    div x1, x14, x29
    bltu x9, x23, r247
    addi x24, x24, 1
    xor  x9, x9, x24
r247:
    rem x8, x4, x9
    bgeu x19, x27, r248
    addi x16, x16, 1
    xor  x19, x19, x16
r248:
    add x8, x26, x6
    or x18, x5, x27
    addi x4, x25, -96
    slli x17, x11, 8
    remu x19, x29, x18
    srl x9, x22, x8
    remu x15, x10, x15
    xor x5, x6, x7
    slti x15, x10, 1727
    beq x22, x3, r249
    addi x21, x21, 1
    xor  x22, x22, x21
r249:
    slti x17, x14, -114
    and x28, x13, x7
    sub x8, x15, x4
    add x18, x21, x26
    sw x29, 348(x31)
    lw x18, 348(x31)
    sub x4, x13, x5
    bge x23, x26, r250
    addi x18, x18, 1
    xor  x23, x23, x18
r250:
    srl x18, x16, x12
    sltiu x9, x25, 1563
    sh x16, 2(x31)
    lhu x12, 2(x31)
    sra x21, x18, x3
    sb x23, 1(x31)
    lb x3, 1(x31)
    add  x10, x3, x10
    xor x19, x17, x7
    sw x23, 56(x31)
    lw x5, 56(x31)
    blt x10, x11, r251
    addi x17, x17, 1
    xor  x10, x10, x17
r251:
    add x29, x24, x27
    and x4, x10, x29
    srli x21, x19, 2
    srl x4, x4, x8
    lui  x2, 0x61b7b
    sra x8, x7, x25
    ori x9, x16, 1641
    bge x4, x28, r252
    addi x29, x29, 1
    xor  x4, x4, x29
r252:
    xor x15, x24, x5
    xor x25, x6, x4
    sll x24, x16, x27
    sb x12, 367(x31)
    lbu x25, 367(x31)
    add  x17, x25, x17
    xor x4, x3, x13
    sub x1, x6, x25
    div x25, x14, x11
    mulhu x23, x1, x8
    xor x28, x26, x14
    add x24, x7, x7
    sw x18, 16(x31)
    lw x19, 16(x31)
    add  x23, x19, x23
    srai x9, x14, 28
    sb x3, 48(x31)
    lb x15, 48(x31)
    add  x20, x15, x20
    sub x5, x3, x29
    bgeu x25, x25, r253
    addi x8, x8, 1
    xor  x25, x25, x8
r253:
    sub x2, x7, x27
    rem x25, x16, x8
    bltu x11, x2, r254
    addi x25, x25, 1
    xor  x11, x11, x25
r254:
    andi x24, x25, -583
    blt x6, x27, r255
    addi x29, x29, 1
    xor  x6, x6, x29
r255:
    sb x20, 91(x31)
    lbu x24, 91(x31)
    add  x5, x24, x5
    or x23, x6, x15
    sll x11, x11, x2
    andi x27, x12, 1239
    remu x8, x7, x10
    xor x13, x2, x13
    sra x18, x15, x4
    sh x17, 238(x31)
    lh x26, 238(x31)
    add  x5, x26, x5
    lui  x24, 0x88029
    srl x14, x13, x20
    sb x4, 420(x31)
    lbu x23, 420(x31)
    divu x8, x3, x3
    lui  x9, 0xe75cd
    lui  x21, 0x47df1
    blt x21, x6, r256
    addi x7, x7, 1
    xor  x21, x21, x7
r256:
    sb x10, 166(x31)
    lb x4, 166(x31)
    add  x9, x4, x9
    xori x12, x6, 301
    xor x19, x7, x29
    andi x18, x20, 2033
    sw x29, 164(x31)
    lw x8, 164(x31)
    sltiu x7, x10, -1286
    and x2, x3, x1
    sh x14, 494(x31)
    lh x5, 494(x31)
    add  x15, x5, x15
    blt x12, x16, r257
    addi x5, x5, 1
    xor  x12, x12, x5
r257:
    mulh x5, x11, x2
    srai x22, x17, 25
    sb x25, 28(x31)
    lbu x18, 28(x31)
    add  x23, x18, x23
    sra x1, x21, x18
    sb x7, 417(x31)
    lb x27, 417(x31)
    add  x23, x27, x23
    sra x25, x29, x8
    rem x18, x5, x18
    bge x11, x29, r258
    addi x6, x6, 1
    xor  x11, x11, x6
r258:
    slli x5, x11, 30
    or x8, x3, x20
    sra x18, x9, x14
    mulhu x10, x20, x29
    sltiu x2, x22, 1689
    mul x20, x1, x28
    sw x8, 48(x31)
    lw x5, 48(x31)
    add  x28, x5, x28
    blt x11, x8, r259
    addi x11, x11, 1
    xor  x11, x11, x11
r259:
    sltu x2, x24, x18
    ori x8, x14, -601
    add x20, x11, x25
    and x8, x1, x16
    sll x14, x4, x21
    mulhu x3, x12, x12
    sw x13, 436(x31)
    lw x24, 436(x31)
    sh x25, 168(x31)
    lh x7, 168(x31)
    add  x13, x7, x13
    sltu x10, x23, x7
    sll x10, x11, x20
    add x22, x1, x6
    or x17, x3, x17
    and x8, x5, x23
    add x3, x11, x2
    sltu x23, x29, x25
    sb x3, 81(x31)
    lbu x17, 81(x31)
    add  x1, x17, x1
    sh x11, 220(x31)
    lhu x9, 220(x31)
    add  x9, x9, x9
    mulhsu x23, x1, x26
    slli x26, x15, 10
    and x14, x14, x11
    mulh x1, x24, x28
    lui  x5, 0x7fb71
    sra x1, x14, x19
    and x21, x23, x21
    sra x4, x19, x15
    sw x27, 468(x31)
    lw x29, 468(x31)
    sh x16, 226(x31)
    lh x7, 226(x31)
    add  x4, x7, x4
    bltu x17, x11, r260
    addi x9, x9, 1
    xor  x17, x17, x9
r260:
    mulhsu x13, x21, x12
    divu x17, x17, x2
    sw x18, 416(x31)
    lw x21, 416(x31)
    div x10, x24, x3
    sll x10, x5, x20
    srli x27, x12, 3
    sub x11, x14, x15
    beq x26, x13, r261
    addi x29, x29, 1
    xor  x26, x26, x29
r261:
    mul x19, x14, x29
    xor x27, x13, x14
    lui  x3, 0x88cb1
    or x12, x12, x29
    srai x12, x21, 28
    slli x25, x15, 18
    divu x2, x11, x29
    srl x9, x17, x29
    sh x2, 242(x31)
    lh x20, 242(x31)
    add  x16, x20, x16
    lui  x28, 0x3c2fc
    div x17, x17, x17
    mulhsu x3, x4, x9
    ori x29, x8, -306
    sll x18, x11, x12
    and x8, x15, x4
    mulhu x7, x23, x23
    slti x18, x9, 8
    lui  x4, 0x3ff58
    sh x17, 368(x31)
    lh x17, 368(x31)
    slt x1, x13, x9
    xor x7, x22, x17
    lui  x9, 0x72279
    sll x11, x25, x17
    srl x25, x9, x9
    mulhu x3, x24, x5
    ori x20, x18, -270
    rem x3, x7, x23
    slti x20, x28, -1496
    sw x28, 488(x31)
    lw x18, 488(x31)
    add  x23, x18, x23
    sra x10, x21, x7
    mulhu x3, x23, x3
    sw x21, 12(x31)
    lw x27, 12(x31)
    blt x11, x20, r262
    addi x6, x6, 1
    xor  x11, x11, x6
r262:
    sll x9, x25, x24
    or x9, x2, x8
    sb x19, 490(x31)
    lb x28, 490(x31)
    div x2, x27, x12
    srl x23, x26, x17
    xor x11, x2, x15
    and x5, x4, x1
    xor x11, x7, x21
    and x19, x7, x12
    sltu x23, x19, x22
    beq x17, x29, r263
    addi x25, x25, 1
    xor  x17, x17, x25
r263:
    lui  x20, 0xe5c5b
    or x22, x13, x8
    slt x1, x9, x26
    sltiu x29, x22, -2029
    lui  x10, 0xc6fd3
    mulhsu x4, x14, x21
    add x14, x20, x17
    or x27, x28, x7
    remu x25, x12, x28
    sll x9, x23, x9
    srai x1, x22, 23
    xor x4, x25, x5
    sb x7, 372(x31)
    lb x20, 372(x31)
    add  x11, x20, x11
    sw x21, 4(x31)
    lw x26, 4(x31)
    sltu x1, x20, x12
    srl x11, x5, x9
    sll x20, x7, x25
    add x3, x23, x9
    sltu x4, x4, x5
    slt x8, x13, x25
    xori x28, x7, 284
    sw x15, 16(x31)
    lw x26, 16(x31)
    sh x9, 478(x31)
    lhu x4, 478(x31)
    andi x5, x5, 1028
    sh x4, 146(x31)
    lh x3, 146(x31)
    add  x4, x3, x4
    rem x2, x16, x4
    sub x15, x19, x27
    xor x6, x13, x28
    sra x19, x22, x26
    sra x19, x7, x20
    or x12, x1, x28
    slli x24, x9, 29
    sh x28, 434(x31)
    lh x14, 434(x31)
    slt x19, x17, x2
    remu x2, x9, x2
    div x11, x8, x17
    lui  x17, 0x732e5
    lui  x12, 0x18e88
    slt x6, x18, x18
    sw x20, 460(x31)
    lw x18, 460(x31)
    add  x7, x18, x7
    beq x26, x16, r264
    addi x6, x6, 1
    xor  x26, x26, x6
r264:
    sra x13, x23, x14
    ori x23, x16, -528
    and x10, x7, x28
    blt x8, x3, r265
    addi x29, x29, 1
    xor  x8, x8, x29
r265:
    add x3, x29, x18
    sltiu x1, x19, 1293
    rem x6, x19, x18
    mul x19, x24, x9
    xor x12, x13, x5
    mulh x16, x12, x21
    divu x5, x1, x14
    slt x1, x28, x9
    srai x26, x9, 20
    sb x8, 165(x31)
    lb x7, 165(x31)
    srl x15, x6, x29
    ori x9, x12, 267
    and x9, x15, x14
    sub x11, x8, x4
    andi x10, x22, 1622
    bgeu x1, x23, r266
    addi x12, x12, 1
    xor  x1, x1, x12
r266:
    lui  x18, 0x1f364
    sh x12, 440(x31)
    lh x27, 440(x31)
    xor x25, x15, x7
    sltu x20, x13, x23
    lui  x20, 0x49510
    srl x5, x10, x1
    xor x23, x11, x29
    divu x19, x14, x9
    lui  x21, 0x540bc
    sra x25, x20, x24
    bgeu x10, x11, r267
    addi x25, x25, 1
    xor  x10, x10, x25
r267:
    sub x16, x5, x3
    add x15, x24, x22
    sra x29, x16, x5
    sh x24, 198(x31)
    lh x9, 198(x31)
    and x17, x20, x19
    bltu x3, x9, r268
    addi x27, x27, 1
    xor  x3, x3, x27
r268:
    srl x25, x2, x25
    sltiu x28, x29, -1936
    slli x1, x6, 17
    sb x20, 470(x31)
    lb x13, 470(x31)
    slt x29, x17, x21
    lui  x9, 0x81b6f
    sb x25, 47(x31)
    lb x25, 47(x31)
    bgeu x21, x3, r269
    addi x4, x4, 1
    xor  x21, x21, x4
r269:
    rem x23, x14, x19
    sll x7, x17, x12
    addi x9, x22, -1293
    bne x12, x8, r270
    addi x7, x7, 1
    xor  x12, x12, x7
r270:
    or x2, x5, x29
    sub x4, x14, x13
    sh x19, 448(x31)
    lh x29, 448(x31)
    sll x3, x6, x8
    div x12, x14, x28
    sub x20, x5, x21
    bgeu x1, x4, r271
    addi x1, x1, 1
    xor  x1, x1, x1
r271:
    srl x23, x4, x25
    sh x25, 334(x31)
    lhu x1, 334(x31)
    sw x18, 328(x31)
    lw x27, 328(x31)
    lui  x29, 0x305c3
    remu x22, x1, x26
    bltu x26, x5, r272
    addi x15, x15, 1
    xor  x26, x26, x15
r272:
    xor x28, x28, x12
    xori x15, x14, -714
    mulhsu x25, x18, x7
    srl x29, x8, x3
    slli x24, x27, 6
    sb x29, 351(x31)
    lb x11, 351(x31)
    sltiu x4, x24, 988
    sll x1, x16, x18
    lui  x3, 0x28a95
    or x26, x21, x19
    blt x21, x15, r273
    addi x1, x1, 1
    xor  x21, x21, x1
r273:
    mulhsu x13, x8, x15
    slli x27, x26, 1
    mulh x16, x18, x14
    sw x8, 88(x31)
    lw x4, 88(x31)
    add  x23, x4, x23
    andi x4, x5, 1160
    beq x2, x13, r274
    addi x1, x1, 1
    xor  x2, x2, x1
r274:
    lui  x15, 0xaa070
    srl x16, x16, x19
    sltu x19, x3, x28
    sub x4, x28, x12
    sll x28, x4, x19
    xori x1, x7, -488
    sltiu x7, x23, 1270
    mulhsu x2, x5, x2
    bltu x13, x28, r275
    addi x18, x18, 1
    xor  x13, x13, x18
r275:
    add x21, x8, x9
    and x8, x28, x24
    sll x10, x13, x15
    lui  x8, 0xc67c4
    sh x9, 312(x31)
    lh x6, 312(x31)
    add  x5, x6, x5
    mulhu x9, x4, x21
    sll x28, x9, x13
    sw x27, 72(x31)
    lw x21, 72(x31)
    add  x4, x21, x4
    addi x26, x12, -1745
    sub x25, x6, x16
    bge x28, x2, r276
    addi x22, x22, 1
    xor  x28, x28, x22
r276:
    sub x24, x12, x18
    rem x28, x13, x6
    sll x10, x24, x6
    ori x18, x25, -90
    add x26, x2, x12
    add x2, x6, x21
    sub x23, x22, x17
    sub x9, x29, x21
    lui  x29, 0x8d23a
    beq x21, x19, r277
    addi x21, x21, 1
    xor  x21, x21, x21
r277:
    or x3, x1, x27
    sltu x28, x3, x21
    lui  x19, 0x9de8b
    bgeu x28, x16, r278
    addi x21, x21, 1
    xor  x28, x28, x21
r278:
    sra x6, x29, x10
    lui  x22, 0xda7e2
    ori x22, x25, -952
    sll x5, x25, x15
    add x4, x13, x19
    srli x3, x7, 21
    sb x19, 357(x31)
    lbu x22, 357(x31)
    mulh x29, x2, x21
    srl x1, x26, x27
    mulhu x9, x6, x26
    sb x2, 371(x31)
    lbu x6, 371(x31)
    add  x23, x6, x23
    lui  x26, 0x8c781
    beq x10, x6, r279
    addi x7, x7, 1
    xor  x10, x10, x7
r279:
    sw x27, 76(x31)
    lw x2, 76(x31)
    add  x22, x2, x22
    mul x8, x3, x9
    div x25, x15, x21
    xor x19, x23, x11
    bgeu x13, x22, r280
    addi x4, x4, 1
    xor  x13, x13, x4
r280:
    blt x2, x9, r281
    addi x11, x11, 1
    xor  x2, x2, x11
r281:
    sh x17, 348(x31)
    lh x9, 348(x31)
    lui  x3, 0x89361
    mulh x7, x16, x14
    add x18, x8, x27
    beq x8, x19, r282
    addi x1, x1, 1
    xor  x8, x8, x1
r282:
    mulhu x11, x24, x18
    lui  x20, 0x7e760
    bge x16, x8, r283
    addi x7, x7, 1
    xor  x16, x16, x7
r283:
    sub x26, x6, x11
    slli x8, x17, 16
    sub x11, x29, x23
    or x27, x18, x12
    mulh x4, x26, x27
    sh x21, 306(x31)
    lh x16, 306(x31)
    sh x10, 294(x31)
    lhu x18, 294(x31)
    slt x29, x2, x22
    sra x13, x25, x18
    xor x22, x2, x12
    bge x1, x5, r284
    addi x12, x12, 1
    xor  x1, x1, x12
r284:
    slt x12, x24, x1
    srl x4, x18, x16
    remu x24, x19, x9
    lui  x1, 0xb5939
    sb x14, 4(x31)
    lb x11, 4(x31)
    xor x24, x11, x14
    sra x8, x15, x1
    srl x2, x4, x25
    or x4, x11, x6
    sltu x3, x26, x19
    and x18, x5, x3
    sll x24, x3, x4
    beq x19, x26, r285
    addi x9, x9, 1
    xor  x19, x19, x9
r285:
    slt x12, x21, x15
    or x19, x23, x25
    mulhsu x5, x8, x13
    add x5, x24, x21
    sh x2, 184(x31)
    lh x10, 184(x31)
    sw x19, 4(x31)
    lw x26, 4(x31)
    add  x3, x26, x3
    srli x10, x23, 29
    sra x8, x9, x17
    and x11, x16, x14
    sll x2, x19, x8
    sb x24, 222(x31)
    lb x18, 222(x31)
    add  x5, x18, x5
    or x29, x26, x29
    div x11, x25, x15
    sll x4, x19, x21
    bge x2, x7, r286
    addi x10, x10, 1
    xor  x2, x2, x10
r286:
    div x21, x21, x2
    srl x5, x15, x21
    sub x14, x26, x16
    ori x17, x13, 1340
    or x23, x20, x18
    sh x9, 224(x31)
    lhu x7, 224(x31)
    slt x22, x7, x14
    sltu x18, x12, x20
    blt x14, x28, r287
    addi x7, x7, 1
    xor  x14, x14, x7
r287:
    mulh x14, x17, x17
    sra x21, x16, x17
    slt x27, x22, x14
    or x12, x17, x16
    mulhu x14, x27, x21
    xor x28, x11, x1
    bltu x19, x3, r288
    addi x13, x13, 1
    xor  x19, x19, x13
r288:
    or x29, x27, x11
    sh x27, 312(x31)
    lhu x20, 312(x31)
    sb x17, 57(x31)
    lb x9, 57(x31)
    mulhu x20, x4, x3
    mulhsu x23, x29, x15
    sh x8, 198(x31)
    lh x20, 198(x31)
    add  x10, x20, x10
    bne x5, x26, r289
    addi x20, x20, 1
    xor  x5, x5, x20
r289:
    sll x12, x18, x23
    slti x4, x4, -206
    mulhu x1, x5, x5
    and x5, x13, x12
    xor x20, x10, x5
    slt x6, x3, x2
    sh x10, 76(x31)
    lhu x8, 76(x31)
    sh x23, 88(x31)
    lhu x28, 88(x31)
    sra x12, x13, x16
    sh x22, 250(x31)
    lhu x27, 250(x31)
    add  x18, x27, x18
    xor x9, x13, x12
    sh x2, 232(x31)
    lh x5, 232(x31)
    add  x6, x5, x6
    sb x18, 475(x31)
    lbu x6, 475(x31)
    add  x28, x6, x28
    beq x21, x26, r290
    addi x29, x29, 1
    xor  x21, x21, x29
r290:
    lui  x9, 0xb2ef1
    sh x14, 356(x31)
    lhu x22, 356(x31)
    add  x28, x22, x28
    sb x20, 144(x31)
    lbu x3, 144(x31)
    sltu x13, x15, x5
    slt x18, x10, x14
    sll x28, x2, x3
    sh x16, 252(x31)
    lh x8, 252(x31)
    bltu x7, x28, r291
    addi x6, x6, 1
    xor  x7, x7, x6
r291:
    xor x23, x15, x10
    sltu x27, x17, x21
    blt x3, x18, r292
    addi x6, x6, 1
    xor  x3, x3, x6
r292:
    blt x27, x11, r293
    addi x10, x10, 1
    xor  x27, x27, x10
r293:
    srai x29, x2, 13
    or x13, x24, x9
    sw x10, 320(x31)
    lw x23, 320(x31)
    lui  x13, 0x92158
    add x26, x14, x20
    addi x20, x7, -1208
    xori x14, x5, 1220
    sb x16, 85(x31)
    lbu x11, 85(x31)
    mulh x20, x29, x9
    slti x16, x20, -1887
    srl x12, x21, x29
    slt x14, x13, x14
    mulhu x2, x1, x8
    divu x18, x17, x26
    sh x15, 368(x31)
    lh x9, 368(x31)
    sll x27, x7, x3
    sh x22, 470(x31)
    lh x19, 470(x31)
    sh x9, 366(x31)
    lhu x26, 366(x31)
    add  x9, x26, x9
    mul x25, x13, x10
    lui  x20, 0x1dfd1
    xori x16, x24, -1587
    lui  x28, 0xb01ec
    ori x2, x11, -977
    xor x16, x14, x23
    sw x8, 456(x31)
    lw x16, 456(x31)
    add  x20, x16, x20
    sll x27, x6, x1
    beq x27, x29, r294
    addi x2, x2, 1
    xor  x27, x27, x2
r294:
    mulhu x3, x3, x11
    sw x7, 392(x31)
    lw x11, 392(x31)
    lui  x27, 0xce0c2
    sub x3, x13, x2
    slt x26, x19, x26
    mulhsu x10, x23, x11
    mulhu x3, x15, x27
    bltu x2, x24, r295
    addi x18, x18, 1
    xor  x2, x2, x18
r295:
    lui  x12, 0xcc196
    bgeu x2, x12, r296
    addi x4, x4, 1
    xor  x2, x2, x4
r296:
    sb x6, 74(x31)
    lb x9, 74(x31)
    add  x24, x9, x24
    sll x15, x23, x14
    beq x7, x6, r297
    addi x22, x22, 1
    xor  x7, x7, x22
r297:
    andi x6, x17, -485
    lui  x3, 0x040fd
    sll x16, x9, x11
    blt x20, x23, r298
    addi x19, x19, 1
    xor  x20, x20, x19
r298:
    lui  x24, 0x96804
    bge x18, x20, r299
    addi x1, x1, 1
    xor  x18, x18, x1
r299:
    bne x21, x9, r300
    addi x14, x14, 1
    xor  x21, x21, x14
r300:
    bgeu x8, x29, r301
    addi x1, x1, 1
    xor  x8, x8, x1
r301:
    div x1, x20, x7
    sub x27, x16, x22
    srl x25, x26, x29
    sh x23, 234(x31)
    lh x9, 234(x31)
    add  x27, x9, x27
    sltu x12, x22, x24
    sw x2, 168(x31)
    lw x20, 168(x31)
    add  x20, x20, x20
    blt x23, x9, r302
    addi x1, x1, 1
    xor  x23, x23, x1
r302:
    mul x11, x8, x17
    sll x18, x25, x6
    xor x28, x9, x14
    lui  x1, 0x8cbe9
    xor x4, x7, x11
    ori x21, x29, -1775
    divu x9, x12, x17
    bge x8, x19, r303
    addi x17, x17, 1
    xor  x8, x8, x17
r303:
    bne x19, x3, r304
    addi x25, x25, 1
    xor  x19, x19, x25
r304:
    slt x15, x19, x10
    sh x8, 366(x31)
    lhu x20, 366(x31)
    add  x13, x20, x13
    slt x20, x16, x11
    sltu x9, x12, x17
    lui  x16, 0xf574b
    sb x4, 196(x31)
    lb x22, 196(x31)
    sltu x17, x2, x10
    divu x1, x11, x19
    sb x15, 151(x31)
    lb x4, 151(x31)
    add  x11, x4, x11
    and x9, x14, x25
    remu x19, x3, x16
    sltu x25, x25, x3
    or x5, x17, x8
    addi x17, x14, -1460
    sltiu x13, x11, -277
    srli x14, x8, 14
    lui  x13, 0xde09f
    mulh x20, x13, x6
    lui  x23, 0x9aa76
    add x9, x8, x22
    ori x26, x8, -1651
    blt x6, x2, r305
    addi x7, x7, 1
    xor  x6, x6, x7
r305:
    ori x14, x6, 2003
    bgeu x10, x11, r306
    addi x14, x14, 1
    xor  x10, x10, x14
r306:
    lui  x3, 0x50a6f
    slt x17, x22, x5
    mulhu x23, x27, x11
    sll x29, x6, x3
    and x27, x28, x13
    mulhu x22, x1, x8
    rem x10, x13, x19
    sll x21, x29, x15
    and x24, x11, x27
    sltiu x29, x11, 266
    lui  x3, 0x813fa
    bgeu x4, x23, r307
    addi x22, x22, 1
    xor  x4, x4, x22
r307:
    lui  x12, 0x7c14d
    xor x7, x17, x5
    ori x2, x3, 187
    add x21, x20, x27
    or x18, x24, x22
    bltu x23, x5, r308
    addi x1, x1, 1
    xor  x23, x23, x1
r308:
    sra x23, x12, x14
    xor x3, x11, x3
    or x19, x7, x20
    rem x27, x17, x13
    mulhsu x20, x17, x14
    srl x17, x13, x15
    sub x6, x17, x13
    slti x3, x13, 1924
    sh x18, 12(x31)
    lhu x10, 12(x31)
    add  x3, x10, x3
    lui  x3, 0x8bfb8
    sltiu x21, x28, 402
    sb x6, 255(x31)
    lbu x1, 255(x31)
    add  x12, x1, x12
    sw x20, 272(x31)
    lw x15, 272(x31)
    beq x23, x18, r309
    addi x21, x21, 1
    xor  x23, x23, x21
r309:
    sra x20, x10, x24
    sb x14, 93(x31)
    lbu x25, 93(x31)
    sra x16, x15, x28
    slt x9, x1, x11
    andi x1, x8, -792
    andi x25, x23, -1903
    srl x23, x2, x6
    div x11, x21, x20
    sw x19, 224(x31)
    lw x11, 224(x31)
    add  x4, x11, x4
    add x17, x24, x22
    sb x22, 230(x31)
    lbu x6, 230(x31)
    lui  x5, 0x236eb
    bltu x10, x14, r310
    addi x22, x22, 1
    xor  x10, x10, x22
r310:
    srl x28, x1, x26
    slti x14, x21, 2035
    rem x5, x22, x1
    or x29, x24, x4
    sw x24, 104(x31)
    lw x29, 104(x31)
    xor x27, x10, x25
    srli x24, x9, 15
    lui  x28, 0x47a4c
    blt x8, x24, r311
    addi x5, x5, 1
    xor  x8, x8, x5
r311:
    bge x24, x2, r312
    addi x29, x29, 1
    xor  x24, x24, x29
r312:
    add x26, x23, x17
    and x9, x24, x14
    bgeu x5, x9, r313
    addi x22, x22, 1
    xor  x5, x5, x22
r313:
    mul x26, x12, x10
    sb x18, 246(x31)
    lb x15, 246(x31)
    add  x16, x15, x16
    mul x12, x13, x27
    bltu x13, x15, r314
    addi x15, x15, 1
    xor  x13, x13, x15
r314:
    sh x18, 106(x31)
    lh x3, 106(x31)
    add  x29, x3, x29
    lui  x22, 0x85c52
    sub x24, x22, x19
    sw x6, 452(x31)
    lw x1, 452(x31)
    xor x29, x21, x3
    sb x7, 421(x31)
    lbu x6, 421(x31)
    mul x17, x2, x20
    sra x19, x9, x21
    add x2, x26, x16
    remu x23, x7, x3
    sub x11, x5, x19
    remu x5, x22, x2
    ori x20, x26, -1597
    sub x7, x4, x21
    sw x20, 316(x31)
    lw x17, 316(x31)
    sw x27, 248(x31)
    lw x11, 248(x31)
    add  x23, x11, x23
    sra x1, x7, x7
    sub x11, x22, x4
    sb x7, 307(x31)
    lb x2, 307(x31)
    add  x7, x2, x7
    sra x15, x14, x13
    rem x10, x11, x26
    blt x7, x26, r315
    addi x17, x17, 1
    xor  x7, x7, x17
r315:
    sra x5, x8, x8
    lui  x17, 0x90a8f
    bge x18, x3, r316
    addi x9, x9, 1
    xor  x18, x18, x9
r316:
    srl x18, x3, x29
    slt x3, x7, x23
    sra x19, x19, x25
    lui  x14, 0x133e9
    blt x4, x15, r317
    addi x4, x4, 1
    xor  x4, x4, x4
r317:
    bge x24, x19, r318
    addi x8, x8, 1
    xor  x24, x24, x8
r318:
    or x16, x25, x2
    slli x7, x13, 20
    sra x10, x25, x19
    lui  x17, 0xc000e
    rem x27, x9, x17
    bne x10, x19, r319
    addi x26, x26, 1
    xor  x10, x10, x26
r319:
    bgeu x28, x28, r320
    addi x16, x16, 1
    xor  x28, x28, x16
r320:
    slt x18, x28, x8
    sh x19, 32(x31)
    lh x8, 32(x31)
    add  x22, x8, x22
    add x4, x5, x27
    or x24, x4, x13
    bge x21, x5, r321
    addi x13, x13, 1
    xor  x21, x21, x13
r321:
    beq x1, x28, r322
    addi x16, x16, 1
    xor  x1, x1, x16
r322:
    or x19, x26, x8
    divu x25, x4, x5
    sll x4, x23, x25
    andi x2, x1, 1148
    sltu x8, x27, x7
    sw x5, 424(x31)
    lw x12, 424(x31)
    add  x27, x12, x27
    andi x26, x18, 1197
    mulhsu x4, x19, x24
    sb x1, 459(x31)
    lbu x13, 459(x31)
    addi x23, x21, 1125
    xori x1, x16, 606
    ori x28, x21, 1934
    srli x27, x7, 23
    sub x12, x9, x28
    srl x10, x27, x6
    sb x17, 267(x31)
    lb x29, 267(x31)
    add  x23, x29, x23
    remu x6, x24, x4
    add x4, x11, x5
    andi x27, x5, -188
    sb x2, 401(x31)
    lb x9, 401(x31)
    add  x24, x9, x24
    srl x14, x13, x7
    and x2, x27, x14
    sub x28, x16, x29
    div x19, x1, x1
    addi x23, x3, 1145
    add x3, x27, x12
    sub x8, x1, x29
    add x18, x4, x19
    sub x26, x21, x6
    bltu x28, x11, r323
    addi x19, x19, 1
    xor  x28, x28, x19
r323:
    sw x6, 296(x31)
    lw x11, 296(x31)
    sh x8, 476(x31)
    lhu x7, 476(x31)
    sh x23, 338(x31)
    lhu x13, 338(x31)
    add  x29, x13, x29
    sb x18, 187(x31)
    lb x19, 187(x31)
    srai x24, x1, 26
    lui  x21, 0x69469
    srli x9, x20, 31
    sb x17, 383(x31)
    lb x12, 383(x31)
    mulhsu x10, x25, x25
    or x12, x28, x11
    blt x22, x24, r324
    addi x2, x2, 1
    xor  x22, x22, x2
r324:
    or x14, x16, x11
    srl x3, x5, x15
    sub x14, x10, x22
    beq x28, x20, r325
    addi x16, x16, 1
    xor  x28, x28, x16
r325:
    sh x15, 230(x31)
    lhu x10, 230(x31)
    add  x16, x10, x16
    lui  x8, 0xf4cdc
    ori x15, x15, 906
    and x3, x24, x4
    mulh x20, x25, x10
    xor x8, x28, x22
    sb x12, 405(x31)
    lbu x9, 405(x31)
    andi x4, x18, -2014
    sb x4, 421(x31)
    lb x8, 421(x31)
    add  x27, x8, x27
    sh x7, 192(x31)
    lh x26, 192(x31)
    add  x12, x26, x12
    xori x27, x8, 1404
    sra x24, x18, x29
    slt x25, x16, x26
    div x3, x21, x13
    mulh x29, x18, x17
    sra x19, x14, x11
    sll x20, x12, x1
    xori x8, x17, -789
    mul x16, x15, x27
    lui  x2, 0x16b6b
    bne x11, x2, r326
    addi x19, x19, 1
    xor  x11, x11, x19
r326:
    sh x22, 82(x31)
    lhu x14, 82(x31)
    or x8, x21, x9
    sltu x11, x29, x6
    addi x29, x12, -1340
    xor x29, x20, x7
    slt x2, x6, x10
    ori x15, x14, -684
    srli x2, x23, 11
    sra x15, x21, x8
    lui  x5, 0x0f8c4
    sltu x19, x11, x5
    sll x11, x26, x29
    slt x16, x20, x2
    mulhu x9, x5, x1
    mulh x11, x20, x10
    addi x27, x19, 1287
    and x15, x22, x21
    beq x7, x11, r327
    addi x27, x27, 1
    xor  x7, x7, x27
r327:
    mulh x10, x17, x24
    add x8, x21, x25
    lui  x26, 0x53ba1
    lui  x8, 0x76edb
    and x20, x20, x19
    mulhsu x20, x20, x22
    sra x13, x28, x4
    div x1, x2, x9
    and x3, x18, x15
    mulh x17, x20, x17
    mulh x29, x13, x4
    andi x21, x5, 2000
    or x7, x9, x2
    sb x20, 300(x31)
    lbu x7, 300(x31)
    lui  x15, 0xa0311
    sra x1, x15, x22
    slli x26, x8, 12
    sll x1, x14, x8
    div x28, x9, x5
    sll x3, x23, x27
    srl x12, x1, x22
    sltiu x24, x5, -1264
    sh x17, 306(x31)
    lh x10, 306(x31)
    add  x6, x10, x6
    bgeu x14, x29, r328
    addi x23, x23, 1
    xor  x14, x14, x23
r328:
    slt x9, x19, x9
    sub x6, x18, x7
    bne x27, x12, r329
    addi x16, x16, 1
    xor  x27, x27, x16
r329:
    add x16, x29, x13
    sra x27, x24, x24
    lui  x15, 0x1fd09
    sw x8, 276(x31)
    lw x2, 276(x31)
    add  x21, x2, x21
    xor x10, x12, x1
    srl x12, x9, x23
    sltiu x23, x8, 1177
    divu x29, x22, x18
    ori x26, x16, 1674
    sll x7, x6, x21
    mulh x25, x8, x18
    slt x16, x6, x18
    srli x5, x25, 24
    blt x8, x19, r330
    addi x6, x6, 1
    xor  x8, x8, x6
r330:
    xor x25, x26, x17
    sltu x4, x22, x21
    add x16, x16, x23
    sub x16, x4, x5
    bltu x23, x16, r331
    addi x22, x22, 1
    xor  x23, x23, x22
r331:
    and x1, x2, x1
    or x22, x18, x22
    xor x25, x24, x16
    addi x13, x17, -234
    srl x11, x27, x20
    lui  x8, 0x40a19
    mulhsu x12, x3, x26
    lui  x27, 0xa8744
    ori x14, x13, -206
    and x21, x21, x17
    lui  x22, 0x26fb0
    sh x9, 182(x31)
    lhu x4, 182(x31)
    sll x18, x17, x13
    addi x8, x14, 662
    beq x21, x1, r332
    addi x2, x2, 1
    xor  x21, x21, x2
r332:
    srli x3, x4, 30
    sw   x1, 1028(x31)
    sw   x2, 1032(x31)
    sw   x3, 1036(x31)
    sw   x4, 1040(x31)
    sw   x5, 1044(x31)
    sw   x6, 1048(x31)
    sw   x7, 1052(x31)
    sw   x8, 1056(x31)
    sw   x9, 1060(x31)
    sw   x10, 1064(x31)
    sw   x11, 1068(x31)
    sw   x12, 1072(x31)
    sw   x13, 1076(x31)
    sw   x14, 1080(x31)
    sw   x15, 1084(x31)
    sw   x16, 1088(x31)
    sw   x17, 1092(x31)
    sw   x18, 1096(x31)
    sw   x19, 1100(x31)
    sw   x20, 1104(x31)
    sw   x21, 1108(x31)
    sw   x22, 1112(x31)
    sw   x23, 1116(x31)
    sw   x24, 1120(x31)
    sw   x25, 1124(x31)
    sw   x26, 1128(x31)
    sw   x27, 1132(x31)
    sw   x28, 1136(x31)
    sw   x29, 1140(x31)
    ebreak
