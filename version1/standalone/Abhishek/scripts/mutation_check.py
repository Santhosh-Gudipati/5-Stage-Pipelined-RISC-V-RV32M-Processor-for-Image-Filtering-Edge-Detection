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
    ('Sobel threshold uses > instead of >=', 'filter_postproc.v', "(magnitude >= {16'd0, cfg_threshold})", "(magnitude > {16'd0, cfg_threshold})", 'tb_filter_datapath', ['sim/tb_filter_datapath.v'], ['sim/vectors/datapath_vectors.txt']),
    ('logical shift instead of arithmetic shift', 'filter_postproc.v', 'sum_x >>> shift_amount', 'sum_x >> shift_amount', 'tb_filter_datapath', ['sim/tb_filter_datapath.v'], ['sim/vectors/datapath_vectors.txt']),
    ('pixel treated as signed', 'filter_mac.v', "wire signed [8:0]  pixel_signed = {1'b0, pixel};", 'wire signed [8:0]  pixel_signed = {pixel[7], pixel};', 'tb_filter_datapath', ['sim/tb_filter_datapath.v'], ['sim/vectors/datapath_vectors.txt']),
    ('Gaussian centre weight 2 instead of 4', 'filter_kernel_rom.v', "coeff_x = 8'sd4;", "coeff_x = 8'sd2;", 'tb_filter_datapath', ['sim/tb_filter_datapath.v'], ['sim/vectors/datapath_vectors.txt']),
    ('result latency wrong (window flag never set)', 'filter_datapath.v', 'window_done <= tap_valid && tap_last;', "window_done <= 1'b0;", 'tb_filter_datapath', ['sim/tb_filter_datapath.v'], ['sim/vectors/datapath_vectors.txt']),
    ('Sobel Gy kernel sign flipped', 'filter_kernel_rom.v', "coeff_y = (tap_col == 2'd1) ? (row_sign <<< 1) : row_sign;", "coeff_y = (tap_col == 2'd1) ? -(row_sign <<< 1) : -row_sign;", 'tb_filter_datapath', ['sim/tb_filter_datapath.v'], ['sim/vectors/datapath_vectors.txt']),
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
