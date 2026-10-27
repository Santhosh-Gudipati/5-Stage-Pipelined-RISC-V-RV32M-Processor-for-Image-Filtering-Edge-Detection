#!/usr/bin/env python3
"""
run_tests.py - run every self-checking test of this package.

    python scripts/run_tests.py            # contract check + all tests
    python scripts/run_tests.py --list     # show the tests
    python scripts/run_tests.py NAME ...   # run only some tests
    python scripts/run_tests.py --synth    # also run the Yosys unit synthesis

A test passes only if its program exits with code 0 AND prints its
"PASS <name>" line AND prints no FAIL/ERROR/FATAL/TIMEOUT line.
Logs go to reports/logs/, the summary to reports/test_summary.md.
The script exits with a nonzero code if anything fails or a required
tool is missing. It never reports PASS for a test that did not run.
"""
import argparse
import datetime
import platform
import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
BUILD = ROOT / "build"
LOGS = ROOT / "reports" / "logs"

# =============================================================================
# PACKAGE CONFIGURATION (filled in per package)
# =============================================================================
PACKAGE = "Santhosh_CPU"

# Verilog tests: name, top module, source files, data files copied next to
# the simulation, extra vvp plusargs (list of runs; each run is a list).
VERILOG_TESTS = [
    ('tb_cpu_muldiv', 'tb_cpu_muldiv', ['rtl/cpu_muldiv.v', 'sim/tb_cpu_muldiv.v'], ['sim/vectors/muldiv_vectors.txt'], [[]]),
    ('tb_core_programs', 'tb_core_programs', ['rtl/cpu_decoder.v', 'rtl/cpu_regfile.v', 'rtl/cpu_alu.v', 'rtl/cpu_branch_unit.v', 'rtl/cpu_load_store.v', 'rtl/cpu_muldiv.v', 'rtl/cpu_hazard_unit.v', 'rtl/rv32im_core.v', 'sim/models/imem_model.v', 'sim/models/dbus_mem_model.v', 'sim/tb_core_programs.v'], ['sim/programs/arith.S', 'sim/programs/arith.hex', 'sim/programs/arith_end.txt', 'sim/programs/arith_mem.txt', 'sim/programs/arith_trace.txt', 'sim/programs/branches.S', 'sim/programs/branches.hex', 'sim/programs/branches_end.txt', 'sim/programs/branches_mem.txt', 'sim/programs/branches_trace.txt', 'sim/programs/fault_bus_after_div.S', 'sim/programs/fault_bus_after_div.hex', 'sim/programs/fault_bus_after_div_end.txt', 'sim/programs/fault_bus_after_div_mem.txt', 'sim/programs/fault_bus_after_div_trace.txt', 'sim/programs/fault_bus_load.S', 'sim/programs/fault_bus_load.hex', 'sim/programs/fault_bus_load_end.txt', 'sim/programs/fault_bus_load_mem.txt', 'sim/programs/fault_bus_load_trace.txt', 'sim/programs/fault_bus_store.S', 'sim/programs/fault_bus_store.hex', 'sim/programs/fault_bus_store_end.txt', 'sim/programs/fault_bus_store_mem.txt', 'sim/programs/fault_bus_store_trace.txt', 'sim/programs/fault_ebreak.S', 'sim/programs/fault_ebreak.hex', 'sim/programs/fault_ebreak_end.txt', 'sim/programs/fault_ebreak_mem.txt', 'sim/programs/fault_ebreak_trace.txt', 'sim/programs/fault_ecall.S', 'sim/programs/fault_ecall.hex', 'sim/programs/fault_ecall_end.txt', 'sim/programs/fault_ecall_mem.txt', 'sim/programs/fault_ecall_trace.txt', 'sim/programs/fault_illegal_after_load.S', 'sim/programs/fault_illegal_after_load.hex', 'sim/programs/fault_illegal_after_load_end.txt', 'sim/programs/fault_illegal_after_load_mem.txt', 'sim/programs/fault_illegal_after_load_trace.txt', 'sim/programs/fault_illegal_branch.S', 'sim/programs/fault_illegal_branch.hex', 'sim/programs/fault_illegal_branch_end.txt', 'sim/programs/fault_illegal_branch_mem.txt', 'sim/programs/fault_illegal_branch_trace.txt', 'sim/programs/fault_illegal_csr.S', 'sim/programs/fault_illegal_csr.hex', 'sim/programs/fault_illegal_csr_end.txt', 'sim/programs/fault_illegal_csr_mem.txt', 'sim/programs/fault_illegal_csr_trace.txt', 'sim/programs/fault_illegal_fencei.S', 'sim/programs/fault_illegal_fencei.hex', 'sim/programs/fault_illegal_fencei_end.txt', 'sim/programs/fault_illegal_fencei_mem.txt', 'sim/programs/fault_illegal_fencei_trace.txt', 'sim/programs/fault_illegal_funct7.S', 'sim/programs/fault_illegal_funct7.hex', 'sim/programs/fault_illegal_funct7_end.txt', 'sim/programs/fault_illegal_funct7_mem.txt', 'sim/programs/fault_illegal_funct7_trace.txt', 'sim/programs/fault_illegal_load.S', 'sim/programs/fault_illegal_load.hex', 'sim/programs/fault_illegal_load_end.txt', 'sim/programs/fault_illegal_load_mem.txt', 'sim/programs/fault_illegal_load_trace.txt', 'sim/programs/fault_illegal_slli.S', 'sim/programs/fault_illegal_slli.hex', 'sim/programs/fault_illegal_slli_end.txt', 'sim/programs/fault_illegal_slli_mem.txt', 'sim/programs/fault_illegal_slli_trace.txt', 'sim/programs/fault_illegal_zero.S', 'sim/programs/fault_illegal_zero.hex', 'sim/programs/fault_illegal_zero_end.txt', 'sim/programs/fault_illegal_zero_mem.txt', 'sim/programs/fault_illegal_zero_trace.txt', 'sim/programs/fault_load_then_illegal_use.S', 'sim/programs/fault_load_then_illegal_use.hex', 'sim/programs/fault_load_then_illegal_use_end.txt', 'sim/programs/fault_load_then_illegal_use_mem.txt', 'sim/programs/fault_load_then_illegal_use_trace.txt', 'sim/programs/fault_misaligned_branch.S', 'sim/programs/fault_misaligned_branch.hex', 'sim/programs/fault_misaligned_branch_end.txt', 'sim/programs/fault_misaligned_branch_mem.txt', 'sim/programs/fault_misaligned_branch_trace.txt', 'sim/programs/fault_misaligned_jal.S', 'sim/programs/fault_misaligned_jal.hex', 'sim/programs/fault_misaligned_jal_end.txt', 'sim/programs/fault_misaligned_jal_mem.txt', 'sim/programs/fault_misaligned_jal_trace.txt', 'sim/programs/fault_misaligned_jalr.S', 'sim/programs/fault_misaligned_jalr.hex', 'sim/programs/fault_misaligned_jalr_end.txt', 'sim/programs/fault_misaligned_jalr_mem.txt', 'sim/programs/fault_misaligned_jalr_trace.txt', 'sim/programs/fault_misaligned_lh.S', 'sim/programs/fault_misaligned_lh.hex', 'sim/programs/fault_misaligned_lh_end.txt', 'sim/programs/fault_misaligned_lh_mem.txt', 'sim/programs/fault_misaligned_lh_trace.txt', 'sim/programs/fault_misaligned_lw.S', 'sim/programs/fault_misaligned_lw.hex', 'sim/programs/fault_misaligned_lw_end.txt', 'sim/programs/fault_misaligned_lw_mem.txt', 'sim/programs/fault_misaligned_lw_trace.txt', 'sim/programs/fault_misaligned_sh.S', 'sim/programs/fault_misaligned_sh.hex', 'sim/programs/fault_misaligned_sh_end.txt', 'sim/programs/fault_misaligned_sh_mem.txt', 'sim/programs/fault_misaligned_sh_trace.txt', 'sim/programs/fault_misaligned_sw.S', 'sim/programs/fault_misaligned_sw.hex', 'sim/programs/fault_misaligned_sw_end.txt', 'sim/programs/fault_misaligned_sw_mem.txt', 'sim/programs/fault_misaligned_sw_trace.txt', 'sim/programs/hazards.S', 'sim/programs/hazards.hex', 'sim/programs/hazards_end.txt', 'sim/programs/hazards_mem.txt', 'sim/programs/hazards_trace.txt', 'sim/programs/memory.S', 'sim/programs/memory.hex', 'sim/programs/memory_end.txt', 'sim/programs/memory_mem.txt', 'sim/programs/memory_trace.txt', 'sim/programs/muldiv.S', 'sim/programs/muldiv.hex', 'sim/programs/muldiv_end.txt', 'sim/programs/muldiv_mem.txt', 'sim/programs/muldiv_trace.txt', 'sim/programs/programs.txt', 'sim/programs/random.S', 'sim/programs/random.hex', 'sim/programs/random_end.txt', 'sim/programs/random_mem.txt', 'sim/programs/random_trace.txt'], [['+PROG=arith', '+WAIT=0'], ['+PROG=arith', '+WAIT=1'], ['+PROG=arith', '+WAIT=2'], ['+PROG=arith', '+WAIT=3'], ['+PROG=memory', '+WAIT=0'], ['+PROG=memory', '+WAIT=1'], ['+PROG=memory', '+WAIT=2'], ['+PROG=memory', '+WAIT=3'], ['+PROG=branches', '+WAIT=0'], ['+PROG=branches', '+WAIT=1'], ['+PROG=branches', '+WAIT=2'], ['+PROG=branches', '+WAIT=3'], ['+PROG=muldiv', '+WAIT=0'], ['+PROG=muldiv', '+WAIT=1'], ['+PROG=muldiv', '+WAIT=2'], ['+PROG=muldiv', '+WAIT=3'], ['+PROG=hazards', '+WAIT=0'], ['+PROG=hazards', '+WAIT=1'], ['+PROG=hazards', '+WAIT=2'], ['+PROG=hazards', '+WAIT=3'], ['+PROG=random', '+WAIT=0'], ['+PROG=random', '+WAIT=1'], ['+PROG=random', '+WAIT=2'], ['+PROG=random', '+WAIT=3'], ['+PROG=fault_illegal_zero', '+WAIT=0'], ['+PROG=fault_illegal_zero', '+WAIT=2'], ['+PROG=fault_illegal_zero', '+WAIT=3'], ['+PROG=fault_illegal_funct7', '+WAIT=0'], ['+PROG=fault_illegal_funct7', '+WAIT=2'], ['+PROG=fault_illegal_funct7', '+WAIT=3'], ['+PROG=fault_illegal_load', '+WAIT=0'], ['+PROG=fault_illegal_load', '+WAIT=2'], ['+PROG=fault_illegal_load', '+WAIT=3'], ['+PROG=fault_illegal_branch', '+WAIT=0'], ['+PROG=fault_illegal_branch', '+WAIT=2'], ['+PROG=fault_illegal_branch', '+WAIT=3'], ['+PROG=fault_illegal_csr', '+WAIT=0'], ['+PROG=fault_illegal_csr', '+WAIT=2'], ['+PROG=fault_illegal_csr', '+WAIT=3'], ['+PROG=fault_illegal_fencei', '+WAIT=0'], ['+PROG=fault_illegal_fencei', '+WAIT=2'], ['+PROG=fault_illegal_fencei', '+WAIT=3'], ['+PROG=fault_illegal_slli', '+WAIT=0'], ['+PROG=fault_illegal_slli', '+WAIT=2'], ['+PROG=fault_illegal_slli', '+WAIT=3'], ['+PROG=fault_ecall', '+WAIT=0'], ['+PROG=fault_ecall', '+WAIT=2'], ['+PROG=fault_ecall', '+WAIT=3'], ['+PROG=fault_ebreak', '+WAIT=0'], ['+PROG=fault_ebreak', '+WAIT=2'], ['+PROG=fault_ebreak', '+WAIT=3'], ['+PROG=fault_misaligned_lw', '+WAIT=0'], ['+PROG=fault_misaligned_lw', '+WAIT=2'], ['+PROG=fault_misaligned_lw', '+WAIT=3'], ['+PROG=fault_misaligned_lh', '+WAIT=0'], ['+PROG=fault_misaligned_lh', '+WAIT=2'], ['+PROG=fault_misaligned_lh', '+WAIT=3'], ['+PROG=fault_misaligned_sw', '+WAIT=0'], ['+PROG=fault_misaligned_sw', '+WAIT=2'], ['+PROG=fault_misaligned_sw', '+WAIT=3'], ['+PROG=fault_misaligned_sh', '+WAIT=0'], ['+PROG=fault_misaligned_sh', '+WAIT=2'], ['+PROG=fault_misaligned_sh', '+WAIT=3'], ['+PROG=fault_misaligned_jalr', '+WAIT=0'], ['+PROG=fault_misaligned_jalr', '+WAIT=2'], ['+PROG=fault_misaligned_jalr', '+WAIT=3'], ['+PROG=fault_misaligned_branch', '+WAIT=0'], ['+PROG=fault_misaligned_branch', '+WAIT=2'], ['+PROG=fault_misaligned_branch', '+WAIT=3'], ['+PROG=fault_misaligned_jal', '+WAIT=0'], ['+PROG=fault_misaligned_jal', '+WAIT=2'], ['+PROG=fault_misaligned_jal', '+WAIT=3'], ['+PROG=fault_bus_load', '+WAIT=0'], ['+PROG=fault_bus_load', '+WAIT=2'], ['+PROG=fault_bus_load', '+WAIT=3'], ['+PROG=fault_bus_store', '+WAIT=0'], ['+PROG=fault_bus_store', '+WAIT=2'], ['+PROG=fault_bus_store', '+WAIT=3'], ['+PROG=fault_bus_after_div', '+WAIT=0'], ['+PROG=fault_bus_after_div', '+WAIT=2'], ['+PROG=fault_bus_after_div', '+WAIT=3'], ['+PROG=fault_illegal_after_load', '+WAIT=0'], ['+PROG=fault_illegal_after_load', '+WAIT=2'], ['+PROG=fault_illegal_after_load', '+WAIT=3'], ['+PROG=fault_load_then_illegal_use', '+WAIT=0'], ['+PROG=fault_load_then_illegal_use', '+WAIT=2'], ['+PROG=fault_load_then_illegal_use', '+WAIT=3']]),
    ('tb_core_resets', 'tb_core_programs', ['rtl/cpu_decoder.v', 'rtl/cpu_regfile.v', 'rtl/cpu_alu.v', 'rtl/cpu_branch_unit.v', 'rtl/cpu_load_store.v', 'rtl/cpu_muldiv.v', 'rtl/cpu_hazard_unit.v', 'rtl/rv32im_core.v', 'sim/models/imem_model.v', 'sim/models/dbus_mem_model.v', 'sim/tb_core_programs.v'], ['sim/programs/arith.S', 'sim/programs/arith.hex', 'sim/programs/arith_end.txt', 'sim/programs/arith_mem.txt', 'sim/programs/arith_trace.txt', 'sim/programs/branches.S', 'sim/programs/branches.hex', 'sim/programs/branches_end.txt', 'sim/programs/branches_mem.txt', 'sim/programs/branches_trace.txt', 'sim/programs/fault_bus_after_div.S', 'sim/programs/fault_bus_after_div.hex', 'sim/programs/fault_bus_after_div_end.txt', 'sim/programs/fault_bus_after_div_mem.txt', 'sim/programs/fault_bus_after_div_trace.txt', 'sim/programs/fault_bus_load.S', 'sim/programs/fault_bus_load.hex', 'sim/programs/fault_bus_load_end.txt', 'sim/programs/fault_bus_load_mem.txt', 'sim/programs/fault_bus_load_trace.txt', 'sim/programs/fault_bus_store.S', 'sim/programs/fault_bus_store.hex', 'sim/programs/fault_bus_store_end.txt', 'sim/programs/fault_bus_store_mem.txt', 'sim/programs/fault_bus_store_trace.txt', 'sim/programs/fault_ebreak.S', 'sim/programs/fault_ebreak.hex', 'sim/programs/fault_ebreak_end.txt', 'sim/programs/fault_ebreak_mem.txt', 'sim/programs/fault_ebreak_trace.txt', 'sim/programs/fault_ecall.S', 'sim/programs/fault_ecall.hex', 'sim/programs/fault_ecall_end.txt', 'sim/programs/fault_ecall_mem.txt', 'sim/programs/fault_ecall_trace.txt', 'sim/programs/fault_illegal_after_load.S', 'sim/programs/fault_illegal_after_load.hex', 'sim/programs/fault_illegal_after_load_end.txt', 'sim/programs/fault_illegal_after_load_mem.txt', 'sim/programs/fault_illegal_after_load_trace.txt', 'sim/programs/fault_illegal_branch.S', 'sim/programs/fault_illegal_branch.hex', 'sim/programs/fault_illegal_branch_end.txt', 'sim/programs/fault_illegal_branch_mem.txt', 'sim/programs/fault_illegal_branch_trace.txt', 'sim/programs/fault_illegal_csr.S', 'sim/programs/fault_illegal_csr.hex', 'sim/programs/fault_illegal_csr_end.txt', 'sim/programs/fault_illegal_csr_mem.txt', 'sim/programs/fault_illegal_csr_trace.txt', 'sim/programs/fault_illegal_fencei.S', 'sim/programs/fault_illegal_fencei.hex', 'sim/programs/fault_illegal_fencei_end.txt', 'sim/programs/fault_illegal_fencei_mem.txt', 'sim/programs/fault_illegal_fencei_trace.txt', 'sim/programs/fault_illegal_funct7.S', 'sim/programs/fault_illegal_funct7.hex', 'sim/programs/fault_illegal_funct7_end.txt', 'sim/programs/fault_illegal_funct7_mem.txt', 'sim/programs/fault_illegal_funct7_trace.txt', 'sim/programs/fault_illegal_load.S', 'sim/programs/fault_illegal_load.hex', 'sim/programs/fault_illegal_load_end.txt', 'sim/programs/fault_illegal_load_mem.txt', 'sim/programs/fault_illegal_load_trace.txt', 'sim/programs/fault_illegal_slli.S', 'sim/programs/fault_illegal_slli.hex', 'sim/programs/fault_illegal_slli_end.txt', 'sim/programs/fault_illegal_slli_mem.txt', 'sim/programs/fault_illegal_slli_trace.txt', 'sim/programs/fault_illegal_zero.S', 'sim/programs/fault_illegal_zero.hex', 'sim/programs/fault_illegal_zero_end.txt', 'sim/programs/fault_illegal_zero_mem.txt', 'sim/programs/fault_illegal_zero_trace.txt', 'sim/programs/fault_load_then_illegal_use.S', 'sim/programs/fault_load_then_illegal_use.hex', 'sim/programs/fault_load_then_illegal_use_end.txt', 'sim/programs/fault_load_then_illegal_use_mem.txt', 'sim/programs/fault_load_then_illegal_use_trace.txt', 'sim/programs/fault_misaligned_branch.S', 'sim/programs/fault_misaligned_branch.hex', 'sim/programs/fault_misaligned_branch_end.txt', 'sim/programs/fault_misaligned_branch_mem.txt', 'sim/programs/fault_misaligned_branch_trace.txt', 'sim/programs/fault_misaligned_jal.S', 'sim/programs/fault_misaligned_jal.hex', 'sim/programs/fault_misaligned_jal_end.txt', 'sim/programs/fault_misaligned_jal_mem.txt', 'sim/programs/fault_misaligned_jal_trace.txt', 'sim/programs/fault_misaligned_jalr.S', 'sim/programs/fault_misaligned_jalr.hex', 'sim/programs/fault_misaligned_jalr_end.txt', 'sim/programs/fault_misaligned_jalr_mem.txt', 'sim/programs/fault_misaligned_jalr_trace.txt', 'sim/programs/fault_misaligned_lh.S', 'sim/programs/fault_misaligned_lh.hex', 'sim/programs/fault_misaligned_lh_end.txt', 'sim/programs/fault_misaligned_lh_mem.txt', 'sim/programs/fault_misaligned_lh_trace.txt', 'sim/programs/fault_misaligned_lw.S', 'sim/programs/fault_misaligned_lw.hex', 'sim/programs/fault_misaligned_lw_end.txt', 'sim/programs/fault_misaligned_lw_mem.txt', 'sim/programs/fault_misaligned_lw_trace.txt', 'sim/programs/fault_misaligned_sh.S', 'sim/programs/fault_misaligned_sh.hex', 'sim/programs/fault_misaligned_sh_end.txt', 'sim/programs/fault_misaligned_sh_mem.txt', 'sim/programs/fault_misaligned_sh_trace.txt', 'sim/programs/fault_misaligned_sw.S', 'sim/programs/fault_misaligned_sw.hex', 'sim/programs/fault_misaligned_sw_end.txt', 'sim/programs/fault_misaligned_sw_mem.txt', 'sim/programs/fault_misaligned_sw_trace.txt', 'sim/programs/hazards.S', 'sim/programs/hazards.hex', 'sim/programs/hazards_end.txt', 'sim/programs/hazards_mem.txt', 'sim/programs/hazards_trace.txt', 'sim/programs/memory.S', 'sim/programs/memory.hex', 'sim/programs/memory_end.txt', 'sim/programs/memory_mem.txt', 'sim/programs/memory_trace.txt', 'sim/programs/muldiv.S', 'sim/programs/muldiv.hex', 'sim/programs/muldiv_end.txt', 'sim/programs/muldiv_mem.txt', 'sim/programs/muldiv_trace.txt', 'sim/programs/programs.txt', 'sim/programs/random.S', 'sim/programs/random.hex', 'sim/programs/random_end.txt', 'sim/programs/random_mem.txt', 'sim/programs/random_trace.txt'], [['+PROG=random', '+WAIT=1', '+RESETS=1'], ['+PROG=muldiv', '+WAIT=1', '+RESETS=1'], ['+PROG=hazards', '+WAIT=1', '+RESETS=1'], ['+PROG=memory', '+WAIT=1', '+RESETS=1']]),
]

