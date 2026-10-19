#!/usr/bin/env python3
"""
mutation_check.py - show that the testbenches detect real bugs.

Each mutation copies rtl/ to build/mutants/, changes one line on purpose and
runs the named testbench. The test must FAIL (nonzero exit code or a
missing PASS line). If any mutant survives, this script fails.
"""
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

# (description, rtl file, original text, broken text, testbench top,
#  testbench + model files, data files [, simulator plusargs])
MUTATIONS = [
    ('receiver takes data bits MSB first', 'uart_rx.v', 'data_shift <= {bit_is_one, data_shift[7:1]};', 'data_shift <= {data_shift[6:0], bit_is_one};', 'tb_uart_loopback', ['sim/tb_uart_loopback.v'], []),
    ('transmitter sends a 9-bit frame', 'uart_tx.v', "bits_left <= 4'd10;", "bits_left <= 4'd9;", 'tb_uart_loopback', ['sim/tb_uart_loopback.v'], []),
    ('stop bit not checked', 'uart_rx.v', 'if (bit_is_one) begin', "if (1'b1) begin", 'tb_uart_rx_serial', ['sim/tb_uart_rx_serial.v'], []),
    ('single sample instead of majority vote', 'uart_rx.v', "wire       bit_is_one = (ones_now >= 2'd2);", 'wire       bit_is_one = rx_sync;', 'tb_uart_rx_serial', ['sim/tb_uart_rx_serial.v'], []),
    ('FIFO accepts a push when full', 'uart_fifo.v', 'wire do_push = push && (!full || do_pop);', 'wire do_push = push;', 'tb_uart_fifo', ['sim/tb_uart_fifo.v'], []),
    ('RX read does not wait on empty FIFO', 'uart_periph.v', 'assign s_ready = !(tx_write && !tx_ready) && !(rx_read && fifo_empty);', 'assign s_ready = !(tx_write && !tx_ready);', 'tb_uart_periph', ['sim/tb_uart_periph.v'], []),
    ('overflow flag not sticky', 'uart_periph.v', "if (fifo_dropped)\n                rx_overflow <= 1'b1;", 'rx_overflow <= fifo_dropped;', 'tb_uart_periph', ['sim/tb_uart_periph.v'], []),
]


def main():
    survivors = 0
    for number, mutation in enumerate(MUTATIONS, 1):
        text, file_name, original, broken, top, extra, data = mutation[:7]
        plusargs = mutation[7] if len(mutation) > 7 else []
        work = ROOT / "build" / "mutants" / f"m{number}"
        if work.exists():
            shutil.rmtree(work)
        shutil.copytree(ROOT / "rtl", work / "rtl")
        target = work / "rtl" / file_name
        source = target.read_text()
        if original not in source:
            print(f"ERROR mutation {number}: text to change not found in {file_name}")
            return 1
        target.write_text(source.replace(original, broken, 1))
        for item in data:
            shutil.copy2(ROOT / item, work)

        sources = [str(p) for p in sorted((work / "rtl").rglob("*.v"))]
        sources += [str(ROOT / item) for item in extra]
        compile_result = subprocess.run(
            ["iverilog", "-g2012", "-I", str(ROOT / "contracts"), "-I", str(work / "rtl"),
             "-s", top, "-o", str(work / "tb.vvp"), *sources],
            capture_output=True, text=True)
        if compile_result.returncode != 0:
            caught = True           # a mutant that does not even compile is caught
        else:
            result = subprocess.run(["vvp", "-n", str(work / "tb.vvp"), *plusargs], cwd=work,
                                    capture_output=True, text=True)
            caught = result.returncode != 0 or f"PASS {top}" not in result.stdout
        print(f"  mutant {number}: {text:50s} -> {'detected' if caught else 'NOT DETECTED'}")
        if not caught:
            survivors += 1

    if survivors:
        print(f"FAIL mutation_check: {survivors} mutant(s) were not detected")
        return 1
    print(f"PASS mutation_check: all {len(MUTATIONS)} injected bugs were detected")
    return 0


if __name__ == "__main__":
    sys.exit(main())
