#!/usr/bin/env python3
"""Verify that this copy of the Group 18 contract matches SHA256SUMS."""
import hashlib
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent


def main():
    sums_file = HERE / "SHA256SUMS"
    if not sums_file.exists():
        print("FAIL contract: SHA256SUMS is missing")
        return 1

    failures = 0
    for line in sums_file.read_text().splitlines():
        if not line.strip():
            continue
        expected, name = line.split(maxsplit=1)
        path = HERE / name.strip().lstrip("*")
        if not path.exists():
            print(f"FAIL contract: {name} is missing")
            failures += 1
            continue
        # Hash with normalised line endings so a Windows checkout still matches.
        data = path.read_bytes().replace(b"\r\n", b"\n")
        actual = hashlib.sha256(data).hexdigest()
        if actual != expected:
            print(f"FAIL contract: {name} has been modified")
            failures += 1

    if failures:
        return 1
    print("PASS contract: G18-IF v1.1 files match SHA256SUMS")
    return 0


if __name__ == "__main__":
    sys.exit(main())
