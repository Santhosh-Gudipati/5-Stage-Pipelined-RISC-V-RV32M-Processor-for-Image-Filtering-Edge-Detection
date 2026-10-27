#!/usr/bin/env python3
"""
gen_datapath_vectors.py - stimulus and expected results for tb_filter_datapath
Group 18                                           Owner: Themballi Abhishek

Writes sim/vectors/datapath_vectors.txt. One window per line:

    mode shift threshold k0..k8 p0..p8 expected_pixel sum_x sum_y flags

flags (bit mask, used only for coverage counting):
    1 = result clamped low (sum below 0 after shift)
    2 = result clamped high (above 255 after shift)
    4 = Sobel magnitude exactly equal to the threshold
    8 = Sobel magnitude exactly threshold - 1
   16 = accumulation limit (|sum| = 9 x 255 x 128 or 9 x 255 x 127)
   32 = Gaussian with a non-zero SHIFT register value (must be ignored)

Every expected value comes from filter_oracle.py. Seed is fixed.
"""
import random
from pathlib import Path

from filter_oracle import (MODE_CUSTOM, MODE_GAUSSIAN, MODE_SHARPEN, MODE_SOBEL,
                           arithmetic_shift_right, window_result)

OUT = Path(__file__).resolve().parents[1] / "sim" / "vectors" / "datapath_vectors.txt"
GAUSS = [1, 2, 1, 2, 4, 2, 1, 2, 1]


def flags_for(mode, shift, threshold, coeffs, pixels):
    result, sum_x, sum_y = window_result(mode, shift, threshold, coeffs, pixels)
    flags = 0
    if mode != MODE_SOBEL:
        amount = 4 if mode == MODE_GAUSSIAN else shift
        shifted = arithmetic_shift_right(sum_x, amount)
        if shifted < 0:
            flags |= 1
        if shifted > 255:
            flags |= 2
        if abs(sum_x) in (9 * 255 * 128, 9 * 255 * 127):
            flags |= 16
        if mode == MODE_GAUSSIAN and shift != 0:
            flags |= 32
    else:
        magnitude = abs(sum_x) + abs(sum_y)
        if magnitude == threshold:
            flags |= 4
        if magnitude == threshold - 1:
            flags |= 8
    return result, sum_x, sum_y, flags


def main():
    rng = random.Random(20261019)
    cases = []

    def add(mode, shift, threshold, coeffs, pixels):
        cases.append((mode, shift, threshold, list(coeffs), list(pixels)))

    # ---- Directed: every mode on flat, extreme and step images ------------
    flat_images = [[0] * 9, [255] * 9, [1] * 9, [128] * 9]
    step_images = [[0, 0, 255] * 3,                   # vertical edge
                   [0] * 3 + [128] * 3 + [255] * 3,   # horizontal ramp
                   [255, 0, 0] * 3,
                   [0, 255, 0, 255, 0, 255, 0, 255, 0]]
    for mode in range(4):
        for image in flat_images + step_images:
            add(mode, 0, 128, GAUSS, image)

    # ---- Accumulation limits and extreme coefficients ---------------------
    add(MODE_CUSTOM, 0, 0, [-128] * 9, [255] * 9)       # most negative sum
    add(MODE_CUSTOM, 0, 0, [127] * 9, [255] * 9)        # most positive sum
    add(MODE_CUSTOM, 31, 0, [127] * 9, [255] * 9)       # largest shift
    add(MODE_CUSTOM, 31, 0, [-128] * 9, [255] * 9)      # -1 after shift -> 0
    add(MODE_CUSTOM, 0, 0, [-128, 127] * 4 + [-128], [255, 0] * 4 + [255])
    add(MODE_CUSTOM, 10, 0, [127] * 9, [255] * 9)

    # ---- Saturation boundaries for every shift -----------------------------
    centre_only = [0, 0, 0, 0, 1, 0, 0, 0, 0]
    for shift in range(32):
        for value in (255, 256, 0, 1):
            # Single non-zero pixel times a coefficient gives an exact sum.
            target = value << shift if shift < 9 else value
            pixel = min(255, target)
            add(MODE_CUSTOM, shift, 0, centre_only, [0, 0, 0, 0, pixel, 0, 0, 0, 0])
        add(MODE_CUSTOM, shift, 0, [0, 0, 0, 0, -1, 0, 0, 0, 0], [0, 0, 0, 0, 1, 0, 0, 0, 0])
        add(MODE_SHARPEN, shift, 0, GAUSS, [rng.randrange(256) for _ in range(9)])
        add(MODE_GAUSSIAN, shift, 0, GAUSS, [rng.randrange(256) for _ in range(9)])
    for pixel in (127, 128, 255):                      # 2 x 128 = 256 -> clamp to 255
        add(MODE_CUSTOM, 0, 0, [0, 0, 0, 0, 2, 0, 0, 0, 0], [0, 0, 0, 0, pixel, 0, 0, 0, 0])

    # ---- Sobel magnitude and threshold boundaries --------------------------
    for _ in range(150):
        pixels = [rng.randrange(256) for _ in range(9)]
        _, gx, gy = window_result(MODE_SOBEL, 0, 0, GAUSS, pixels)
        magnitude = abs(gx) + abs(gy)
        for threshold in (magnitude, magnitude + 1, max(0, magnitude - 1), 0, 65535):
            add(MODE_SOBEL, rng.randrange(32), threshold, GAUSS, pixels)
    strongest = [0, 0, 255, 0, 0, 255, 255, 255, 255]   # large |Gx| + |Gy|
    for threshold in (0, 1, 1020, 1530, 1531, 2040, 2041, 65535):
        add(MODE_SOBEL, 0, threshold, GAUSS, strongest)

    # ---- Streams: 150 windows that share one configuration ----------------
    # (the testbench sends these back to back, tap 0 right after tap 8)
    for mode in range(4):
        shift = 2 if mode != MODE_GAUSSIAN else 0
        coeffs = [rng.randrange(-128, 128) for _ in range(9)]
        for _ in range(150):
            add(mode, shift, 300, coeffs, [rng.randrange(256) for _ in range(9)])

    # ---- Deterministic random windows --------------------------------------
    for _ in range(3000):
        mode = rng.randrange(4)
        shift = rng.randrange(32) if rng.random() < 0.3 else rng.randrange(6)
        threshold = rng.choice([0, rng.randrange(2100), 65535])
        coeffs = [rng.randrange(-128, 128) for _ in range(9)]
        pixels = [rng.choice([0, 255, rng.randrange(256)]) for _ in range(9)]
        add(mode, shift, threshold, coeffs, pixels)

    lines = []
    for mode, shift, threshold, coeffs, pixels in cases:
        result, sum_x, sum_y, flags = flags_for(mode, shift, threshold, coeffs, pixels)
        fields = [mode, shift, threshold, *coeffs, *pixels, result, sum_x, sum_y, flags]
        lines.append(" ".join(str(f) for f in fields))

    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text("\n".join(lines) + "\n")
    print(f"Generated {OUT.name}: {len(cases)} windows")


if __name__ == "__main__":
    main()
