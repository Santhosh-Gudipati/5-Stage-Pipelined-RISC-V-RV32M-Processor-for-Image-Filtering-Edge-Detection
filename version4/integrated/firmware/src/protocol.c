/* ============================================================================
 * protocol.c - binary request/response protocol with the laptop
 * (contract section 8).                      Owner: Tadi Lakshmi Sai Srinivas
 *
 *   'P'                        -> "P18!"
 *   'T'                        -> "TST1" + 6 x u32
 *   'U' + 65536 bytes           -> "UOK!"  (stored in IMG_IN)
 *   'F' + 9 signed bytes       -> "FOK!"
 *   'R' + mode shift thr(u16)  -> "RES1" + 7 x u32 + 65536 SW + 65536 HW bytes
 *   other                      -> "ERR1" + u32 2
 *   'R' with mode > 3 or shift > 31 -> "ERR1" + u32 1
 * ========================================================================== */
#include "platform.h"
#include "uart.h"
#include "measure.h"
#include "protocol.h"

static const int8_t DEFAULT_KERNEL[9] = { 1, 2, 1, 2, 4, 2, 1, 2, 1 };

static startup_results saved_startup;
static int8_t custom_coefficients[9];      /* .bss; set below */

void protocol_set_startup(const startup_results *results)
{
    saved_startup = *results;
    for (uint32_t k = 0; k < 9u; k++) {
        custom_coefficients[k] = DEFAULT_KERNEL[k];
    }
}

static void send_error(uint32_t code)
{
    uart_write_tag("ERR1");
    uart_write_u32(code);
}

static void command_tests(void)
{
    uart_write_tag("TST1");
    uart_write_u32(saved_startup.dot_product);
    uart_write_u32(saved_startup.image_mean);
    uart_write_u32(saved_startup.m_error_mask);
    for (uint32_t i = 0; i < 3u; i++) {
        uart_write_u32(saved_startup.mismatches[i]);
    }
}

static void command_upload(void)
{
    volatile uint8_t *input = IMG_IN;
    for (uint32_t i = 0; i < G18_IMG_PIXELS; i++) {
        input[i] = uart_read_byte();
    }
    uart_write_tag("UOK!");
}

static void command_coefficients(void)
{
    for (uint32_t k = 0; k < 9u; k++) {
        custom_coefficients[k] = (int8_t)uart_read_byte();   /* two's complement */
    }
    uart_write_tag("FOK!");
}

static void command_run(void)
{
    uint32_t mode      = uart_read_byte();
    uint32_t shift     = uart_read_byte();
    uint32_t threshold = uart_read_u16();

    if (mode > 3u || shift > 31u) {
        send_error(G18_ERR_BAD_CONFIG);
        return;
    }

    filter_config config;
    config.mode      = mode;
    config.shift     = shift;
    config.threshold = threshold;
    for (uint32_t k = 0; k < 9u; k++) {
        config.coeff[k] = custom_coefficients[k];
    }

    comparison result = compare_filter(&config);

    uart_write_tag("RES1");
    uart_write_u32(mode);
    uart_write_u32(threshold);
    uart_write_u32(shift);
    uart_write_u32(result.software_cycles);
    uart_write_u32(result.hardware_cycles);
    uart_write_u32(result.path_cycles);
    uart_write_u32(result.mismatches);

    const volatile uint8_t *software = IMG_SW;
    const volatile uint8_t *hardware = IMG_HW;
    for (uint32_t i = 0; i < G18_IMG_PIXELS; i++) {
        uart_write_byte(software[i]);
    }
    for (uint32_t i = 0; i < G18_IMG_PIXELS; i++) {
        uart_write_byte(hardware[i]);
    }
}

void protocol_handle_one_command(void)
{
    uint8_t command = uart_read_byte();

    switch (command) {
        case 'P': uart_write_tag("P18!");    break;
        case 'T': command_tests();           break;
        case 'U': command_upload();          break;
        case 'F': command_coefficients();    break;
        case 'R': command_run();             break;
        default:  send_error(G18_ERR_UNKNOWN_CMD); break;
    }
}
