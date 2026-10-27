.section .text
.globl _start
_start:
    li   x31, 0x10000
    li   x5, 0x55555555
    li   x6, 7
    mul x7, x5, x6
    sw   x7, 0(x31)
    li   x5, 0x80000001
    li   x6, 0xAAAAAAAA
    mul x7, x5, x6
    sw   x7, 4(x31)
    li   x5, 12345
    li   x6, 2
    mul x7, x5, x6
    sw   x7, 8(x31)
    li   x5, 0x80000001
    li   x6, 0x7FFFFFFF
    mul x7, x5, x6
    sw   x7, 12(x31)
    li   x5, 12345
    li   x6, 0x55555555
    mul x7, x5, x6
    sw   x7, 16(x31)
    li   x5, 0x7FFFFFFF
    li   x6, 0x80000000
    mul x7, x5, x6
    sw   x7, 20(x31)
    li   x5, 0xFFFFFFFE
    li   x6, 0x80000001
    mul x7, x5, x6
    sw   x7, 24(x31)
    li   x5, 12345
    li   x6, -1
    mul x7, x5, x6
    sw   x7, 28(x31)
    li   x5, -1
    li   x6, 0x80000001
    mul x7, x5, x6
    sw   x7, 32(x31)
    li   x5, 0x55555555
    li   x6, 1
    mul x7, x5, x6
    sw   x7, 36(x31)
    li   x5, 0xFFFFFFFE
    li   x6, 0
    mul x7, x5, x6
    sw   x7, 40(x31)
    li   x5, -2
    li   x6, -2
    mul x7, x5, x6
    sw   x7, 44(x31)
    li   x5, 0x80000001
    li   x6, 0xAAAAAAAA
    mul x7, x5, x6
    sw   x7, 48(x31)
    li   x5, -98765
    li   x6, 0
    mul x7, x5, x6
    sw   x7, 52(x31)
    li   x5, 0x80000000
    li   x6, -1
    mul x7, x5, x6
    sw   x7, 56(x31)
    li   x5, 123
    li   x6, 0
    mul x7, x5, x6
    sw   x7, 60(x31)
    li   x5, -123
    li   x6, 0
    mul x7, x5, x6
    sw   x7, 64(x31)
    li   x5, 0
    li   x6, 0
    mul x7, x5, x6
    sw   x7, 68(x31)
    li   x5, 2
    li   x6, 0
    mulh x7, x5, x6
    sw   x7, 72(x31)
    li   x5, 12345
    li   x6, 0x55555555
    mulh x7, x5, x6
    sw   x7, 76(x31)
    li   x5, 2
    li   x6, 1
    mulh x7, x5, x6
    sw   x7, 80(x31)
    li   x5, -2
    li   x6, 0x7FFFFFFF
    mulh x7, x5, x6
    sw   x7, 84(x31)
    li   x5, -2
    li   x6, 12345
    mulh x7, x5, x6
    sw   x7, 88(x31)
    li   x5, 0xAAAAAAAA
    li   x6, 7
    mulh x7, x5, x6
    sw   x7, 92(x31)
    li   x5, -1
    li   x6, -98765
    mulh x7, x5, x6
    sw   x7, 96(x31)
    li   x5, 0x55555555
    li   x6, 0x80000000
    mulh x7, x5, x6
    sw   x7, 100(x31)
    li   x5, 12345
    li   x6, -7
    mulh x7, x5, x6
    sw   x7, 104(x31)
    li   x5, -2
    li   x6, 0xFFFFFFFE
    mulh x7, x5, x6
    sw   x7, 108(x31)
    li   x5, -1
    li   x6, -2
    mulh x7, x5, x6
    sw   x7, 112(x31)
    li   x5, -98765
    li   x6, 0
    mulh x7, x5, x6
    sw   x7, 116(x31)
    li   x5, -2
    li   x6, 1
    mulh x7, x5, x6
    sw   x7, 120(x31)
    li   x5, -1
    li   x6, 1
    mulh x7, x5, x6
    sw   x7, 124(x31)
    li   x5, 0x80000000
    li   x6, -1
    mulh x7, x5, x6
    sw   x7, 128(x31)
    li   x5, 123
    li   x6, 0
    mulh x7, x5, x6
    sw   x7, 132(x31)
    li   x5, -123
    li   x6, 0
    mulh x7, x5, x6
    sw   x7, 136(x31)
    li   x5, 0
    li   x6, 0
    mulh x7, x5, x6
    sw   x7, 140(x31)
    li   x5, -98765
    li   x6, 0x55555555
    mulhsu x7, x5, x6
    sw   x7, 144(x31)
    li   x5, 0
    li   x6, 0x80000000
    mulhsu x7, x5, x6
    sw   x7, 148(x31)
    li   x5, -1
    li   x6, -2
    mulhsu x7, x5, x6
    sw   x7, 152(x31)
    li   x5, 2
    li   x6, 1
    mulhsu x7, x5, x6
    sw   x7, 156(x31)
    li   x5, 0xFFFFFFFE
    li   x6, 7
    mulhsu x7, x5, x6
    sw   x7, 160(x31)
    li   x5, -1
    li   x6, 2
    mulhsu x7, x5, x6
    sw   x7, 164(x31)
    li   x5, 0
    li   x6, 0x80000000
    mulhsu x7, x5, x6
    sw   x7, 168(x31)
    li   x5, 0xAAAAAAAA
    li   x6, -98765
    mulhsu x7, x5, x6
    sw   x7, 172(x31)
    li   x5, 0x7FFFFFFF
    li   x6, 0xAAAAAAAA
    mulhsu x7, x5, x6
    sw   x7, 176(x31)
    li   x5, -7
    li   x6, 0x55555555
    mulhsu x7, x5, x6
    sw   x7, 180(x31)
    li   x5, 1
    li   x6, 0x80000001
    mulhsu x7, x5, x6
    sw   x7, 184(x31)
    li   x5, 0x80000001
    li   x6, 1
    mulhsu x7, x5, x6
    sw   x7, 188(x31)
    li   x5, 1
    li   x6, 0x80000001
    mulhsu x7, x5, x6
    sw   x7, 192(x31)
    li   x5, 2
    li   x6, -98765
    mulhsu x7, x5, x6
    sw   x7, 196(x31)
    li   x5, 0x80000000
    li   x6, -1
    mulhsu x7, x5, x6
    sw   x7, 200(x31)
    li   x5, 123
    li   x6, 0
    mulhsu x7, x5, x6
    sw   x7, 204(x31)
    li   x5, -123
    li   x6, 0
    mulhsu x7, x5, x6
    sw   x7, 208(x31)
    li   x5, 0
    li   x6, 0
    mulhsu x7, x5, x6
    sw   x7, 212(x31)
    li   x5, 0x7FFFFFFF
    li   x6, 0x80000000
    mulhu x7, x5, x6
    sw   x7, 216(x31)
    li   x5, -7
    li   x6, -2
    mulhu x7, x5, x6
    sw   x7, 220(x31)
    li   x5, 0x7FFFFFFF
    li   x6, 0xAAAAAAAA
    mulhu x7, x5, x6
    sw   x7, 224(x31)
    li   x5, 0x80000000
    li   x6, 1
    mulhu x7, x5, x6
    sw   x7, 228(x31)
    li   x5, 7
    li   x6, 0xAAAAAAAA
    mulhu x7, x5, x6
    sw   x7, 232(x31)
    li   x5, 0x7FFFFFFF
    li   x6, -2
    mulhu x7, x5, x6
    sw   x7, 236(x31)
    li   x5, 0x55555555
    li   x6, 0x7FFFFFFF
    mulhu x7, x5, x6
    sw   x7, 240(x31)
    li   x5, 0x55555555
    li   x6, -1
    mulhu x7, x5, x6
    sw   x7, 244(x31)
    li   x5, 0x55555555
    li   x6, 0xFFFFFFFE
    mulhu x7, x5, x6
    sw   x7, 248(x31)
    li   x5, 0x80000000
    li   x6, -1
    mulhu x7, x5, x6
    sw   x7, 252(x31)
    li   x5, 12345
    li   x6, -1
    mulhu x7, x5, x6
    sw   x7, 256(x31)
    li   x5, 0x80000000
    li   x6, 1
    mulhu x7, x5, x6
    sw   x7, 260(x31)
    li   x5, 12345
    li   x6, 0xFFFFFFFE
    mulhu x7, x5, x6
    sw   x7, 264(x31)
    li   x5, -98765
    li   x6, -98765
    mulhu x7, x5, x6
    sw   x7, 268(x31)
    li   x5, 0x80000000
    li   x6, -1
    mulhu x7, x5, x6
    sw   x7, 272(x31)
    li   x5, 123
    li   x6, 0
    mulhu x7, x5, x6
    sw   x7, 276(x31)
    li   x5, -123
    li   x6, 0
    mulhu x7, x5, x6
    sw   x7, 280(x31)
    li   x5, 0
    li   x6, 0
    mulhu x7, x5, x6
    sw   x7, 284(x31)
    li   x5, 12345
    li   x6, -98765
    div x7, x5, x6
    sw   x7, 288(x31)
    li   x5, -1
    li   x6, -2
    div x7, x5, x6
    sw   x7, 292(x31)
    li   x5, 2
    li   x6, -1
    div x7, x5, x6
    sw   x7, 296(x31)
    li   x5, 0x80000000
    li   x6, 0x55555555
    div x7, x5, x6
    sw   x7, 300(x31)
    li   x5, 1
    li   x6, 12345
    div x7, x5, x6
    sw   x7, 304(x31)
    li   x5, 0x55555555
    li   x6, 0xFFFFFFFE
    div x7, x5, x6
    sw   x7, 308(x31)
    li   x5, -1
    li   x6, 0
    div x7, x5, x6
    sw   x7, 312(x31)
    li   x5, 0x7FFFFFFF
    li   x6, 0
    div x7, x5, x6
    sw   x7, 316(x31)
    li   x5, 0
    li   x6, 2
    div x7, x5, x6
    sw   x7, 320(x31)
    li   x5, 0x80000001
    li   x6, 0xFFFFFFFE
    div x7, x5, x6
    sw   x7, 324(x31)
    li   x5, 0x80000001
    li   x6, 0x7FFFFFFF
    div x7, x5, x6
    sw   x7, 328(x31)
    li   x5, 7
    li   x6, 0x7FFFFFFF
    div x7, x5, x6
    sw   x7, 332(x31)
    li   x5, -1
    li   x6, 0x80000000
    div x7, x5, x6
    sw   x7, 336(x31)
    li   x5, 0x55555555
    li   x6, 12345
    div x7, x5, x6
    sw   x7, 340(x31)
    li   x5, 0x80000000
    li   x6, -1
    div x7, x5, x6
    sw   x7, 344(x31)
    li   x5, 123
    li   x6, 0
    div x7, x5, x6
    sw   x7, 348(x31)
    li   x5, -123
    li   x6, 0
    div x7, x5, x6
    sw   x7, 352(x31)
    li   x5, 0
    li   x6, 0
    div x7, x5, x6
    sw   x7, 356(x31)
    li   x5, 0x7FFFFFFF
    li   x6, 1
    divu x7, x5, x6
    sw   x7, 360(x31)
    li   x5, -7
    li   x6, 2
    divu x7, x5, x6
    sw   x7, 364(x31)
    li   x5, 0xFFFFFFFE
    li   x6, 7
    divu x7, x5, x6
    sw   x7, 368(x31)
    li   x5, 0x80000000
    li   x6, 0x55555555
    divu x7, x5, x6
    sw   x7, 372(x31)
    li   x5, 7
    li   x6, -2
    divu x7, x5, x6
    sw   x7, 376(x31)
    li   x5, -98765
    li   x6, -2
    divu x7, x5, x6
    sw   x7, 380(x31)
    li   x5, -7
    li   x6, 0xAAAAAAAA
    divu x7, x5, x6
    sw   x7, 384(x31)
    li   x5, 2
    li   x6, 0x7FFFFFFF
    divu x7, x5, x6
    sw   x7, 388(x31)
    li   x5, 0x80000001
    li   x6, 0
    divu x7, x5, x6
    sw   x7, 392(x31)
    li   x5, 12345
    li   x6, 0xFFFFFFFE
    divu x7, x5, x6
    sw   x7, 396(x31)
    li   x5, 12345
    li   x6, 0x80000001
    divu x7, x5, x6
    sw   x7, 400(x31)
    li   x5, -7
    li   x6, -7
    divu x7, x5, x6
    sw   x7, 404(x31)
    li   x5, -1
    li   x6, -1
    divu x7, x5, x6
    sw   x7, 408(x31)
    li   x5, 1
    li   x6, 0x80000000
    divu x7, x5, x6
    sw   x7, 412(x31)
    li   x5, 0x80000000
    li   x6, -1
    divu x7, x5, x6
    sw   x7, 416(x31)
    li   x5, 123
    li   x6, 0
    divu x7, x5, x6
    sw   x7, 420(x31)
    li   x5, -123
    li   x6, 0
    divu x7, x5, x6
    sw   x7, 424(x31)
    li   x5, 0
    li   x6, 0
    divu x7, x5, x6
    sw   x7, 428(x31)
    li   x5, 0xAAAAAAAA
    li   x6, 0x80000001
    rem x7, x5, x6
    sw   x7, 432(x31)
    li   x5, 0xAAAAAAAA
    li   x6, 0x80000001
    rem x7, x5, x6
    sw   x7, 436(x31)
    li   x5, -2
    li   x6, 0
    rem x7, x5, x6
    sw   x7, 440(x31)
    li   x5, 0x55555555
    li   x6, -7
    rem x7, x5, x6
    sw   x7, 444(x31)
    li   x5, 0x80000000
    li   x6, 0x55555555
    rem x7, x5, x6
    sw   x7, 448(x31)
    li   x5, 1
    li   x6, -1
    rem x7, x5, x6
    sw   x7, 452(x31)
    li   x5, -1
    li   x6, 0x80000001
    rem x7, x5, x6
    sw   x7, 456(x31)
    li   x5, 0x80000001
    li   x6, 2
    rem x7, x5, x6
    sw   x7, 460(x31)
    li   x5, 0x80000001
    li   x6, 0
    rem x7, x5, x6
    sw   x7, 464(x31)
    li   x5, 0xFFFFFFFE
    li   x6, -7
    rem x7, x5, x6
    sw   x7, 468(x31)
    li   x5, -98765
    li   x6, -1
    rem x7, x5, x6
    sw   x7, 472(x31)
    li   x5, -2
    li   x6, 0x7FFFFFFF
    rem x7, x5, x6
    sw   x7, 476(x31)
    li   x5, 0x7FFFFFFF
    li   x6, -1
    rem x7, x5, x6
    sw   x7, 480(x31)
    li   x5, 0xAAAAAAAA
    li   x6, -7
    rem x7, x5, x6
    sw   x7, 484(x31)
    li   x5, 0x80000000
    li   x6, -1
    rem x7, x5, x6
    sw   x7, 488(x31)
    li   x5, 123
    li   x6, 0
    rem x7, x5, x6
    sw   x7, 492(x31)
    li   x5, -123
    li   x6, 0
    rem x7, x5, x6
    sw   x7, 496(x31)
    li   x5, 0
    li   x6, 0
    rem x7, x5, x6
    sw   x7, 500(x31)
    li   x5, -1
    li   x6, 0x7FFFFFFF
    remu x7, x5, x6
    sw   x7, 504(x31)
    li   x5, 0x80000000
    li   x6, 0x80000001
    remu x7, x5, x6
    sw   x7, 508(x31)
    li   x5, 2
    li   x6, -2
    remu x7, x5, x6
    sw   x7, 512(x31)
    li   x5, 7
    li   x6, 0xAAAAAAAA
    remu x7, x5, x6
    sw   x7, 516(x31)
    li   x5, -2
    li   x6, -1
    remu x7, x5, x6
    sw   x7, 520(x31)
    li   x5, 0x80000000
    li   x6, 0x80000001
    remu x7, x5, x6
    sw   x7, 524(x31)
    li   x5, 1
    li   x6, -7
    remu x7, x5, x6
    sw   x7, 528(x31)
    li   x5, 0x55555555
    li   x6, 2
    remu x7, x5, x6
    sw   x7, 532(x31)
    li   x5, 7
    li   x6, 0xFFFFFFFE
    remu x7, x5, x6
    sw   x7, 536(x31)
    li   x5, 0x7FFFFFFF
    li   x6, 7
    remu x7, x5, x6
    sw   x7, 540(x31)
    li   x5, 0x55555555
    li   x6, 0x80000001
    remu x7, x5, x6
    sw   x7, 544(x31)
    li   x5, 7
    li   x6, 0x55555555
    remu x7, x5, x6
    sw   x7, 548(x31)
    li   x5, 2
    li   x6, 2
    remu x7, x5, x6
    sw   x7, 552(x31)
    li   x5, 7
    li   x6, -7
    remu x7, x5, x6
    sw   x7, 556(x31)
    li   x5, 0x80000000
    li   x6, -1
    remu x7, x5, x6
    sw   x7, 560(x31)
    li   x5, 123
    li   x6, 0
    remu x7, x5, x6
    sw   x7, 564(x31)
    li   x5, -123
    li   x6, 0
    remu x7, x5, x6
    sw   x7, 568(x31)
    li   x5, 0
    li   x6, 0
    remu x7, x5, x6
    sw   x7, 572(x31)
    li   x1, 1000
    li   x2, 37
    mul  x3, x1, x2
    mul  x4, x3, x2
    div  x5, x4, x2
    rem  x6, x4, x1
    divu x7, x5, x2
    mulhu x8, x4, x4
    add  x9, x7, x8
    div  x10, x1, x0
    beq  x10, x0, wrong
    rem  x11, x1, x0
    bne  x11, x1, wrong
    mul  x12, x11, x11
    sw   x12, 1020(x31)
    j    done
wrong:
    sw   x1, 1016(x31)
done:
    ebreak
