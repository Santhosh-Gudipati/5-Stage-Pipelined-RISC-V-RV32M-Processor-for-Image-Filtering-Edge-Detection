/* Single-owner accelerator lifecycle. Firmware API; RTL remains Verilog. */
#ifndef ACCEL_DRIVER_H
#define ACCEL_DRIVER_H
#include <stdint.h>
#include "workloads.h"
#define ACCEL_OK          0
#define ACCEL_ERR_BUSY    1
#define ACCEL_ERR_CONFIG  2
#define ACCEL_ERR_TIMEOUT 3
#define ACCEL_IN_PROGRESS 4
#define ACCEL_ERR_STATE   5

typedef struct {
    uint32_t hardware_cycles; /* hardware BUSY duration, valid after collection */
    uint32_t path_cycles;     /* before configure -> first observed terminal idle */
    uint32_t check_cycles;    /* sum of poll entry/exit counter deltas, excludes caller work */
    uint32_t poll_count;      /* STATUS samples taken by poll (including collect's poll) */
    uint32_t wait_cycles;     /* blocking wrapper's wait span; zero for asynchronous use */
} accel_timing;

/* Single-threaded, non-reentrant bare-metal API; one global hardware owner.
 * start returns after configuration and START, never waits for a frame.
 * timeout_cycles: 0 disables, otherwise 1..0x7fffffff; measured from BEFORE
 * configuration. Poll at least once per 2^31 clocks while active. Counter
 * subtraction is wrap-safe within that bound; whole counter wraps cannot
 * be reconstructed. The cycle counter must not be reset during an operation.
 * A completed but uncollected operation still owns the accelerator.
 */
int accel_configure(const filter_config *config);
int accel_start(const filter_config *config, uint32_t timeout_cycles);
/* One STATUS sample, no loop. OK=finished, IN_PROGRESS=active; errors are
 * latched. TIMEOUT/CONFIG can be returned while hardware is still BUSY.
 * Completion observed on the deadline sample wins over a new timeout.
 */
int accel_poll(void);
/* No wait. Returns IN_PROGRESS until hardware is idle, even after timeout.
 * On terminal idle copies timing, clears sticky flags and releases ownership.
 * Returns a latched TIMEOUT/CONFIG/STATE if that operation failed. A late
 * result after timeout is not reported as success. Never unlocks active RAM.
 * NULL timing returns CONFIG and leaves ownership available for retry.
 */
int accel_collect(accel_timing *timing);
/* Original function/signature and return codes retained. The second argument
 * is now elapsed clock budget, NOT a poll-count limit. On timeout/error while
 * BUSY, returns promptly but RETAINS ownership: keep polling/collecting until
 * idle, or reset the entire SoC (which also reinitializes driver state).
 */
int accel_run(const filter_config *config, uint32_t timeout_cycles, accel_timing *timing);
#endif