# Other tests: name, command (run from the package root).
COMMAND_TESTS = [
    ('iss_selfcheck', ['python', 'reference/rv32im_iss.py']),
    ('check_vectors', ['python', 'scripts/check_vectors.py']),
    ('mutation_check', ['python', 'scripts/mutation_check.py']),
]

# Unit synthesis: name, top module, source files, optional parameter overrides.
SYNTH_TARGETS = [
    ('rv32im_core', 'rv32im_core', ['rtl/cpu_decoder.v', 'rtl/cpu_regfile.v', 'rtl/cpu_alu.v', 'rtl/cpu_branch_unit.v', 'rtl/cpu_load_store.v', 'rtl/cpu_muldiv.v', 'rtl/cpu_hazard_unit.v', 'rtl/rv32im_core.v']),
    ('cpu_muldiv', 'cpu_muldiv', ['rtl/cpu_muldiv.v']),
]
# =============================================================================

BAD_LINE = re.compile(r"\b(FAIL|ERROR|FATAL|TIMEOUT)\b")


def tool_version(command):
    try:
        result = subprocess.run(command, capture_output=True, text=True)
        text = (result.stdout + result.stderr).strip().splitlines()
        return text[0] if text else "unknown"
    except OSError:
        return None


def require(tool):
    if shutil.which(tool) is None:
        print(f"ERROR: required tool '{tool}' was not found in PATH.")
        print("       Install it (see README.md) and run again. No test was faked.")
        sys.exit(2)


