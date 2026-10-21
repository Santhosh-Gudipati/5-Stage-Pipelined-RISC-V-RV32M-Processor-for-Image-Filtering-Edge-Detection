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
    ('neighbour column offsets swapped', 'neighbor_addr.v', "4'd0, 4'd3, 4'd6: tap_col = col - 6'd1;", "4'd0, 4'd3, 4'd6: tap_col = col + 6'd1;", 'tb_frame_controller', ['sim/models/datapath_model.v', 'sim/tb_frame_controller.v'], ['sim/vectors/img_random.hex', 'sim/vectors/exp_random.hex', 'sim/vectors/img_gradient.hex', 'sim/vectors/exp_gradient.hex', 'sim/vectors/img_constant.hex', 'sim/vectors/exp_constant.hex', 'sim/vectors/img_index.hex', 'sim/vectors/exp_index.hex', 'sim/vectors/frame_timing.txt']),
    ('border misses last column', 'neighbor_addr.v', "(col == 6'd0) || (col == 6'd63)", "(col == 6'd0)", 'tb_neighbor_addr', ['sim/tb_neighbor_addr.v'], ['sim/vectors/neighbor_vectors.txt']),
    ('CPU port ignores the lock', 'image_buffer.v', 'assign s_ready = !lock;', "assign s_ready = 1'b1;", 'tb_image_buffer', ['sim/tb_image_buffer.v'], ['sim/vectors/img_index.hex']),
    ('pixel write goes to wrong lane', 'image_buffer.v', 'if (px_we && (px_lane == i))', 'if (px_we && (px_lane == 3 - i))', 'tb_image_buffer', ['sim/tb_image_buffer.v'], ['sim/vectors/img_index.hex']),
    ('done raised one pixel early', 'frame_controller.v', 'assign acc_done = write_now && last_pixel;', "assign acc_done = write_now && (pixel_index == 12'd4094);", 'tb_frame_controller', ['sim/models/datapath_model.v', 'sim/tb_frame_controller.v'], ['sim/vectors/img_random.hex', 'sim/vectors/exp_random.hex', 'sim/vectors/img_gradient.hex', 'sim/vectors/exp_gradient.hex', 'sim/vectors/img_constant.hex', 'sim/vectors/exp_constant.hex', 'sim/vectors/img_index.hex', 'sim/vectors/exp_index.hex', 'sim/vectors/frame_timing.txt']),
    ('border copies the wrong value', 'frame_controller.v', 'assign out_px_wdata = write_border ? in_px_rdata : res_pixel;', 'assign out_px_wdata = res_pixel;', 'tb_frame_controller', ['sim/models/datapath_model.v', 'sim/tb_frame_controller.v'], ['sim/vectors/img_random.hex', 'sim/vectors/exp_random.hex', 'sim/vectors/img_gradient.hex', 'sim/vectors/exp_gradient.hex', 'sim/vectors/img_constant.hex', 'sim/vectors/exp_constant.hex', 'sim/vectors/img_index.hex', 'sim/vectors/exp_index.hex', 'sim/vectors/frame_timing.txt']),
    ('byte enable ignored on CPU writes', 'word_ram.v', 'if (s_we && s_be[i])', 'if (s_we)', 'tb_word_ram', ['sim/tb_word_ram.v'], ['sim/vectors/img_random.hex']),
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
