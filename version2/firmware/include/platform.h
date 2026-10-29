/* ============================================================================
 * platform.h - hardware access for the Group 18 firmware
 * Owner: Tadi Lakshmi Sai Srinivas
 *
 * On the FPGA (normal build) registers are plain volatile memory accesses
 * at the addresses of g18_contract.h.
 * In the native test build (-DG18_NATIVE) the same calls go to a mock
 * implemented in firmware/tests/native_platform.c, so the C code can be
 * tested on a laptop. Native tests do NOT prove that the code runs on the
 * RISC-V processor; that is checked at integration.
 * ========================================================================== */
#ifndef PLATFORM_H
#define PLATFORM_H

#include <stdint.h>
#include "g18_contract.h"

#ifdef G18_NATIVE

uint32_t native_mmio_read(uint32_t address);
void     native_mmio_write(uint32_t address, uint32_t value);
volatile uint8_t *native_image(uint32_t base);

#define MMIO_READ(address)         native_mmio_read(address)
#define MMIO_WRITE(address, value) native_mmio_write((address), (value))
#define IMAGE_PTR(base)            native_image(base)

#else

#define MMIO_READ(address)         (*(volatile uint32_t *)(uintptr_t)(address))
#define MMIO_WRITE(address, value) (*(volatile uint32_t *)(uintptr_t)(address) = (value))
#define IMAGE_PTR(base)            ((volatile uint8_t *)(uintptr_t)(base))

#endif

/* Planar image buffers (3 x 64 x 64 bytes each; gray uses the first plane) */
#define IMG_IN   IMAGE_PTR(G18_IMG_IN_BASE)
#define IMG_HW   IMAGE_PTR(G18_IMG_HW_BASE)
#define IMG_SW   IMAGE_PTR(G18_IMG_SW_BASE)

/* Register helpers */
#define ACC_READ(offset)          MMIO_READ(G18_ACCEL_BASE + (offset))
#define ACC_WRITE(offset, value)  MMIO_WRITE(G18_ACCEL_BASE + (offset), (value))
#define SCRATCH_WRITE(index, v)   MMIO_WRITE(G18_SCRATCH_BASE + 4u * (index), (v))

static inline uint32_t read_cycle_counter(void)
{
    return MMIO_READ(G18_COUNTER_BASE + G18_CNT_CYCLE);
}

/* Scratch word numbers used by the firmware */
enum scratch_word {
    SCRATCH_STATUS       = 0,   /* bit0 = firmware ready (LED 2) */
    SCRATCH_DOT          = 1,
    SCRATCH_MEAN         = 2,
    SCRATCH_M_ERRORS     = 3,
    SCRATCH_MISMATCH_G   = 4,
    SCRATCH_MISMATCH_S   = 5,
    SCRATCH_MISMATCH_E   = 6
};

#endif /* PLATFORM_H */
