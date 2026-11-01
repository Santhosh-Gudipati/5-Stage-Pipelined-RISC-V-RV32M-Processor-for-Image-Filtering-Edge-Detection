/* ============================================================================
 * link.ld - memory layout (contract section 3)  Owner: Tadi Lakshmi Sai Srinivas
 *   IMEM 0x0000_0000 32 KiB : code
 *   DMEM 0x0001_0000 32 KiB : constants, .bss, stack (top 4 KiB reserved)
 * ========================================================================== */
OUTPUT_ARCH(riscv)
ENTRY(_start)

MEMORY
{
    IMEM (rx)  : ORIGIN = 0x00000000, LENGTH = 32K
    DMEM (rw)  : ORIGIN = 0x00010000, LENGTH = 32K
}

SECTIONS
{
    .text : {
        KEEP(*(.text.start))
        *(.text .text.*)
    } > IMEM

    .rodata : {
        *(.rodata .rodata.* .srodata .srodata.*)
    } > DMEM

    .data : {
        *(.data .data.* .sdata .sdata.*)
    } > DMEM

    .bss (NOLOAD) : {
        . = ALIGN(4);
        __bss_start = .;
        *(.bss .bss.* .sbss .sbss.* COMMON)
        . = ALIGN(4);
        __bss_end = .;
    } > DMEM

    __stack_top = ORIGIN(DMEM) + LENGTH(DMEM);

    ASSERT(SIZEOF(.data) == 0, "Initialised writable data is not allowed (no loader after reset)")
    ASSERT(__bss_end <= __stack_top - 4096, "DMEM too full: less than 4 KiB left for the stack")

    /DISCARD/ : { *(.comment .note* .eh_frame .riscv.attributes) }
}
