#!/usr/bin/env python3
"""
frame_reference.py - independent expected results for Gowtham's tests
Group 18                                     Owner: Thotakura Gowtham Vijay Kasyap

Writes into sim/vectors/:
  neighbor_vectors.txt   every (row, col, tap) -> address, border flag
  img_<name>.hex         test input images (one 32-bit little-endian word per line)
  exp_<name>.hex         expected output images for the datapath MODEL
  frame_timing.txt       expected busy cycles of one frame

The expected output uses the verification model's checksum
(1*p0 + ... + 9*p8 mod 256) for interior pixels and a plain copy for
border pixels (contract 5.1). Nothing here is taken from the Verilog.
"""
import random
from pathlib import Path

VECTORS = Path(__file__).resolve().parents[1] / "sim" / "vectors"
SIZE = 64

# Offsets (row, column) of taps 0..8, row-major.
TAP_OFFSETS = [(dr, dc) for dr in (-1, 0, 1) for dc in (-1, 0, 1)]

# Documented schedule of the controller (cycles per pixel).
CYCLES_INTERIOR = 12
CYCLES_BORDER = 2


def is_border(row, col):
    return row in (0, SIZE - 1) or col in (0, SIZE - 1)


def model_checksum(window):
    return sum((k + 1) * p for k, p in enumerate(window)) % 256


def expected_frame(image):
    out = []
    for row in range(SIZE):
        for col in range(SIZE):
            if is_border(row, col):
                out.append(image[row * SIZE + col])
            else:
                window = [image[(row + dr) * SIZE + (col + dc)] for dr, dc in TAP_OFFSETS]
                out.append(model_checksum(window))
    return out


def expected_busy_cycles():
    border = sum(1 for r in range(SIZE) for c in range(SIZE) if is_border(r, c))
    interior = SIZE * SIZE - border
    return interior * CYCLES_INTERIOR + border * CYCLES_BORDER


def write_words(path, pixels):
    words = [pixels[i] | pixels[i + 1] << 8 | pixels[i + 2] << 16 | pixels[i + 3] << 24
             for i in range(0, len(pixels), 4)]
    path.write_text("".join(f"{w:08x}\n" for w in words))


def main():
    VECTORS.mkdir(parents=True, exist_ok=True)

    # Neighbour addresses for every pixel and tap (36,864 lines).
    lines = []
    for row in range(SIZE):
        for col in range(SIZE):
            for tap, (dr, dc) in enumerate(TAP_OFFSETS):
                r, c = (row + dr) % SIZE, (col + dc) % SIZE   # 6-bit wrap for borders
                lines.append(f"{row} {col} {tap} {r * SIZE + c} {int(is_border(row, col))}")
    (VECTORS / "neighbor_vectors.txt").write_text("\n".join(lines) + "\n")

    rng = random.Random(4096)
    images = {
        "random": [rng.randrange(256) for _ in range(SIZE * SIZE)],
        "gradient": [(r * 4 + c * 3) % 256 for r in range(SIZE) for c in range(SIZE)],
        "constant": [173] * (SIZE * SIZE),
        "index": [(i * 37 + (i >> 6)) % 256 for i in range(SIZE * SIZE)],
    }
    for name, image in images.items():
        write_words(VECTORS / f"img_{name}.hex", image)
        write_words(VECTORS / f"exp_{name}.hex", expected_frame(image))

    (VECTORS / "frame_timing.txt").write_text(f"{expected_busy_cycles()}\n")
    print(f"Generated vectors: {len(lines)} neighbour cases, {len(images)} images, "
          f"{expected_busy_cycles()} busy cycles per frame")


if __name__ == "__main__":
    main()
