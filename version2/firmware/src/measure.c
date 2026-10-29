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

#define POLL_LIMIT 2000000u

comparison compare_filter(const filter_config *config)
{
    comparison result = { 0u, 0u, 0u, 0u, ACCEL_OK };

    uint32_t start = read_cycle_counter();
    software_filter(IMG_IN, IMG_SW, config);
    result.software_cycles = read_cycle_counter() - start;

    accel_timing timing = { 0u, 0u };
    result.status = accel_run(config, POLL_LIMIT, &timing);
    result.hardware_cycles = timing.hardware_cycles;
    result.path_cycles     = timing.path_cycles;

    if (result.status == ACCEL_OK) {
        result.mismatches = count_mismatches(IMG_SW, IMG_HW, G18_IMG_PIXELS);
    } else {
        result.mismatches = G18_IMG_PIXELS;     /* no valid hardware result */
    }
    return result;
}

rgb_comparison compare_filter_rgb(const filter_config *config)
{
    rgb_comparison result = {{0u, 0u, 0u, 0u, ACCEL_OK}, 0u};
    uint32_t start = read_cycle_counter();
    software_filter_rgb(IMG_IN, IMG_SW, config);
    result.timing.software_cycles = read_cycle_counter() - start;
    accel_timing timing = {0u, 0u};
    result.timing.status = accel_run_format(config, G18_FORMAT_RGB, POLL_LIMIT, &timing);
    result.timing.hardware_cycles = timing.hardware_cycles;
    result.timing.path_cycles = timing.path_cycles;
    if (result.timing.status == ACCEL_OK) {
        result.channel_mismatches = count_mismatches(IMG_SW, IMG_HW, G18_RGB_BYTES);
        for (uint32_t i=0; i<G18_IMG_PIXELS; i++) {
            if (IMG_SW[i] != IMG_HW[i] ||
                IMG_SW[i+G18_IMG_PIXELS] != IMG_HW[i+G18_IMG_PIXELS] ||
                IMG_SW[i+2u*G18_IMG_PIXELS] != IMG_HW[i+2u*G18_IMG_PIXELS])
                result.timing.mismatches++;
        }
    } else {
        result.timing.mismatches = G18_IMG_PIXELS;
        result.channel_mismatches = G18_RGB_BYTES;
    }
    return result;
}
