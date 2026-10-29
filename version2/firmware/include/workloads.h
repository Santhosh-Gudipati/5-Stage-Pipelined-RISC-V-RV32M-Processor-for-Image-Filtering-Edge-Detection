/* workloads.h - the five C workloads.             Owner: Tadi Lakshmi Sai Srinivas */
#ifndef WORKLOADS_H
#define WORKLOADS_H

#include <stdint.h>

typedef struct {
    uint32_t mode;           /* G18_MODE_* */
    uint32_t shift;          /* 0..31 (sharpen, custom) */
    uint32_t threshold;      /* 0..65535 (Sobel) */
    int8_t   coeff[9];       /* custom kernel, row-major */
} filter_config;

int32_t  dot_product(const int32_t *a, const int32_t *b, uint32_t length);
int32_t  image_mean(const volatile uint8_t *image, uint32_t pixels, int32_t divisor);
void     software_filter(const volatile uint8_t *input, volatile uint8_t *output,
                         const filter_config *config);
void     software_filter_rgb(const volatile uint8_t *input, volatile uint8_t *output,
                             const filter_config *config);
uint32_t count_mismatches(const volatile uint8_t *a, const volatile uint8_t *b,
                          uint32_t pixels);

#endif
