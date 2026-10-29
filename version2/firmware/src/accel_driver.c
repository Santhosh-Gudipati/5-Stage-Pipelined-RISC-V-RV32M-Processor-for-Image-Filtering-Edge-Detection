/* ============================================================================
 * accel_driver.c - image accelerator driver   Owner: Tadi Lakshmi Sai Srinivas
 *
 * Sequence (contract section 4):
 *   1. check that the accelerator is idle and clear old DONE/ERROR
 *   2. write MODE, SHIFT, THRESHOLD and (custom mode) the nine COEFF
 *   3. read STATUS: ERROR means a value was rejected
 *   4. write START, then poll STATUS until DONE (with a poll limit)
 *   5. read CYCLES
 * ========================================================================== */
#include "platform.h"
#include "accel_driver.h"

static int configure_format(const filter_config *config, uint32_t format)
{
    if (ACC_READ(G18_ACC_STATUS) & G18_STATUS_BUSY) {
        return ACCEL_ERR_BUSY;
    }
    ACC_WRITE(G18_ACC_CTRL, G18_CTRL_CLEAR_DONE | G18_CTRL_CLEAR_ERROR);
    ACC_WRITE(G18_ACC_FORMAT, format);

    ACC_WRITE(G18_ACC_MODE, config->mode);
    ACC_WRITE(G18_ACC_SHIFT, config->shift);
    ACC_WRITE(G18_ACC_THRESHOLD, config->threshold);
    if (config->mode == G18_MODE_CUSTOM) {
        for (uint32_t k = 0; k < 9u; k++) {
            /* sign-extended 32-bit value, as the register expects */
            ACC_WRITE(G18_ACC_COEFF0 + 4u * k, (uint32_t)(int32_t)config->coeff[k]);
        }
    }

    if (ACC_READ(G18_ACC_STATUS) & G18_STATUS_ERROR) {
        return ACCEL_ERR_CONFIG;
    }
    return ACCEL_OK;
}

int accel_configure(const filter_config *config)
{
    return configure_format(config, G18_FORMAT_GRAY);
}

int accel_run(const filter_config *config, uint32_t poll_limit, accel_timing *timing)
{
    return accel_run_format(config, G18_FORMAT_GRAY, poll_limit, timing);
}

int accel_run_format(const filter_config *config, uint32_t format,
                     uint32_t poll_limit, accel_timing *timing)
{
    uint32_t start_cycle = read_cycle_counter();

    int result = configure_format(config, format);
    if (result != ACCEL_OK) {
        return result;
    }

    ACC_WRITE(G18_ACC_CTRL, G18_CTRL_START);

    uint32_t polls = 0;
    uint32_t status;
    do {
        status = ACC_READ(G18_ACC_STATUS);
        polls++;
        if (polls > poll_limit) {
            return ACCEL_ERR_TIMEOUT;
        }
    } while ((status & G18_STATUS_DONE) == 0u);

    uint32_t end_cycle = read_cycle_counter();

    if (status & G18_STATUS_ERROR) {
        return ACCEL_ERR_CONFIG;
    }
    timing->path_cycles     = end_cycle - start_cycle;     /* unsigned: wrap-safe */
    timing->hardware_cycles = ACC_READ(G18_ACC_CYCLES);
    return ACCEL_OK;
}
