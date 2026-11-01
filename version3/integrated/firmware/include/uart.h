/* uart.h - polling UART driver (contract section 7). Owner: Tadi Lakshmi Sai Srinivas */
#ifndef UART_H
#define UART_H

#include <stdint.h>

void     uart_write_byte(uint8_t value);
uint8_t  uart_read_byte(void);
void     uart_write_tag(const char tag[4]);
void     uart_write_u32(uint32_t value);
uint16_t uart_read_u16(void);

#endif