def run_and_log(command, cwd, log_path):
    result = subprocess.run([str(c) for c in command], cwd=cwd,
                            capture_output=True, text=True)
    output = result.stdout + result.stderr
    with open(log_path, "a") as log:
        log.write("$ " + " ".join(str(c) for c in command) + "\n")
        log.write(output)
        log.write(f"[exit code {result.returncode}]\n\n")
    return result.returncode, output


def judge(name, code, output, pass_name=None):
    """Return (passed, reason). pass_name: the PASS token to look for."""
    pass_name = pass_name or name
    if code != 0:
        return False, f"exit code {code}"
    bad = [line for line in output.splitlines() if BAD_LINE.search(line)]
    if bad:
        return False, bad[0].strip()
    if f"PASS {pass_name}" not in output:
        return False, f"no 'PASS {pass_name}' line"
    return True, "ok"


def run_verilog_test(test):
    name, top, sources, data_files, runs = test
    work = BUILD / name
    work.mkdir(parents=True, exist_ok=True)
    log_path = LOGS / f"{name}.log"
    log_path.write_text("")

    for data in data_files:
        shutil.copy2(ROOT / data, work / Path(data).name)

    binary = work / f"{name}.vvp"
    code, output = run_and_log(
        ["iverilog", "-g2012", "-Wall", "-Wno-timescale", "-I", ROOT / "contracts",
         "-I", ROOT / "rtl", "-s", top, "-o", binary, *[ROOT / s for s in sources]],
        work, log_path)
    if code != 0:
        return False, "compile error", output

    all_output = ""
    for plusargs in runs:
        code, output = run_and_log(["vvp", "-n", binary, *plusargs], work, log_path)
        all_output += output
        passed, reason = judge(name, code, output, pass_name=top)
        if not passed:
            return False, f"{reason} (run {' '.join(plusargs) or 'default'})", all_output
    return True, "ok", all_output


