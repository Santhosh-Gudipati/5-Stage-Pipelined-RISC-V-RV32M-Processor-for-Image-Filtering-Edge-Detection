/* ============================================================================
 * start.S - reset entry (address 0)            Owner: Tadi Lakshmi Sai Srinivas
 * Sets the stack pointer, clears .bss and calls main. The firmware keeps no
 * initialised writable data (.data must be empty, checked by link.ld), so a
 * reset without reloading the BRAMs always starts from a clean state.
 * ========================================================================== */
    .section .text.start, "ax"
    .globl _start
_start:
    la      sp, __stack_top
    la      t0, __bss_start
    la      t1, __bss_end
clear_bss:
    bgeu    t0, t1, bss_done
    sw      zero, 0(t0)
    addi    t0, t0, 4
    j       clear_bss
bss_done:
    call    main
hang:
    j       hang
