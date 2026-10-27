/* protocol.h - laptop protocol (contract 8).      Owner: Tadi Lakshmi Sai Srinivas */
#ifndef PROTOCOL_H
#define PROTOCOL_H

#include <stdint.h>

typedef struct {
    uint32_t dot_product;
    uint32_t image_mean;
    uint32_t m_error_mask;
    uint32_t mismatches[3];     /* Gaussian, sharpen, Sobel on the stored image */
} startup_results;

void protocol_set_startup(const startup_results *results);
void protocol_handle_one_command(void);

#endif
