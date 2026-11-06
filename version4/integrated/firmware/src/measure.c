/* ============================================================================
 * measure.c - run one filter in software and on the accelerator, time both
 * with the CYCLE counter and count differing pixels.
 * Owner: Tadi Lakshmi Sai Srinivas
 *
 * Software result -> IMG_SW, accelerator result -> IMG_HW, both from IMG_IN,
 * so no image copy is timed. Comparison time is not included in either timer.
 * ========================================================================== */
#include "platform.h"
#include "accel_driver.h"
#include "measure.h"

/* 2,000,000 elapsed clocks (80 ms at 25 MHz), including configuration. */
#define ACCEL_TIMEOUT_CYCLES 2000000u

comparison compare_filter(const filter_config *config)
{
    comparison result = { 0u, 0u, 0u, 0u, ACCEL_OK };

    uint32_t start = read_cycle_counter();
    software_filter(IMG_IN, IMG_SW, config);
    result.software_cycles = read_cycle_counter() - start;

    accel_timing timing = { 0 };
    result.status = accel_run(config, ACCEL_TIMEOUT_CYCLES, &timing);
    result.hardware_cycles = timing.hardware_cycles;
    result.path_cycles     = timing.path_cycles;

    if (result.status == ACCEL_OK) {
        result.mismatches = count_mismatches(IMG_SW, IMG_HW, G18_IMG_PIXELS);
    } else {
        result.mismatches = G18_IMG_PIXELS;     /* no valid hardware result */
    }
    return result;
}
