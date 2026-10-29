/* ============================================================================
 * workloads.c - the five C workloads (abstract section 5)
 * Owner: Tadi Lakshmi Sai Srinivas
 *
 *   1. signed dot product                     (uses MUL)
 *   2. image mean with a runtime divisor      (uses DIV)
 *   3-5. Gaussian, sharpening and Sobel 3x3 filters (also custom kernel),
 *        with exactly the arithmetic of contract section 5.4:
 *        signed 32-bit sums, arithmetic right shift, clamp to 0..255,
 *        Sobel |Gx| + |Gy| >= threshold, border pixels copied.
 * ========================================================================== */
#include "platform.h"
#include "workloads.h"

static const int8_t GAUSSIAN_KERNEL[9] = { 1, 2, 1,  2, 4, 2,  1, 2, 1 };
static const int8_t SHARPEN_KERNEL[9]  = { 0, -1, 0, -1, 5, -1, 0, -1, 0 };
static const int8_t SOBEL_X_KERNEL[9]  = { -1, 0, 1, -2, 0, 2, -1, 0, 1 };
static const int8_t SOBEL_Y_KERNEL[9]  = { -1, -2, -1, 0, 0, 0, 1, 2, 1 };

int32_t dot_product(const int32_t *a, const int32_t *b, uint32_t length)
{
    int32_t sum = 0;
    for (uint32_t i = 0; i < length; i++) {
        sum += a[i] * b[i];
    }
    return sum;
}

int32_t image_mean(const volatile uint8_t *image, uint32_t pixels, int32_t divisor)
{
    int32_t sum = 0;
    for (uint32_t i = 0; i < pixels; i++) {
        sum += (int32_t)image[i];
    }
    return sum / divisor;        /* divisor is only known at run time -> DIV */
}

/* Arithmetic right shift written out, so it does not depend on how the
 * compiler treats ">>" of a negative number: floor(value / 2^shift). */
static int32_t shift_right_signed(int32_t value, uint32_t shift)
{
    if (value >= 0) {
        return (int32_t)((uint32_t)value >> shift);
    }
    return (int32_t)~((~(uint32_t)value) >> shift);
}

static uint8_t clamp_to_byte(int32_t value)
{
    if (value < 0) {
        return 0u;
    }
    if (value > 255) {
        return 255u;
    }
    return (uint8_t)value;
}

/* Sum of the 3x3 window around pixel `centre` times `kernel` (taps in
 * row order). Pixels are unsigned, coefficients signed, sum signed 32-bit. */
static int32_t window_sum(const volatile uint8_t *input, uint32_t centre, const int8_t *kernel)
{
    int32_t sum = 0;
    uint32_t tap = 0;

    for (int32_t dr = -1; dr <= 1; dr++) {
        for (int32_t dc = -1; dc <= 1; dc++) {
            uint32_t index = (uint32_t)((int32_t)centre + dr * (int32_t)G18_IMG_WIDTH + dc);
            sum += (int32_t)input[index] * (int32_t)kernel[tap];
            tap++;
        }
    }
    return sum;
}

void software_filter(const volatile uint8_t *input, volatile uint8_t *output,
                     const filter_config *config)
{
    const uint32_t width  = G18_IMG_WIDTH;
    const uint32_t height = G18_IMG_HEIGHT;
    const int8_t *kernel  = config->coeff;
    uint32_t shift        = config->shift;

    if (config->mode == G18_MODE_GAUSSIAN) {
        kernel = GAUSSIAN_KERNEL;
        shift  = G18_GAUSS_SHIFT;
    } else if (config->mode == G18_MODE_SHARPEN) {
        kernel = SHARPEN_KERNEL;
    }

    for (uint32_t row = 0; row < height; row++) {
        for (uint32_t col = 0; col < width; col++) {
            uint32_t index = row * width + col;
            int border = (row == 0u) || (row == height - 1u) ||
                         (col == 0u) || (col == width - 1u);

            if (border) {
                output[index] = input[index];
            } else if (config->mode == G18_MODE_SOBEL) {
                int32_t gx = window_sum(input, index, SOBEL_X_KERNEL);
                int32_t gy = window_sum(input, index, SOBEL_Y_KERNEL);
                uint32_t magnitude = (uint32_t)(gx < 0 ? -gx : gx) +
                                     (uint32_t)(gy < 0 ? -gy : gy);
                output[index] = (magnitude >= config->threshold) ? 255u : 0u;
            } else {
                int32_t sum = window_sum(input, index, kernel);
                output[index] = clamp_to_byte(shift_right_signed(sum, shift));
            }
        }
    }
}

/* RGB is planar. Non-Sobel passes reuse the exact scalar implementation.
 * Sobel's Y image is computed on the CPU into 4 KiB of ordinary DMEM.
 * The RTL computes its own Y image independently in a separate 4 KiB RAM. */
void software_filter_rgb(const volatile uint8_t *input, volatile uint8_t *output,
                         const filter_config *config)
{
    if (config->mode != G18_MODE_SOBEL) {
        for (uint32_t channel=0; channel<3u; channel++)
            software_filter(input+channel*G18_IMG_PIXELS,
                            output+channel*G18_IMG_PIXELS, config);
        return;
    }
    static uint8_t luminance[G18_IMG_PIXELS];
    for (uint32_t i=0; i<G18_IMG_PIXELS; i++) {
        uint32_t y = 77u*input[i] + 150u*input[i+G18_IMG_PIXELS] +
                     29u*input[i+2u*G18_IMG_PIXELS] + 128u;
        luminance[i] = (uint8_t)(y >> 8);
    }
    software_filter(luminance, output, config);
    for (uint32_t i=0; i<G18_IMG_PIXELS; i++) {
        uint32_t row=i/64u, col=i%64u;
        if (row==0u || row==63u || col==0u || col==63u) {
            for (uint32_t channel=0; channel<3u; channel++)
                output[channel*G18_IMG_PIXELS+i]=input[channel*G18_IMG_PIXELS+i];
        } else {
            output[G18_IMG_PIXELS+i]=output[i];
            output[2u*G18_IMG_PIXELS+i]=output[i];
        }
    }
}

uint32_t count_mismatches(const volatile uint8_t *a, const volatile uint8_t *b, uint32_t pixels)
{
    uint32_t differences = 0;
    for (uint32_t i = 0; i < pixels; i++) {
        if (a[i] != b[i]) {
            differences++;
        }
    }
    return differences;
}
