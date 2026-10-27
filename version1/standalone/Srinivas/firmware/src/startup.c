/* ============================================================================
 * startup.c - start-up self-check on the stored image (in IMG_IN after
 * configuration). Results go to the scratch registers and to the 'T' reply.
 * Owner: Tadi Lakshmi Sai Srinivas
 * ========================================================================== */
#include "platform.h"
#include "workloads.h"
#include "measure.h"
#include "startup.h"

/* Inputs are volatile so the compiler cannot pre-compute the results
 * (const: they live in read-only data, there is no .data section). */
static const volatile int32_t dot_a[8] = { 3, -7, 12, -1, 25, -30, 8, -4 };
static const volatile int32_t dot_b[8] = { -2, 5, 9, -11, 4, 7, -6, 13 };
static volatile int32_t mean_divisor;

void run_startup_checks(startup_results *results, uint32_t (*m_check)(void))
{
    int32_t a[8];
    int32_t b[8];
    for (uint32_t i = 0; i < 8u; i++) {
        a[i] = dot_a[i];
        b[i] = dot_b[i];
    }
    mean_divisor = (int32_t)G18_IMG_PIXELS;

    results->dot_product  = (uint32_t)dot_product(a, b, 8u);
    results->image_mean   = (uint32_t)image_mean(IMG_IN, G18_IMG_PIXELS, mean_divisor);
    results->m_error_mask = (m_check != 0) ? m_check() : 0u;

    for (uint32_t mode = 0; mode < 3u; mode++) {
        filter_config config = { mode, 0u, 128u, { 0, 0, 0, 0, 1, 0, 0, 0, 0 } };
        comparison c = compare_filter(&config);
        results->mismatches[mode] = c.mismatches;
    }

    SCRATCH_WRITE(SCRATCH_DOT, results->dot_product);
    SCRATCH_WRITE(SCRATCH_MEAN, results->image_mean);
    SCRATCH_WRITE(SCRATCH_M_ERRORS, results->m_error_mask);
    SCRATCH_WRITE(SCRATCH_MISMATCH_G, results->mismatches[0]);
    SCRATCH_WRITE(SCRATCH_MISMATCH_S, results->mismatches[1]);
    SCRATCH_WRITE(SCRATCH_MISMATCH_E, results->mismatches[2]);
}
