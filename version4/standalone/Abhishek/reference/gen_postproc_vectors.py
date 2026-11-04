#!/usr/bin/env python3
"""
gen_postproc_vectors.py - vectors for tb_filter_postproc
Group 18                                           Owner: Themballi Abhishek

Writes sim/vectors/postproc_vectors.txt, one case per line:
    mode shift threshold sum_x sum_y expected_pixel
Sums cover the whole reachable range (|S| <= 293,760, |G| <= 1020) plus
exact saturation and threshold boundaries. Expected values: filter_oracle.
"""
import random
from pathlib import Path

from filter_oracle import postprocess

OUT = Path(__file__).resolve().parents[1] / "sim" / "vectors" / "postproc_vectors.txt"
LIMIT = 9 * 255 * 128


def main():
    rng = random.Random(5150)
    cases = []

    for mode in (0, 1, 3):
        for shift in range(32):
            amount = 4 if mode == 0 else shift
            # Values right at the clamp edges after shifting.
            for base in (0, 255, 256):
                for delta in (-1, 0, 1):
                    value = base * (2 ** amount) + delta
                    if -LIMIT <= value <= LIMIT:
                        cases.append((mode, shift, 0, value, 0))
            for value in (-1, -2, LIMIT, -LIMIT, 2 ** amount - 1, -(2 ** amount)):
                if -LIMIT <= value <= LIMIT:
                    cases.append((mode, shift, 0, value, 0))
        for _ in range(1500):
            cases.append((mode, rng.randrange(32), 0, rng.randint(-LIMIT, LIMIT), 0))

    for _ in range(1500):
        gx = rng.randint(-1020, 1020)
        gy = rng.randint(-1020, 1020)
        magnitude = abs(gx) + abs(gy)
        for threshold in (magnitude - 1, magnitude, magnitude + 1, 0, 65535,
                          rng.randrange(65536)):
            if 0 <= threshold <= 65535:
                cases.append((2, rng.randrange(32), threshold, gx, gy))

    lines = [f"{m} {s} {t} {x} {y} {postprocess(m, s, t, x, y)}" for m, s, t, x, y in cases]
    OUT.write_text("\n".join(lines) + "\n")
    print(f"Generated {OUT.name}: {len(cases)} cases")


if __name__ == "__main__":
    main()
