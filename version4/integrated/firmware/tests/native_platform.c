/* ============================================================================
 * native_platform.c          *** NATIVE TEST MOCK - not used on the FPGA ***
 * Owner: Tadi Lakshmi Sai Srinivas
 *
 * Replaces the hardware for laptop tests (built with -DG18_NATIVE):
 *   - three 64 KiB image buffers,
 *   - a simple accelerator model: remembers the register writes; START makes
 *     it busy for a few STATUS polls; then the "hardware" output is copied
 *     from mock_hw_result (set by the test from the Python reference), so
 *     the driver and comparison code can be checked,
 *   - UART with an input queue and an output buffer,
 *   - a cycle counter that advances on every read,
 *   - scratch registers.
 * Any access to an address the firmware should not use stops the test.
 * ========================================================================== */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "platform.h"
#include "native_platform.h"

static uint8_t buffer_in[G18_IMG_PIXELS];
static uint8_t buffer_hw[G18_IMG_PIXELS];
static uint8_t buffer_sw[G18_IMG_PIXELS];

mock_state mock;

void mock_reset(void)
{
    memset(&mock, 0, sizeof(mock));
    memset(buffer_hw, 0, sizeof(buffer_hw));
    memset(buffer_sw, 0, sizeof(buffer_sw));
    mock.busy_polls = 3;
    mock.cycle_step = 7;
}

volatile uint8_t *native_image(uint32_t base)
{
    if (base == G18_IMG_IN_BASE) return buffer_in;
    if (base == G18_IMG_HW_BASE) return buffer_hw;
    if (base == G18_IMG_SW_BASE) return buffer_sw;
    fprintf(stderr, "FAIL native_tests: unknown image base %08x\n", base);
    exit(1);
}

static void bad_access(const char *what, uint32_t address)
{
    fprintf(stderr, "FAIL native_tests: unexpected %s at %08x\n", what, address);
    exit(1);
}

/* ---- accelerator model --------------------------------------------------- */
static uint32_t accel_read(uint32_t offset)
{
    switch (offset) {
        case G18_ACC_STATUS:
            mock.status_reads++;
            if (mock.busy) {
                mock.status_polls++;
                if (mock.never_finish == 0 && mock.status_polls >= mock.busy_polls) {
                    mock.busy = 0;
                    mock.done = 1;
                    const uint8_t *result = mock.hw_by_mode[mock.mode & 3u];
                    if (result == NULL) {
                        result = mock.hw_result;
                    }
                    if (result != NULL) {
                        memcpy(buffer_hw, result, G18_IMG_PIXELS);
                    }
                }
                return G18_STATUS_BUSY | (mock.error ? G18_STATUS_ERROR : 0u);
            }
            return (mock.done ? G18_STATUS_DONE : 0u) | (mock.error ? G18_STATUS_ERROR : 0u);
        case G18_ACC_CYCLES:
            return mock.reported_cycles;
        case G18_ACC_MODE:
            return mock.mode;
        default:
            bad_access("accelerator read", G18_ACCEL_BASE + offset);
            return 0;
    }
}

static void accel_write(uint32_t offset, uint32_t value)
{
    if (offset == G18_ACC_CTRL) {
        if (value & G18_CTRL_CLEAR_DONE)  mock.done  = 0;
        if (value & G18_CTRL_CLEAR_ERROR) mock.error = 0;
        if (value & G18_CTRL_START) {
            if (mock.busy) {
                mock.error = 1;
                mock.start_while_busy++;
            } else {
                mock.busy = 1;
                mock.done = 0;
                mock.starts++;
                mock.status_polls = 0;
                mock.config_at_start = mock.config_writes;
            }
        }
        return;
    }
    if (mock.busy) {
        mock.error = 1;                      /* configuration is locked */
        return;
    }
    mock.config_writes++;
    if (mock.reject_configuration) { mock.error = 1; return; }
    if (offset == G18_ACC_MODE) {
        if (value > 3u) mock.error = 1; else mock.mode = value;
    } else if (offset == G18_ACC_SHIFT) {
        if (value > 31u) mock.error = 1; else mock.shift = value;
    } else if (offset == G18_ACC_THRESHOLD) {
        if (value > 65535u) mock.error = 1; else mock.threshold = value;
    } else if (offset >= G18_ACC_COEFF0 && offset <= G18_ACC_COEFF0 + 32u && (offset & 3u) == 0u) {
        mock.coeff_raw[(offset - G18_ACC_COEFF0) / 4u] = value;
    } else {
        bad_access("accelerator write", G18_ACCEL_BASE + offset);
    }
}

/* ---- MMIO dispatch ----------------------------------------------------------- */
uint32_t native_mmio_read(uint32_t address)
{
    mock.reads++;
    if (address >= G18_ACCEL_BASE && address < G18_ACCEL_BASE + 0x100u) {
        return accel_read(address - G18_ACCEL_BASE);
    }
    if (address == G18_UART_BASE + G18_UART_STATUS) {
        uint32_t status = G18_UART_TX_READY;
        if (mock.uart_in_pos < mock.uart_in_len) status |= G18_UART_RX_AVAIL;
        return status;
    }
    if (address == G18_UART_BASE + G18_UART_RXDATA) {
        if (mock.uart_in_pos >= mock.uart_in_len) {
            fprintf(stderr, "FAIL native_tests: RXDATA read with an empty FIFO (would wait forever)\n");
            exit(1);
        }
        return mock.uart_in[mock.uart_in_pos++];
    }
    if (address == G18_COUNTER_BASE + G18_CNT_CYCLE) {
        mock.cycle_counter += mock.cycle_step;
        return mock.cycle_counter;
    }
    bad_access("read", address);
    return 0;
}

void native_mmio_write(uint32_t address, uint32_t value)
{
    mock.writes++;
    if (address >= G18_ACCEL_BASE && address < G18_ACCEL_BASE + 0x100u) {
        accel_write(address - G18_ACCEL_BASE, value);
    } else if (address == G18_UART_BASE + G18_UART_TXDATA) {
        if (mock.uart_out_len >= sizeof(mock.uart_out)) {
            bad_access("UART output overflow", address);
        }
        mock.uart_out[mock.uart_out_len++] = (uint8_t)value;
    } else if (address == G18_UART_BASE + G18_UART_CTRL) {
        mock.uart_ctrl_writes++;
    } else if (address >= G18_SCRATCH_BASE && address < G18_SCRATCH_BASE + 64u) {
        mock.scratch[(address - G18_SCRATCH_BASE) / 4u] = value;
    } else {
        bad_access("write", address);
    }
}
