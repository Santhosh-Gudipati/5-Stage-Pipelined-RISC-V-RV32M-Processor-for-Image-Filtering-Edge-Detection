#!/usr/bin/env python3
"""
check_vectors.py - prove that the shipped vector files are exactly what
reference/frame_reference.py produces (nobody edited them by hand).
"""
import filecmp
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "reference"))

import frame_reference  # noqa: E402


def main():
    shipped = frame_reference.VECTORS
    with tempfile.TemporaryDirectory() as tmp:
        frame_reference.VECTORS = Path(tmp)
        frame_reference.main()
        names = sorted(p.name for p in Path(tmp).iterdir())
        bad = [n for n in names if not filecmp.cmp(shipped / n, Path(tmp) / n, shallow=False)]
    if bad:
        print("FAIL check_vectors: files differ from the reference: " + ", ".join(bad))
        return 1
    print(f"PASS check_vectors: {len(names)} vector files reproduce exactly from the reference")
    return 0


if __name__ == "__main__":
    sys.exit(main())
