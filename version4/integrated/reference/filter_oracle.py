#!/usr/bin/env python3
"""
filter_oracle.py - independent mathematical model of the filter datapath
Group 18                                           Owner: Themballi Abhishek

Written directly from contract section 5.4, using ordinary Python integers
(which never overflow), so it does not share any code or structure with
the Verilog.

    window_result(mode, shift, threshold, coeffs, pixels)
        -> (output_pixel, sum_x, sum_y)

    filter_frame(image, mode, shift, threshold, coeffs)
        -> full image (border copied); explicit production dimensions 256x256
           preserve the legacy 64x64 defaults for retained unit fixtures
"""

GAUSSIAN = ((1, 2, 1),
            (2, 4, 2),
            (1, 2, 1))
SHARPEN = ((0, -1, 0),
           (-1, 5, -1),
           (0, -1, 0))
SOBEL_X = ((-1, 0, 1),
           (-2, 0, 2),
           (-1, 0, 1))
SOBEL_Y = ((-1, -2, -1),
           (0, 0, 0),
           (1, 2, 1))

MODE_GAUSSIAN, MODE_SHARPEN, MODE_SOBEL, MODE_CUSTOM = range(4)


def as_matrix(coeffs):
    """Nine row-major coefficients -> 3x3 tuple."""
    return tuple(tuple(coeffs[row * 3 + col] for col in range(3)) for row in range(3))


def convolve(window, kernel):
    """Sum of window[r][c] * kernel[r][c] (exact integer)."""
    return sum(window[r][c] * kernel[r][c] for r in range(3) for c in range(3))


def clamp_byte(value):
    if value < 0:
        return 0
    if value > 255:
        return 255
    return value


def arithmetic_shift_right(value, amount):
    """Sign-keeping shift: floor(value / 2**amount), as for a signed number."""
    return value // (2 ** amount)


def window_result(mode, shift, threshold, coeffs, pixels):
    """Expected (pixel, sum_x, sum_y) for one 3x3 window of nine pixels."""
    assert len(pixels) == 9 and all(0 <= p <= 255 for p in pixels)
    assert len(coeffs) == 9 and all(-128 <= k <= 127 for k in coeffs)
    assert 0 <= shift <= 31 and 0 <= threshold <= 65535

    window = as_matrix(pixels)

    if mode == MODE_SOBEL:
        gx = convolve(window, SOBEL_X)
        gy = convolve(window, SOBEL_Y)
        edge = abs(gx) + abs(gy) >= threshold
        return (255 if edge else 0), gx, gy

    if mode == MODE_GAUSSIAN:
        kernel, amount = GAUSSIAN, 4
    elif mode == MODE_SHARPEN:
        kernel, amount = SHARPEN, shift
    else:
        kernel, amount = as_matrix(coeffs), shift

    total = convolve(window, kernel)
    return clamp_byte(arithmetic_shift_right(total, amount)), total, 0


def postprocess(mode, shift, threshold, sum_x, sum_y):
    """Expected output pixel for given finished sums (contract 5.4)."""
    if mode == MODE_SOBEL:
        return 255 if abs(sum_x) + abs(sum_y) >= threshold else 0
    amount = 4 if mode == MODE_GAUSSIAN else shift
    return clamp_byte(arithmetic_shift_right(sum_x, amount))


def filter_frame(image, mode, shift=0, threshold=128, coeffs=None, width=64, height=64):
    """Whole image; dimensions are explicit, border pixels copied unchanged."""
    coeffs = coeffs or [1, 2, 1, 2, 4, 2, 1, 2, 1]
    assert len(image) == width * height
    out = list(image)
    for row in range(1, height - 1):
        for col in range(1, width - 1):
            pixels = [image[(row + dr) * width + (col + dc)]
                      for dr in (-1, 0, 1) for dc in (-1, 0, 1)]
            out[row * width + col] = window_result(mode, shift, threshold, coeffs, pixels)[0]
    return bytes(out)


if __name__ == "__main__":
    # Small self-check of the oracle against hand-calculated values.
    flat = [100] * 9
    assert window_result(MODE_GAUSSIAN, 0, 0, [0] * 9, flat) == (100, 1600, 0)
    assert window_result(MODE_SHARPEN, 0, 0, [0] * 9, flat) == (100, 100, 0)
    edge = [0, 0, 255, 0, 0, 255, 0, 0, 255]
    assert window_result(MODE_SOBEL, 0, 1020, [0] * 9, edge) == (255, 1020, 0)
    assert window_result(MODE_SOBEL, 0, 1021, [0] * 9, edge) == (0, 1020, 0)
    assert window_result(MODE_CUSTOM, 0, 0, [-128] * 9, [255] * 9) == (0, -293760, 0)
    assert window_result(MODE_CUSTOM, 3, 0, [0, 0, 0, 0, -1, 0, 0, 0, 0], [1] * 9) == (0, -1, 0)
    assert arithmetic_shift_right(-1, 31) == -1
    print("PASS oracle_selfcheck: hand-calculated windows agree")
