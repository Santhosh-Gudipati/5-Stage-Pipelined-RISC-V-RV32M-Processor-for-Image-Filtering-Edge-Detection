#!/usr/bin/env python3
"""
check_vectors.py - prove that firmware/tests/data/ is exactly what
reference/sw_reference.py produces (nobody edited the expected values).
"""
import filecmp
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "reference"))

import sw_reference  # noqa: E402


def main():
    shipped = sw_reference.DATA
    with tempfile.TemporaryDirectory() as tmp:
        sw_reference.DATA = Path(tmp)
        sw_reference.main()
        names = sorted(p.name for p in Path(tmp).iterdir())
        bad = [n for n in names if not filecmp.cmp(shipped / n, Path(tmp) / n, shallow=False)]
    if bad:
        print("FAIL check_vectors: differs from the reference: " + ", ".join(bad))
        return 1
    print(f"PASS check_vectors: {len(names)} data files reproduce exactly from the reference")
    return 0


if __name__ == "__main__":
    sys.exit(main())