def run_command_test(test):
    name, command = test
    log_path = LOGS / f"{name}.log"
    log_path.write_text("")
    command = [sys.executable if c == "python" else c for c in command]
    code, output = run_and_log(command, ROOT, log_path)
    passed, reason = judge(name, code, output)
    return passed, reason, output


def run_synthesis():
    require("yosys")
    results = []
    for target in SYNTH_TARGETS:
        name, top, sources = target[:3]
        params = target[3] if len(target) > 3 else {}
        log_path = ROOT / "reports" / f"synth_{name}.log"
        reads = " ".join(f"read_verilog -I{ROOT / 'contracts'} -I{ROOT / 'rtl'} {ROOT / s};"
                         for s in sources)
        chparams = " ".join(f"chparam -set {k} {v} {top};" for k, v in params.items())
        script = f"{reads} {chparams} synth_xilinx -family xc7 -top {top} -flatten; stat"
        result = subprocess.run(["yosys", "-q", "-p", script, "-l", str(log_path)],
                                capture_output=True, text=True)
        ok = result.returncode == 0
        cells = {}
        if ok:
            text = log_path.read_text()
            stat = text[text.rfind("Printing statistics"):]
            for cell, count in re.findall(r"^\s+(\w+)\s+(\d+)\s*$", stat, re.M):
                cells[cell] = int(count)
        results.append((name, top, ok, cells))
        print(f"{'DONE' if ok else 'ERROR'} synthesis {name} ({top})")
    return results


