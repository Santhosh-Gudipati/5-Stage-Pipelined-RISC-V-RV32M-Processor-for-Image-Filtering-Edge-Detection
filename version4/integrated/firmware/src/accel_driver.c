/* Nonblocking single-owner driver. No IRQ, DMA, CSR or ISA changes.
 * Input/HW image RAM must not be touched while hardware is busy. Independent
 * DMEM work is allowed between polls. Timing includes configuration and the
 * delay until software notices completion, so sparse polls increase path time.
 * Timeout never aborts the accelerator. Collection alone releases ownership.
 */
#include "platform.h"
#include "accel_driver.h"

static uint32_t owned, finished, started, budget;
static int outcome;
static accel_timing elapsed;

static int valid_config(const filter_config *config)
{
    return config != 0 && config->mode <= 3u && config->shift <= 31u &&
           config->threshold <= 65535u;
}

int accel_configure(const filter_config *config)
{
    if (owned) return ACCEL_ERR_BUSY;
    if (!valid_config(config)) return ACCEL_ERR_CONFIG;
    if (ACC_READ(G18_ACC_STATUS) & G18_STATUS_BUSY) return ACCEL_ERR_BUSY;
    ACC_WRITE(G18_ACC_CTRL, G18_CTRL_CLEAR_DONE | G18_CTRL_CLEAR_ERROR);
    ACC_WRITE(G18_ACC_MODE, config->mode);
    ACC_WRITE(G18_ACC_SHIFT, config->shift);
    ACC_WRITE(G18_ACC_THRESHOLD, config->threshold);
    if (config->mode == G18_MODE_CUSTOM) {
        for (uint32_t k = 0; k < 9u; k++)
            ACC_WRITE(G18_ACC_COEFF0 + 4u*k, (uint32_t)(int32_t)config->coeff[k]);
    }
    return (ACC_READ(G18_ACC_STATUS) & G18_STATUS_ERROR) ? ACCEL_ERR_CONFIG : ACCEL_OK;
}

int accel_start(const filter_config *config, uint32_t timeout_cycles)
{
    if (owned) return ACCEL_ERR_BUSY;
    if (timeout_cycles > 0x7fffffffu || !valid_config(config)) return ACCEL_ERR_CONFIG;
    uint32_t begin = read_cycle_counter();
    int result = accel_configure(config);
    if (result != ACCEL_OK) return result;
    started = begin;
    budget = timeout_cycles;
    finished = 0;
    outcome = ACCEL_OK;
    elapsed.hardware_cycles = 0;
    elapsed.path_cycles = 0;
    elapsed.check_cycles = 0;
    elapsed.poll_count = 0;
    elapsed.wait_cycles = 0;
    owned = 1;
    ACC_WRITE(G18_ACC_CTRL, G18_CTRL_START);
    return ACCEL_OK;
}

int accel_poll(void)
{
    if (!owned) return ACCEL_ERR_STATE;
    if (finished) return outcome;
    uint32_t enter = read_cycle_counter();
    uint32_t status = ACC_READ(G18_ACC_STATUS);
    uint32_t now = read_cycle_counter();
    elapsed.check_cycles += now - enter;
    elapsed.poll_count++;
    /* Hardware errors take precedence over timeout; neither cancels a frame. */
    if (status & G18_STATUS_ERROR) outcome = ACCEL_ERR_CONFIG;
    if ((status & G18_STATUS_BUSY) == 0u) {
        finished = 1;
        elapsed.path_cycles = now - started;
        elapsed.hardware_cycles = ACC_READ(G18_ACC_CYCLES);
        if ((status & (G18_STATUS_DONE | G18_STATUS_ERROR)) == 0u)
            outcome = ACCEL_ERR_STATE; /* reset or lost operation */
        return outcome;
    }
    if (outcome == ACCEL_OK && budget != 0u && now - started >= budget)
        outcome = ACCEL_ERR_TIMEOUT;
    return outcome == ACCEL_OK ? ACCEL_IN_PROGRESS : outcome;
}

int accel_collect(accel_timing *timing)
{
    if (timing == 0) return ACCEL_ERR_CONFIG;
    if (!owned) return ACCEL_ERR_STATE;
    (void)accel_poll();
    if (!finished) return ACCEL_IN_PROGRESS;
    *timing = elapsed;
    int result = outcome;
    ACC_WRITE(G18_ACC_CTRL, G18_CTRL_CLEAR_DONE | G18_CTRL_CLEAR_ERROR);
    owned = 0;
    return result;
}

int accel_run(const filter_config *config, uint32_t timeout_cycles, accel_timing *timing)
{
    if (timing == 0) return ACCEL_ERR_CONFIG;
    int result = accel_start(config, timeout_cycles);
    if (result != ACCEL_OK) return result;
    uint32_t wait_begin = read_cycle_counter();
    do { result = accel_poll(); } while (result == ACCEL_IN_PROGRESS);
    elapsed.wait_cycles = read_cycle_counter() - wait_begin;
    if (!finished) return result; /* caller must later collect; do not abandon owner */
    return accel_collect(timing);
}
