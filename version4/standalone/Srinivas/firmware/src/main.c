/* ============================================================================
 * main.c - Group 18 firmware entry point       Owner: Tadi Lakshmi Sai Srinivas
 *   1. start-up checks (five workloads + RV32M self-check)
 *   2. set "firmware ready" (LED 2) and send "OK18"
 *   3. serve laptop commands forever
 * ========================================================================== */
#include "platform.h"
#include "uart.h"
#include "m_check.h"
#include "protocol.h"
#include "startup.h"

int main(void)
{
    startup_results results;

    /* Empty the receive FIFO and clear old UART error flags. */
    MMIO_WRITE(G18_UART_BASE + G18_UART_CTRL, 0x3u);

    run_startup_checks(&results, rv32m_self_check);
    protocol_set_startup(&results);

    SCRATCH_WRITE(SCRATCH_STATUS, 1u);
    uart_write_tag("OK18");

    for (;;) {
        protocol_handle_one_command();
    }
}
