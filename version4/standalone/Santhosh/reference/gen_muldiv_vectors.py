#!/usr/bin/env python3
"""
gen_muldiv_vectors.py - vectors for tb_cpu_muldiv     Owner: Gudipati Santhosh
Line format: op a b expected   (hex), expected from rv32im_iss.rv32m().
Every op gets all pairs of 14 corner values plus 300 random pairs.
"""
import random
from pathlib import Path

from rv32im_iss import rv32m

OUT = Path(__file__).resolve().parents[1] / "sim" / "vectors" / "muldiv_vectors.txt"
CORNERS = [0, 1, 2, 3, 0x7FFF_FFFF, 0x8000_0000, 0x8000_0001, 0xFFFF_FFFF, 0xFFFF_FFFE,
           0x0000_FFFF, 0xFFFF_0000, 0x5555_5555, 0xAAAA_AAAA, 7]


def main():
    rng = random.Random(1801)
    lines = []
    for op in range(8):
        pairs = [(a, b) for a in CORNERS for b in CORNERS]
        pairs += [(rng.getrandbits(32), rng.getrandbits(32)) for _ in range(300)]
        pairs += [(rng.getrandbits(32), rng.getrandbits(rng.randrange(1, 16))) for _ in range(100)]
        for a, b in pairs:
            lines.append(f"{op} {a:08x} {b:08x} {rv32m(op, a, b):08x}")
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text("\n".join(lines) + "\n")
    print(f"Generated {OUT.name}: {len(lines)} vectors")


if __name__ == "__main__":
    main()
