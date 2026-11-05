#!/usr/bin/env python3
"""Reproduce 256x256 inputs, independent image goldens and memory lengths.

Never reads RTL or simulation output. CPU/window goldens remain unchanged.
The original stored image is enlarged by nearest-neighbor replication;
noise and edge cases exercise all address bits at the new resolution.
"""
from pathlib import Path
import random
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT / "reference"), str(ROOT / "contracts")]
import g18_contract as C
from filter_oracle import filter_frame


def write(path, values):
    path.write_text("".join(f"{int(v) & 0xffffffff:08x}\n" for v in values))


def main():
    width, height, count = C.IMG_WIDTH, C.IMG_HEIGHT, C.IMG_PIXELS
    assert (width, height, count) == (256, 256, 65536)
    golden = ROOT / "sim/golden"
    native = ROOT / "firmware/tests/data"
    seed_file = ROOT.parent / "standalone/Srinivas/firmware/tests/data/stored_in.txt"
    old = [int(x) for x in seed_file.read_text().split()]
    assert len(old) == 4096
    rng = random.Random(0x18256256)
    images = {
        "stored": [old[(r // 4) * 64 + c // 4] for r in range(height) for c in range(width)],
        "noise": [rng.randrange(256) for _ in range(count)],
        "edges": [255 if ((r >= 128) ^ (c >= 128) ^ ((r // 17 + c // 13) % 2)) else 0
                  for r in range(height) for c in range(width)],
    }
    for name, pixels in images.items():
        write(golden / f"{name}_in.mem", pixels)
        write(native / f"{name}_in.txt", pixels)
    for line in (ROOT / "sim/frame_cases.txt").read_text().splitlines():
        name, image, *parameters = line.split()
        mode, shift, threshold, *coeffs = map(int, parameters)
        result = filter_frame(images[image], mode, shift, threshold, coeffs,
                              width=width, height=height)
        write(golden / f"{name}_out.mem", result)
        write(native / f"{name}_out.txt", result)
    for name in ("stored", "noise"):
        result = filter_frame(images[name], 3, 3, 128, [-1, 2, -1, 2, 5, 2, -1, 2, -1],
                              width=width, height=height)
        write(golden / f"{name}_custom_out.mem", result)
    stored = images["stored"]
    write(ROOT / "firmware/stored_image.mem",
          [sum(stored[i+j] << (8*j) for j in range(4)) for i in range(0, count, 4)])
    write(golden / "addresses.mem", range(count))
    controls = [int(x, 16) for x in (golden / "controls.mem").read_text().split()]
    controls[7], controls[17] = width, count
    write(golden / "controls.mem", controls)
    write(golden / "frame_cycles.mem", [count + width + 10])
    startup = [(-132) & 0xffffffff, sum(stored)//count, 0, 0, 0, 0]
    write(golden / "startup.mem", startup)
    write(golden / "startup_bytes.mem", [b for w in startup for b in w.to_bytes(4, "little")])
    scalars = [(-132) & 0xffffffff]
    for divisor in [count, 1000, 7, 1]:
        scalars.extend([divisor, sum(stored)//divisor])
    write(native / "scalars.mem", scalars)
    refresh_manifest()
    print("PASS: generated 256x256 inputs, 17 frame goldens and 16384-word image initializer")


def refresh_manifest():
    paths = sorted((ROOT / "sim/golden").glob("*.mem"))
    paths += [ROOT / "firmware" / f for f in ("imem.mem", "dmem.mem", "stored_image.mem", "driver_timing_addr.mem")]
    paths += sorted((ROOT / "firmware/examples/async").glob("*.mem"))
    (ROOT / "scripts/memory_files.tsv").write_text("".join(
        f"{p.relative_to(ROOT).as_posix()}\t{len(p.read_text().split())}\n" for p in paths))


if __name__ == "__main__":
    main()
