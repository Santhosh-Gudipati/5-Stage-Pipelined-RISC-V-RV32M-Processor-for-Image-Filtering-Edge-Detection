/* ============================================================================
 * uart.c - polling UART driver                Owner: Tadi Lakshmi Sai Srinivas
 * STATUS is polled before TXDATA/RXDATA so the bus never waits for long.
 * All multi-byte values are sent little-endian (contract section 8).
 * ========================================================================== */
#include "platform.h"
#include "uart.h"

void uart_write_byte(uint8_t value)
{
    while ((MMIO_READ(G18_UART_BASE + G18_UART_STATUS) & G18_UART_TX_READY) == 0u) {
        /* wait for the transmitter */
    }
    MMIO_WRITE(G18_UART_BASE + G18_UART_TXDATA, value);
}

uint8_t uart_read_byte(void)
{
    while ((MMIO_READ(G18_UART_BASE + G18_UART_STATUS) & G18_UART_RX_AVAIL) == 0u) {
        /* wait for a byte from the laptop */
    }
    return (uint8_t)MMIO_READ(G18_UART_BASE + G18_UART_RXDATA);
}

void uart_write_tag(const char tag[4])
{
    for (uint32_t i = 0; i < 4u; i++) {
        uart_write_byte((uint8_t)tag[i]);
    }
}

void uart_write_u32(uint32_t value)
{
    for (uint32_t i = 0; i < 4u; i++) {
        uart_write_byte((uint8_t)(value >> (8u * i)));
    }
}

uint16_t uart_read_u16(void)
{
    uint16_t low  = uart_read_byte();
    uint16_t high = uart_read_byte();
    return (uint16_t)(low | (uint16_t)(high << 8));
}
