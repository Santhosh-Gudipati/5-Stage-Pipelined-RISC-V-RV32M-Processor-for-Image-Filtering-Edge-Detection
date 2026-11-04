/* native_platform.h - state of the native test mock (see native_platform.c). */
#ifndef NATIVE_PLATFORM_H
#define NATIVE_PLATFORM_H

#include <stdint.h>
#include "g18_contract.h"

typedef struct {
    uint32_t reads, writes, status_reads, cycle_step;
    int reject_configuration;
    /* accelerator model */
    int      busy;
    int      done;
    int      error;
    int      never_finish;
    uint32_t busy_polls;
    uint32_t status_polls;
    uint32_t starts;
    uint32_t start_while_busy;
    uint32_t config_writes;
    uint32_t config_at_start;
    uint32_t mode;
    uint32_t shift;
    uint32_t threshold;
    uint32_t coeff_raw[9];
    uint32_t reported_cycles;
    const uint8_t *hw_result;          /* used when hw_by_mode[mode] is NULL */
    const uint8_t *hw_by_mode[4];
    /* UART model */
    uint8_t  uart_in[G18_IMG_PIXELS + 128];
    uint32_t uart_in_len;
    uint32_t uart_in_pos;
    uint8_t  uart_out[4 * G18_IMG_PIXELS + 256];
    uint32_t uart_out_len;
    uint32_t uart_ctrl_writes;
    /* counters and scratch */
    uint32_t cycle_counter;
    uint32_t scratch[16];
} mock_state;

extern mock_state mock;

void mock_reset(void);

#endif
