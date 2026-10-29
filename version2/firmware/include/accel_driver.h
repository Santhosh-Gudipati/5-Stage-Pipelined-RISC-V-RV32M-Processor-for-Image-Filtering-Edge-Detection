/* accel_driver.h - image accelerator driver.     Owner: Tadi Lakshmi Sai Srinivas */
#ifndef ACCEL_DRIVER_H
#define ACCEL_DRIVER_H

#include <stdint.h>
#include "workloads.h"

/* Return codes */
#define ACCEL_OK          0
#define ACCEL_ERR_BUSY    1     /* accelerator already running */
#define ACCEL_ERR_CONFIG  2     /* the register bank flagged an error */
#define ACCEL_ERR_TIMEOUT 3     /* DONE never came */

typedef struct {
    uint32_t hardware_cycles;   /* CYCLES register (busy time) */
    uint32_t path_cycles;       /* configure + START + polling, CYCLE counter */
} accel_timing;

int accel_configure(const filter_config *config);
int accel_run(const filter_config *config, uint32_t poll_limit, accel_timing *timing);
int accel_run_format(const filter_config *config, uint32_t format,
                     uint32_t poll_limit, accel_timing *timing);

#endif
