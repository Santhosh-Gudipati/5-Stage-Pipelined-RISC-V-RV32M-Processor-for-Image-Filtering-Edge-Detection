#!/usr/bin/env python3
"""
sw_reference.py - independent expected results for the firmware algorithms
Owner: Tadi Lakshmi Sai Srinivas

Written from contract section 5.4 with Python integers (no C code reused).
Writes firmware/tests/data/:
    cases.txt        one line per filter case: name mode shift threshold k0..k8
    <name>_in.txt    4096 input pixels (decimal, one per line)
    <name>_out.txt   4096 expected output pixels
    scalars.txt      expected dot product and image means
"""
import random
from pathlib import Path

DATA = Path(__file__).resolve().parents[1] / "firmware" / "tests" / "data"

KERNELS = {
    0: [1, 2, 1, 2, 4, 2, 1, 2, 1],
    1: [0, -1, 0, -1, 5, -1, 0, -1, 0],
}
SOBEL_X = [-1, 0, 1, -2, 0, 2, -1, 0, 1]
SOBEL_Y = [-1, -2, -1, 0, 0, 0, 1, 2, 1]


def neighbourhood(image, row, col):
    return [image[(row + dr) * 64 + col + dc] for dr in (-1, 0, 1) for dc in (-1, 0, 1)]


def expected_filter(image, mode, shift, threshold, coeffs):
    out = list(image)
    for row in range(1, 63):
        for col in range(1, 63):
            window = neighbourhood(image, row, col)
            if mode == 2:
                gx = sum(p * k for p, k in zip(window, SOBEL_X))
                gy = sum(p * k for p, k in zip(window, SOBEL_Y))
                out[row * 64 + col] = 255 if abs(gx) + abs(gy) >= threshold else 0
                continue
            kernel = KERNELS.get(mode, coeffs)
            amount = 4 if mode == 0 else shift
            value = sum(p * k for p, k in zip(window, kernel)) // (2 ** amount)  # floor
            out[row * 64 + col] = max(0, min(255, value))
    return out


def stored_image():
    """Same picture as scripts/build_firmware.py writes into IMG_IN."""
    pixels = []
    for row in range(64):
        for col in range(64):
            if 20 <= row < 44 and 18 <= col < 46:
                pixels.append(220)
            elif col >= 52:
                pixels.append(255 if (row // 2) % 2 else 10)
            else:
                pixels.append((row * 2 + col * 3) % 200)
    return pixels


def main():
    DATA.mkdir(parents=True, exist_ok=True)
    rng = random.Random(77)
    images = {
        "stored": stored_image(),
        "noise": [rng.randrange(256) for _ in range(4096)],
        "edges": [255 if (r // 8 + c // 8) % 2 else 0 for r in range(64) for c in range(64)],
    }
    cases = []
    for name, image in images.items():
        cases += [(f"{name}_gauss", name, 0, 0, 128, KERNELS[0]),
                  (f"{name}_sharp", name, 1, 0, 128, KERNELS[0]),
                  (f"{name}_sobel", name, 2, 0, 128, KERNELS[0])]
    cases += [("noise_sobel_t0", "noise", 2, 0, 0, KERNELS[0]),
              ("noise_sobel_t2040", "noise", 2, 0, 2040, KERNELS[0]),
              ("noise_custom_neg", "noise", 3, 3, 0, [-128, 127, -3, 7, -1, 0, 5, -64, 100]),
              ("noise_custom_big", "noise", 3, 0, 0, [127] * 9),
              ("noise_custom_shift31", "noise", 3, 31, 0, [-128] * 9),
              ("edges_sharp_shift2", "edges", 1, 2, 0, KERNELS[0])]

    for name, image in images.items():
        (DATA / f"{name}_in.txt").write_text("\n".join(map(str, image)) + "\n")
    lines = []
    for case_name, image_name, mode, shift, threshold, coeffs in cases:
        expected = expected_filter(images[image_name], mode, shift, threshold, coeffs)
        (DATA / f"{case_name}_out.txt").write_text("\n".join(map(str, expected)) + "\n")
        lines.append(" ".join(map(str, [case_name, image_name, mode, shift, threshold, *coeffs])))
    (DATA / "cases.txt").write_text("\n".join(lines) + "\n")

    a = [3, -7, 12, -1, 25, -30, 8, -4]
    b = [-2, 5, 9, -11, 4, 7, -6, 13]
    dot = sum(x * y for x, y in zip(a, b))
    means = []
    for divisor in (4096, 1000, 7, 1):
        total = sum(images["stored"])
        means.append(f"{divisor} {total // divisor}")
    (DATA / "scalars.txt").write_text(f"dot {dot}\n" + "\n".join(f"mean {m}" for m in means) + "\n")
    print(f"Generated firmware test data: {len(cases)} filter cases, dot={dot}")


if __name__ == "__main__":
    main()