def summarise_cells(cells):
    luts = sum(v for k, v in cells.items() if re.fullmatch(r"LUT\d", k))
    ffs = sum(v for k, v in cells.items() if re.fullmatch(r"FD\w+", k))
    dsp = cells.get("DSP48E1", 0)
    bram = cells.get("RAMB18E1", 0) + 2 * cells.get("RAMB36E1", 0)
    lutram = sum(v for k, v in cells.items() if k.startswith("RAM") and "RAMB" not in k)
    return luts, ffs, dsp, bram, lutram


def main():
    parser = argparse.ArgumentParser(description=__doc__,
                                     formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("names", nargs="*", help="run only these tests")
    parser.add_argument("--list", action="store_true")
    parser.add_argument("--synth", action="store_true", help="also run Yosys synthesis")
    args = parser.parse_args()

    all_names = [t[0] for t in VERILOG_TESTS] + [t[0] for t in COMMAND_TESTS]
    if args.list:
        print("\n".join(all_names))
        return 0
    for name in args.names:
        if name not in all_names:
            print(f"ERROR: unknown test '{name}'")
            return 2

    LOGS.mkdir(parents=True, exist_ok=True)
    BUILD.mkdir(parents=True, exist_ok=True)

    # 1. Contract check
    contract = subprocess.run([sys.executable, str(ROOT / "contracts" / "check_contract.py")],
                              capture_output=True, text=True)
    print(contract.stdout.strip())
    if contract.returncode != 0:
        print("ERROR: the contract files differ from the agreed version.")
        return 1

    if VERILOG_TESTS:
        require("iverilog")
        require("vvp")

    tools = {
        "python": platform.python_version(),
        "iverilog": tool_version(["iverilog", "-V"]) if shutil.which("iverilog") else "not used",
    }

    # 2. Tests
    results = []
    selected = set(args.names) if args.names else None
    for test in VERILOG_TESTS:
        if selected and test[0] not in selected:
            continue
        passed, reason, output = run_verilog_test(test)
        results.append((test[0], passed, reason, output))
        print(f"{'PASS' if passed else 'FAIL'}  {test[0]}  {'' if passed else reason}")
    for test in COMMAND_TESTS:
        if selected and test[0] not in selected:
            continue
        passed, reason, output = run_command_test(test)
        results.append((test[0], passed, reason, output))
        print(f"{'PASS' if passed else 'FAIL'}  {test[0]}  {'' if passed else reason}")

    synth = run_synthesis() if args.synth else None
    if synth is not None:
        tools["yosys"] = tool_version(["yosys", "-V"])

    # 3. Summary report
    failed = [r for r in results if not r[1]]
    lines = [f"# {PACKAGE} - test summary", "",
             f"Run: {datetime.datetime.now().strftime('%Y-%m-%d %H:%M:%S')} on "
             f"{platform.system()} {platform.machine()}", ""]
    for tool, version in tools.items():
        lines.append(f"* {tool}: {version}")
    lines += ["", "| Test | Result | Details |", "|---|---|---|"]
    for name, passed, reason, output in results:
        pass_lines = [l.strip() for l in output.splitlines() if l.startswith("PASS ")]
        if passed and len(pass_lines) > 1:
            detail = f"{len(pass_lines)} runs passed; last: {pass_lines[-1]}"
        else:
            detail = pass_lines[-1] if (passed and pass_lines) else reason
        lines.append(f"| {name} | {'PASS' if passed else 'FAIL'} | {detail.replace('|', '/')} |")
    lines += ["", "## Coverage counters printed by the tests", ""]
    for name, passed, reason, output in results:
        covers = [l.strip() for l in output.splitlines() if l.strip().startswith("COVER")]
        if covers:
            lines.append(f"**{name}**")
            lines.append("")
            lines += [f"    {c}" for c in covers]
            lines.append("")
    if synth is not None:
        lines += ["## Unit synthesis (Yosys synth_xilinx, before place and route)", "",
                  "| Target | Top | LUTs | FFs | DSP48E1 | RAMB18 equiv. | LUTRAM cells |",
                  "|---|---|---|---|---|---|---|"]
        for name, top, ok, cells in synth:
            if ok:
                luts, ffs, dsp, bram, lutram = summarise_cells(cells)
                lines.append(f"| {name} | {top} | {luts} | {ffs} | {dsp} | {bram} | {lutram} |")
            else:
                lines.append(f"| {name} | {top} | synthesis failed | | | | |")
        lines += ["", "These are Yosys estimates for one module, not Vivado results "
                      "and not place-and-route timing."]
    lines += ["", f"**Overall: {'PASS' if not failed and results else 'FAIL'}** "
                  f"({len(results) - len(failed)}/{len(results)} tests passed)"]
    summary_name = "test_summary.md" if not args.names else "test_summary_partial.md"
    (ROOT / "reports" / summary_name).write_text("\n".join(lines) + "\n")

    if synth is not None and not all(ok for _, _, ok, _ in synth):
        print("ERROR: synthesis failed")
        return 1
    if failed or not results:
        print(f"OVERALL FAIL: {len(failed)} of {len(results)} tests failed")
        return 1
    print(f"OVERALL PASS: {len(results)} tests passed. Summary: reports/{summary_name}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
