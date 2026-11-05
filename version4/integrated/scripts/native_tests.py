#!/usr/bin/env python3
"""
native_tests.py - compile the firmware C code for the laptop (-DG18_NATIVE)
with the mock platform and run firmware/tests/test_native.c.
Needs a host C compiler: gcc or clang (Windows: MinGW-w64 gcc), or CC=<path>.
These tests do not run on the RISC-V processor.
"""
import os
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
FW = ROOT / "firmware"
SOURCES = ["src/workloads.c", "src/accel_driver.c", "src/measure.c", "src/uart.c",
           "src/protocol.c", "src/startup.c", "tests/native_platform.c", "tests/test_native.c"]


def main():
    compiler = os.environ.get("CC") or shutil.which("gcc") or shutil.which("clang")
    if not compiler:
        print("ERROR native_tests: no host C compiler (gcc/clang) found; tests NOT run")
        return 2
    out = ROOT / "build" / "native"
    out.mkdir(parents=True, exist_ok=True)
    binary = out / ("test_native.exe" if os.name == "nt" else "test_native")
    command = [compiler, "-std=c11", "-O1", "-Wall", "-Wextra", "-Werror", "-DG18_NATIVE",
               f"-I{FW / 'include'}", f"-I{FW / 'tests'}", f"-I{ROOT / 'contracts'}",
               *[str(FW / s) for s in SOURCES], "-o", str(binary)]
    build = subprocess.run(command, capture_output=True, text=True)
    print(build.stdout + build.stderr, end="")
    if build.returncode != 0:
        print("FAIL native_tests: compilation failed")
        return 1
    run = subprocess.run([str(binary), str(FW / "tests" / "data")], capture_output=True, text=True)
    print(run.stdout + run.stderr, end="")
    if run.returncode: return run.returncode
    driver_binary = out / ("test_async_driver.exe" if os.name == "nt" else "test_async_driver")
    driver_sources = ["src/accel_driver.c", "tests/native_platform.c", "tests/test_async_driver.c"]
    command = [compiler, "-std=c11", "-O1", "-Wall", "-Wextra", "-Werror", "-DG18_NATIVE",
               f"-I{FW / 'include'}", f"-I{FW / 'tests'}", f"-I{ROOT / 'contracts'}",
               *[str(FW / name) for name in driver_sources], "-o", str(driver_binary)]
    subprocess.run(command, check=True)
    return subprocess.run([str(driver_binary)]).returncode


if __name__ == "__main__":
    sys.exit(main())
