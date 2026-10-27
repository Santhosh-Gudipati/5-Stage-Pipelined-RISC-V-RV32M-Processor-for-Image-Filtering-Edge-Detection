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
    ('region end off by one byte', 'soc_interconnect.v', '(address - base < size)', '(address - base <= size)', 'tb_soc_interconnect', ['sim/models/slave_model.v', 'sim/tb_soc_interconnect.v'], []),
    ('partial MMIO access allowed', 'soc_interconnect.v', "(hit_mmio && (dbus_be != 4'b1111))", "1'b0", 'tb_soc_interconnect', ['sim/models/slave_model.v', 'sim/tb_soc_interconnect.v'], []),
    ('read data routed from the wrong slave', 'soc_interconnect.v', 'RESP_UART:    dbus_rdata = uart_rdata;', 'RESP_UART:    dbus_rdata = counter_rdata;', 'tb_soc_interconnect', ['sim/models/slave_model.v', 'sim/tb_soc_interconnect.v'], []),
    ('START accepted while busy', 'accel_regs.v', 'assign acc_start = start_bit && !acc_busy;', 'assign acc_start = start_bit;', 'tb_accel_regs', ['sim/models/accel_ctrl_model.v', 'sim/tb_accel_regs.v'], []),
    ('configuration not locked while busy', 'accel_regs.v', 'wire config_write_ok   = write && is_config && !acc_busy && value_in_range;', 'wire config_write_ok   = write && is_config && value_in_range;', 'tb_accel_regs', ['sim/models/accel_ctrl_model.v', 'sim/tb_accel_regs.v'], []),
    ('coefficient range not checked', 'accel_regs.v', 'is_coeff                      ? coeff_in_range         :', "is_coeff                      ? 1'b1                   :", 'tb_accel_regs', ['sim/models/accel_ctrl_model.v', 'sim/tb_accel_regs.v'], []),
    ('DONE not sticky', 'accel_regs.v', "if (acc_done)\n                status_done <= 1'b1;", 'status_done <= acc_done;', 'tb_accel_regs', ['sim/models/accel_ctrl_model.v', 'sim/tb_accel_regs.v'], []),
    ('STALL counts every cycle', 'perf_counters.v', 'if (cpu_stall)\n                stall_count', "if (1'b1)\n                stall_count", 'tb_counters_scratch', ['sim/tb_counters_scratch.v'], []),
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
