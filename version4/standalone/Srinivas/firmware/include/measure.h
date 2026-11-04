/* measure.h - software/hardware comparison.       Owner: Tadi Lakshmi Sai Srinivas */
#ifndef MEASURE_H
#define MEASURE_H

#include <stdint.h>
#include "workloads.h"

typedef struct {
    uint32_t software_cycles;
    uint32_t hardware_cycles;
    uint32_t path_cycles;
    uint32_t mismatches;
    int      status;            /* ACCEL_OK or an ACCEL_ERR_* code */
} comparison;

comparison compare_filter(const filter_config *config);

#endif
