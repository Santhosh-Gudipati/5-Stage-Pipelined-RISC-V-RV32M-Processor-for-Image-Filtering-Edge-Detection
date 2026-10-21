#!/usr/bin/env python3
"""
check_vectors.py - prove that the shipped vector files are exactly what the
independent oracle produces today (nobody edited them by hand).
Regenerates every vector file into a temporary folder and compares.
"""
import filecmp
import importlib
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "reference"))

GENERATORS = ["gen_datapath_vectors", "gen_postproc_vectors"]


def main():
    failures = 0
    with tempfile.TemporaryDirectory() as tmp:
        for name in GENERATORS:
            module = importlib.import_module(name)
            shipped = module.OUT
            module.OUT = Path(tmp) / shipped.name
            module.main()
            if not filecmp.cmp(shipped, module.OUT, shallow=False):
                print(f"FAIL check_vectors: {shipped.name} differs from the oracle output")
                failures += 1
    if failures:
        return 1
    print(f"PASS check_vectors: {len(GENERATORS)} vector files reproduce exactly from the oracle")
    return 0


if __name__ == "__main__":
    sys.exit(main())
