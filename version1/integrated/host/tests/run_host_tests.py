#!/usr/bin/env python3
"""Run the host unit tests and print one PASS/FAIL line for scripts/run_tests.py."""
import io
import sys
import unittest
from contextlib import redirect_stdout
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))


def main():
    suite = unittest.defaultTestLoader.discover(str(HERE), pattern="test_*.py")
    captured = io.StringIO()
    with redirect_stdout(captured):                  # the CLI test prints a lot
        result = unittest.TextTestRunner(stream=sys.stderr, verbosity=2).run(suite)
    skipped = len(result.skipped)
    for test, reason in result.skipped:
        print(f"SKIPPED {test.id()}: {reason}")
    print(f"COVER host_tests run={result.testsRun} skipped={skipped}")
    if not result.wasSuccessful():
        print(f"FAIL host_tests: {len(result.failures)} failures, {len(result.errors)} errors")
        return 1
    print(f"PASS host_tests: {result.testsRun - skipped} tests passed, {skipped} skipped")
    return 0


if __name__ == "__main__":
    sys.exit(main())
