#!/usr/bin/env python3
"""
check_vectors.py - prove that the shipped programs and vectors are exactly
what the reference generators produce today (nobody edited them by hand).
Needs riscv64-unknown-elf-gcc (the programs are assembled again).
"""
import filecmp
import shutil
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "reference"))

import gen_muldiv_vectors  # noqa: E402
import gen_programs        # noqa: E402


def compare(shipped_dir, new_dir):
    names = sorted(p.name for p in Path(new_dir).iterdir())
    bad = [n for n in names if not filecmp.cmp(Path(shipped_dir) / n, Path(new_dir) / n, shallow=False)]
    return names, bad


def main():
    if not any(shutil.which(g) for g in ("riscv64-unknown-elf-gcc", "riscv32-unknown-elf-gcc")):
        print("ERROR check_vectors: RISC-V GCC not found - programs cannot be re-assembled; check NOT run")
        return 2
    with tempfile.TemporaryDirectory() as tmp:
        shipped_programs = gen_programs.OUT
        gen_programs.OUT = Path(tmp) / "programs"
        gen_programs.main()
        names, bad = compare(shipped_programs, gen_programs.OUT)

        shipped_vectors = gen_muldiv_vectors.OUT
        gen_muldiv_vectors.OUT = Path(tmp) / "vectors" / shipped_vectors.name
        gen_muldiv_vectors.main()
        if not filecmp.cmp(shipped_vectors, gen_muldiv_vectors.OUT, shallow=False):
            bad.append(shipped_vectors.name)
    if bad:
        print("FAIL check_vectors: differs from the reference: " + ", ".join(bad))
        return 1
    print(f"PASS check_vectors: {len(names) + 1} program/vector files reproduce exactly from the reference")
    return 0


if __name__ == "__main__":
    sys.exit(main())
