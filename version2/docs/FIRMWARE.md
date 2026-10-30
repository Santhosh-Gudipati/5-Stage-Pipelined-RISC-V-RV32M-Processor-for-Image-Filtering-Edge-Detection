# RGB firmware

Sources are under firmware/src and firmware/include. Build with
`python3 scripts/build_firmware.py --zig` (Zig/Clang RV32IM) or
`python3 scripts/build_firmware.py` (installed bare-metal GCC).
The exact executed command and ELF checksum are in reports/firmware_provenance.json.

The linker keeps IMEM at 0x00000000/32 KiB and DMEM at 0x00010000/32 KiB,
reserving at least 4 KiB for the stack. CPU Sobel luminance scratch occupies
4 KiB of .bss inside DMEM. It is cleared by the original startup assembly.
Image results remain in the dedicated image memories, not DMEM or the stack.

The firmware image maps are 8192 IMEM words, 8192 DMEM words and 3072 stored-image
words. The stored image initializes the R/gray plane with the original sample;
G/B start at zero. U/R preserve their wire formats; V/C implement RGB.

Rebuild and rerun tests after editing C. Reset/rebuild Vivado synthesis afterward
so changed BRAM initialization files are incorporated. Never mix the old ELF
with the new memory decoder. Driver configuration explicitly writes FORMAT for
every command, including switching back to grayscale after an RGB command.
