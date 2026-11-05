> **IMPORTED LEGACY TEST REPORT.** Not rerun as part of this streaming
> delivery and not evidence for the current integrated accelerator.

# Santhosh_CPU - test summary

Run: 2026-10-19 12:53:16 on Linux x86_64

* python: 3.13.16
* iverilog: Icarus Verilog version 12.0 (stable) ()
* yosys: Yosys 0.33 (git sha1 2584903a060)

| Test | Result | Details |
|---|---|---|
| tb_cpu_muldiv | PASS | PASS tb_cpu_muldiv: 4768 vectors, exact latency, single-cycle done, kill and reset correct |
| tb_core_programs | PASS | 87 runs passed; last: PASS tb_core_programs: fault_load_then_illegal_use wait=3: 6 retirements, stop fault 1 and memory match the reference |
| tb_core_resets | PASS | 4 runs passed; last: PASS tb_core_programs: memory wait=1: 40 retirements, stop fault 6 and memory match the reference |
| iss_selfcheck | PASS | PASS iss_selfcheck: RV32M results match the specification examples |
| check_vectors | PASS | PASS check_vectors: 137 program/vector files reproduce exactly from the reference |
| mutation_check | PASS | PASS mutation_check: all 13 injected bugs were detected |

## Coverage counters printed by the tests

**tb_cpu_muldiv**

    COVER muldiv vectors=4768 mul=596 mulh=596 mulhsu=596 mulhu=596 div=596 divu=596 rem=596 remu=596 kill=1 reset=1

**tb_core_programs**

    COVER arith wait=0 retired=41 cycles=64 fwd_mem=1 fwd_wb=1 load_use=0 md_wait=0 mem_wait=0 redirects=0 id_hold=0 bus_errors=0 resets=0
    COVER arith md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER arith wait=1 retired=41 cycles=65 fwd_mem=1 fwd_wb=1 load_use=0 md_wait=0 mem_wait=1 redirects=0 id_hold=1 bus_errors=0 resets=0
    COVER arith md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER arith wait=2 retired=41 cycles=67 fwd_mem=1 fwd_wb=1 load_use=0 md_wait=0 mem_wait=3 redirects=0 id_hold=3 bus_errors=0 resets=0
    COVER arith md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER arith wait=3 retired=41 cycles=73 fwd_mem=1 fwd_wb=1 load_use=0 md_wait=0 mem_wait=9 redirects=0 id_hold=3 bus_errors=0 resets=0
    COVER arith md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER memory wait=0 retired=40 cycles=63 fwd_mem=9 fwd_wb=6 load_use=0 md_wait=0 mem_wait=0 redirects=0 id_hold=0 bus_errors=0 resets=0
    COVER memory md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER memory wait=1 retired=40 cycles=74 fwd_mem=9 fwd_wb=6 load_use=0 md_wait=0 mem_wait=11 redirects=0 id_hold=8 bus_errors=0 resets=0
    COVER memory md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER memory wait=2 retired=40 cycles=201 fwd_mem=9 fwd_wb=6 load_use=0 md_wait=0 mem_wait=138 redirects=0 id_hold=26 bus_errors=0 resets=0
    COVER memory md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER memory wait=3 retired=40 cycles=156 fwd_mem=9 fwd_wb=6 load_use=0 md_wait=0 mem_wait=93 redirects=0 id_hold=31 bus_errors=0 resets=0
    COVER memory md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER branches wait=0 retired=111 cycles=210 fwd_mem=37 fwd_wb=3 load_use=0 md_wait=0 mem_wait=0 redirects=38 id_hold=0 bus_errors=0 resets=0
    COVER branches md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER branches wait=1 retired=111 cycles=215 fwd_mem=37 fwd_wb=3 load_use=0 md_wait=0 mem_wait=5 redirects=38 id_hold=3 bus_errors=0 resets=0
    COVER branches md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER branches wait=2 retired=111 cycles=245 fwd_mem=37 fwd_wb=3 load_use=0 md_wait=0 mem_wait=35 redirects=38 id_hold=5 bus_errors=0 resets=0
    COVER branches md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER branches wait=3 retired=111 cycles=231 fwd_mem=37 fwd_wb=3 load_use=0 md_wait=0 mem_wait=21 redirects=38 id_hold=7 bus_errors=0 resets=0
    COVER branches md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER muldiv wait=0 retired=685 cycles=2862 fwd_mem=387 fwd_wb=258 load_use=0 md_wait=2153 mem_wait=0 redirects=1 id_hold=153 bus_errors=0 resets=0
    COVER muldiv md_starts mul=21 mulh=18 mulhsu=18 mulhu=19 div=20 divu=19 rem=20 remu=18
    COVER muldiv wait=1 retired=685 cycles=2938 fwd_mem=387 fwd_wb=258 load_use=0 md_wait=2153 mem_wait=76 redirects=1 id_hold=202 bus_errors=0 resets=0
    COVER muldiv md_starts mul=21 mulh=18 mulhsu=18 mulhu=19 div=20 divu=19 rem=20 remu=18
    COVER muldiv wait=2 retired=685 cycles=3291 fwd_mem=387 fwd_wb=258 load_use=0 md_wait=2153 mem_wait=429 redirects=1 id_hold=253 bus_errors=0 resets=0
    COVER muldiv md_starts mul=21 mulh=18 mulhsu=18 mulhu=19 div=20 divu=19 rem=20 remu=18
    COVER muldiv wait=3 retired=685 cycles=3297 fwd_mem=387 fwd_wb=258 load_use=0 md_wait=2153 mem_wait=435 redirects=1 id_hold=298 bus_errors=0 resets=0
    COVER muldiv md_starts mul=21 mulh=18 mulhsu=18 mulhu=19 div=20 divu=19 rem=20 remu=18
    COVER hazards wait=0 retired=60 cycles=103 fwd_mem=12 fwd_wb=16 load_use=8 md_wait=6 mem_wait=0 redirects=3 id_hold=10 bus_errors=0 resets=0
    COVER hazards md_starts mul=2 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER hazards wait=1 retired=60 cycles=114 fwd_mem=12 fwd_wb=16 load_use=9 md_wait=6 mem_wait=11 redirects=3 id_hold=14 bus_errors=0 resets=0
    COVER hazards md_starts mul=2 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER hazards wait=2 retired=60 cycles=218 fwd_mem=12 fwd_wb=16 load_use=27 md_wait=6 mem_wait=118 redirects=3 id_hold=17 bus_errors=0 resets=0
    COVER hazards md_starts mul=2 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER hazards wait=3 retired=60 cycles=172 fwd_mem=12 fwd_wb=16 load_use=23 md_wait=6 mem_wait=72 redirects=3 id_hold=20 bus_errors=0 resets=0
    COVER hazards md_starts mul=2 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER random wait=0 retired=4120 cycles=10384 fwd_mem=332 fwd_wb=414 load_use=252 md_wait=5653 mem_wait=0 redirects=168 id_hold=684 bus_errors=0 resets=0
    COVER random md_starts mul=57 mulh=50 mulhsu=60 mulhu=51 div=51 divu=50 rem=55 remu=58
    COVER random wait=1 retired=4120 cycles=10746 fwd_mem=332 fwd_wb=414 load_use=344 md_wait=5653 mem_wait=378 redirects=168 id_hold=800 bus_errors=0 resets=0
    COVER random md_starts mul=57 mulh=50 mulhsu=60 mulhu=51 div=51 divu=50 rem=55 remu=58
    COVER random wait=2 retired=4120 cycles=13133 fwd_mem=332 fwd_wb=415 load_use=1004 md_wait=5653 mem_wait=2845 redirects=168 id_hold=983 bus_errors=0 resets=0
    COVER random md_starts mul=57 mulh=50 mulhsu=60 mulhu=51 div=51 divu=50 rem=55 remu=58
    COVER random wait=3 retired=4120 cycles=13148 fwd_mem=332 fwd_wb=415 load_use=1008 md_wait=5653 mem_wait=2859 redirects=168 id_hold=1094 bus_errors=0 resets=0
    COVER random md_starts mul=57 mulh=50 mulhsu=60 mulhu=51 div=51 divu=50 rem=55 remu=58
    COVER fault_illegal_zero wait=0 retired=4 cycles=27 fwd_mem=2 fwd_wb=0 load_use=0 md_wait=0 mem_wait=0 redirects=0 id_hold=0 bus_errors=0 resets=0
    COVER fault_illegal_zero md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_illegal_zero wait=2 retired=4 cycles=27 fwd_mem=2 fwd_wb=0 load_use=0 md_wait=0 mem_wait=0 redirects=0 id_hold=0 bus_errors=0 resets=0
    COVER fault_illegal_zero md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_illegal_zero wait=3 retired=4 cycles=30 fwd_mem=2 fwd_wb=0 load_use=0 md_wait=0 mem_wait=3 redirects=0 id_hold=1 bus_errors=0 resets=0
    COVER fault_illegal_zero md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_illegal_funct7 wait=0 retired=4 cycles=27 fwd_mem=2 fwd_wb=1 load_use=0 md_wait=0 mem_wait=0 redirects=0 id_hold=0 bus_errors=0 resets=0
    COVER fault_illegal_funct7 md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_illegal_funct7 wait=2 retired=4 cycles=27 fwd_mem=2 fwd_wb=1 load_use=0 md_wait=0 mem_wait=0 redirects=0 id_hold=0 bus_errors=0 resets=0
    COVER fault_illegal_funct7 md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_illegal_funct7 wait=3 retired=4 cycles=30 fwd_mem=2 fwd_wb=1 load_use=0 md_wait=0 mem_wait=3 redirects=0 id_hold=1 bus_errors=0 resets=0
    COVER fault_illegal_funct7 md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_illegal_load wait=0 retired=4 cycles=27 fwd_mem=2 fwd_wb=1 load_use=0 md_wait=0 mem_wait=0 redirects=0 id_hold=0 bus_errors=0 resets=0
    COVER fault_illegal_load md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_illegal_load wait=2 retired=4 cycles=27 fwd_mem=2 fwd_wb=1 load_use=0 md_wait=0 mem_wait=0 redirects=0 id_hold=0 bus_errors=0 resets=0
    COVER fault_illegal_load md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_illegal_load wait=3 retired=4 cycles=30 fwd_mem=2 fwd_wb=1 load_use=0 md_wait=0 mem_wait=3 redirects=0 id_hold=1 bus_errors=0 resets=0
    COVER fault_illegal_load md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_illegal_branch wait=0 retired=4 cycles=27 fwd_mem=2 fwd_wb=0 load_use=0 md_wait=0 mem_wait=0 redirects=0 id_hold=0 bus_errors=0 resets=0
    COVER fault_illegal_branch md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_illegal_branch wait=2 retired=4 cycles=27 fwd_mem=2 fwd_wb=0 load_use=0 md_wait=0 mem_wait=0 redirects=0 id_hold=0 bus_errors=0 resets=0
    COVER fault_illegal_branch md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_illegal_branch wait=3 retired=4 cycles=30 fwd_mem=2 fwd_wb=0 load_use=0 md_wait=0 mem_wait=3 redirects=0 id_hold=1 bus_errors=0 resets=0
    COVER fault_illegal_branch md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_illegal_csr wait=0 retired=4 cycles=27 fwd_mem=2 fwd_wb=1 load_use=0 md_wait=0 mem_wait=0 redirects=0 id_hold=0 bus_errors=0 resets=0
    COVER fault_illegal_csr md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_illegal_csr wait=2 retired=4 cycles=27 fwd_mem=2 fwd_wb=1 load_use=0 md_wait=0 mem_wait=0 redirects=0 id_hold=0 bus_errors=0 resets=0
    COVER fault_illegal_csr md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_illegal_csr wait=3 retired=4 cycles=30 fwd_mem=2 fwd_wb=1 load_use=0 md_wait=0 mem_wait=3 redirects=0 id_hold=1 bus_errors=0 resets=0
    COVER fault_illegal_csr md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_illegal_fencei wait=0 retired=4 cycles=27 fwd_mem=2 fwd_wb=0 load_use=0 md_wait=0 mem_wait=0 redirects=0 id_hold=0 bus_errors=0 resets=0
    COVER fault_illegal_fencei md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_illegal_fencei wait=2 retired=4 cycles=27 fwd_mem=2 fwd_wb=0 load_use=0 md_wait=0 mem_wait=0 redirects=0 id_hold=0 bus_errors=0 resets=0
    COVER fault_illegal_fencei md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_illegal_fencei wait=3 retired=4 cycles=30 fwd_mem=2 fwd_wb=0 load_use=0 md_wait=0 mem_wait=3 redirects=0 id_hold=1 bus_errors=0 resets=0
    COVER fault_illegal_fencei md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_illegal_slli wait=0 retired=4 cycles=27 fwd_mem=2 fwd_wb=1 load_use=0 md_wait=0 mem_wait=0 redirects=0 id_hold=0 bus_errors=0 resets=0
    COVER fault_illegal_slli md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_illegal_slli wait=2 retired=4 cycles=27 fwd_mem=2 fwd_wb=1 load_use=0 md_wait=0 mem_wait=0 redirects=0 id_hold=0 bus_errors=0 resets=0
    COVER fault_illegal_slli md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_illegal_slli wait=3 retired=4 cycles=30 fwd_mem=2 fwd_wb=1 load_use=0 md_wait=0 mem_wait=3 redirects=0 id_hold=1 bus_errors=0 resets=0
    COVER fault_illegal_slli md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_ecall wait=0 retired=4 cycles=27 fwd_mem=2 fwd_wb=0 load_use=0 md_wait=0 mem_wait=0 redirects=0 id_hold=0 bus_errors=0 resets=0
    COVER fault_ecall md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_ecall wait=2 retired=4 cycles=27 fwd_mem=2 fwd_wb=0 load_use=0 md_wait=0 mem_wait=0 redirects=0 id_hold=0 bus_errors=0 resets=0
    COVER fault_ecall md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_ecall wait=3 retired=4 cycles=30 fwd_mem=2 fwd_wb=0 load_use=0 md_wait=0 mem_wait=3 redirects=0 id_hold=1 bus_errors=0 resets=0
    COVER fault_ecall md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_ebreak wait=0 retired=4 cycles=27 fwd_mem=2 fwd_wb=1 load_use=0 md_wait=0 mem_wait=0 redirects=0 id_hold=0 bus_errors=0 resets=0
    COVER fault_ebreak md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_ebreak wait=2 retired=4 cycles=27 fwd_mem=2 fwd_wb=1 load_use=0 md_wait=0 mem_wait=0 redirects=0 id_hold=0 bus_errors=0 resets=0
    COVER fault_ebreak md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_ebreak wait=3 retired=4 cycles=30 fwd_mem=2 fwd_wb=1 load_use=0 md_wait=0 mem_wait=3 redirects=0 id_hold=1 bus_errors=0 resets=0
    COVER fault_ebreak md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_misaligned_lw wait=0 retired=4 cycles=27 fwd_mem=2 fwd_wb=0 load_use=0 md_wait=0 mem_wait=0 redirects=0 id_hold=0 bus_errors=0 resets=0
    COVER fault_misaligned_lw md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_misaligned_lw wait=2 retired=4 cycles=27 fwd_mem=2 fwd_wb=0 load_use=0 md_wait=0 mem_wait=0 redirects=0 id_hold=0 bus_errors=0 resets=0
    COVER fault_misaligned_lw md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_misaligned_lw wait=3 retired=4 cycles=30 fwd_mem=2 fwd_wb=0 load_use=0 md_wait=0 mem_wait=3 redirects=0 id_hold=1 bus_errors=0 resets=0
    COVER fault_misaligned_lw md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_misaligned_lh wait=0 retired=4 cycles=27 fwd_mem=2 fwd_wb=1 load_use=0 md_wait=0 mem_wait=0 redirects=0 id_hold=0 bus_errors=0 resets=0
    COVER fault_misaligned_lh md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_misaligned_lh wait=2 retired=4 cycles=27 fwd_mem=2 fwd_wb=1 load_use=0 md_wait=0 mem_wait=0 redirects=0 id_hold=0 bus_errors=0 resets=0
    COVER fault_misaligned_lh md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_misaligned_lh wait=3 retired=4 cycles=30 fwd_mem=2 fwd_wb=1 load_use=0 md_wait=0 mem_wait=3 redirects=0 id_hold=1 bus_errors=0 resets=0
    COVER fault_misaligned_lh md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_misaligned_sw wait=0 retired=4 cycles=27 fwd_mem=2 fwd_wb=1 load_use=0 md_wait=0 mem_wait=0 redirects=0 id_hold=0 bus_errors=0 resets=0
    COVER fault_misaligned_sw md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_misaligned_sw wait=2 retired=4 cycles=27 fwd_mem=2 fwd_wb=1 load_use=0 md_wait=0 mem_wait=0 redirects=0 id_hold=0 bus_errors=0 resets=0
    COVER fault_misaligned_sw md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_misaligned_sw wait=3 retired=4 cycles=30 fwd_mem=2 fwd_wb=1 load_use=0 md_wait=0 mem_wait=3 redirects=0 id_hold=1 bus_errors=0 resets=0
    COVER fault_misaligned_sw md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_misaligned_sh wait=0 retired=4 cycles=27 fwd_mem=2 fwd_wb=1 load_use=0 md_wait=0 mem_wait=0 redirects=0 id_hold=0 bus_errors=0 resets=0
    COVER fault_misaligned_sh md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_misaligned_sh wait=2 retired=4 cycles=27 fwd_mem=2 fwd_wb=1 load_use=0 md_wait=0 mem_wait=0 redirects=0 id_hold=0 bus_errors=0 resets=0
    COVER fault_misaligned_sh md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_misaligned_sh wait=3 retired=4 cycles=30 fwd_mem=2 fwd_wb=1 load_use=0 md_wait=0 mem_wait=3 redirects=0 id_hold=1 bus_errors=0 resets=0
    COVER fault_misaligned_sh md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_misaligned_jalr wait=0 retired=6 cycles=29 fwd_mem=4 fwd_wb=0 load_use=0 md_wait=0 mem_wait=0 redirects=0 id_hold=0 bus_errors=0 resets=0
    COVER fault_misaligned_jalr md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_misaligned_jalr wait=2 retired=6 cycles=29 fwd_mem=4 fwd_wb=0 load_use=0 md_wait=0 mem_wait=0 redirects=0 id_hold=0 bus_errors=0 resets=0
    COVER fault_misaligned_jalr md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_misaligned_jalr wait=3 retired=6 cycles=32 fwd_mem=4 fwd_wb=0 load_use=0 md_wait=0 mem_wait=3 redirects=0 id_hold=1 bus_errors=0 resets=0
    COVER fault_misaligned_jalr md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_misaligned_branch wait=0 retired=4 cycles=27 fwd_mem=2 fwd_wb=0 load_use=0 md_wait=0 mem_wait=0 redirects=0 id_hold=0 bus_errors=0 resets=0
    COVER fault_misaligned_branch md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_misaligned_branch wait=2 retired=4 cycles=27 fwd_mem=2 fwd_wb=0 load_use=0 md_wait=0 mem_wait=0 redirects=0 id_hold=0 bus_errors=0 resets=0
    COVER fault_misaligned_branch md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_misaligned_branch wait=3 retired=4 cycles=30 fwd_mem=2 fwd_wb=0 load_use=0 md_wait=0 mem_wait=3 redirects=0 id_hold=1 bus_errors=0 resets=0
    COVER fault_misaligned_branch md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_misaligned_jal wait=0 retired=4 cycles=27 fwd_mem=2 fwd_wb=0 load_use=0 md_wait=0 mem_wait=0 redirects=0 id_hold=0 bus_errors=0 resets=0
    COVER fault_misaligned_jal md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_misaligned_jal wait=2 retired=4 cycles=27 fwd_mem=2 fwd_wb=0 load_use=0 md_wait=0 mem_wait=0 redirects=0 id_hold=0 bus_errors=0 resets=0
    COVER fault_misaligned_jal md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_misaligned_jal wait=3 retired=4 cycles=30 fwd_mem=2 fwd_wb=0 load_use=0 md_wait=0 mem_wait=3 redirects=0 id_hold=1 bus_errors=0 resets=0
    COVER fault_misaligned_jal md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_bus_load wait=0 retired=5 cycles=28 fwd_mem=3 fwd_wb=0 load_use=0 md_wait=0 mem_wait=0 redirects=0 id_hold=0 bus_errors=1 resets=0
    COVER fault_bus_load md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_bus_load wait=2 retired=5 cycles=29 fwd_mem=3 fwd_wb=0 load_use=0 md_wait=0 mem_wait=1 redirects=0 id_hold=1 bus_errors=1 resets=0
    COVER fault_bus_load md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_bus_load wait=3 retired=5 cycles=34 fwd_mem=3 fwd_wb=0 load_use=0 md_wait=0 mem_wait=6 redirects=0 id_hold=2 bus_errors=1 resets=0
    COVER fault_bus_load md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_bus_store wait=0 retired=5 cycles=28 fwd_mem=3 fwd_wb=0 load_use=0 md_wait=0 mem_wait=0 redirects=0 id_hold=0 bus_errors=1 resets=0
    COVER fault_bus_store md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_bus_store wait=2 retired=5 cycles=29 fwd_mem=3 fwd_wb=0 load_use=0 md_wait=0 mem_wait=1 redirects=0 id_hold=1 bus_errors=1 resets=0
    COVER fault_bus_store md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_bus_store wait=3 retired=5 cycles=34 fwd_mem=3 fwd_wb=0 load_use=0 md_wait=0 mem_wait=6 redirects=0 id_hold=2 bus_errors=1 resets=0
    COVER fault_bus_store md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_bus_after_div wait=0 retired=7 cycles=64 fwd_mem=2 fwd_wb=1 load_use=0 md_wait=34 mem_wait=0 redirects=0 id_hold=1 bus_errors=1 resets=0
    COVER fault_bus_after_div md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=1 divu=0 rem=0 remu=0
    COVER fault_bus_after_div wait=2 retired=7 cycles=64 fwd_mem=2 fwd_wb=1 load_use=0 md_wait=34 mem_wait=0 redirects=0 id_hold=1 bus_errors=1 resets=0
    COVER fault_bus_after_div md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=1 divu=0 rem=0 remu=0
    COVER fault_bus_after_div wait=3 retired=7 cycles=70 fwd_mem=2 fwd_wb=1 load_use=0 md_wait=34 mem_wait=6 redirects=0 id_hold=3 bus_errors=1 resets=0
    COVER fault_bus_after_div md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=1 divu=0 rem=0 remu=0
    COVER fault_illegal_after_load wait=0 retired=5 cycles=28 fwd_mem=2 fwd_wb=0 load_use=0 md_wait=0 mem_wait=0 redirects=0 id_hold=0 bus_errors=0 resets=0
    COVER fault_illegal_after_load md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_illegal_after_load wait=2 retired=5 cycles=30 fwd_mem=2 fwd_wb=0 load_use=0 md_wait=0 mem_wait=2 redirects=0 id_hold=1 bus_errors=0 resets=0
    COVER fault_illegal_after_load md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_illegal_after_load wait=3 retired=5 cycles=34 fwd_mem=2 fwd_wb=0 load_use=0 md_wait=0 mem_wait=6 redirects=0 id_hold=2 bus_errors=0 resets=0
    COVER fault_illegal_after_load md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_load_then_illegal_use wait=0 retired=6 cycles=30 fwd_mem=2 fwd_wb=1 load_use=1 md_wait=0 mem_wait=0 redirects=0 id_hold=1 bus_errors=0 resets=0
    COVER fault_load_then_illegal_use md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_load_then_illegal_use wait=2 retired=6 cycles=32 fwd_mem=2 fwd_wb=1 load_use=1 md_wait=0 mem_wait=2 redirects=0 id_hold=1 bus_errors=0 resets=0
    COVER fault_load_then_illegal_use md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER fault_load_then_illegal_use wait=3 retired=6 cycles=36 fwd_mem=2 fwd_wb=1 load_use=4 md_wait=0 mem_wait=6 redirects=0 id_hold=1 bus_errors=0 resets=0
    COVER fault_load_then_illegal_use md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0

**tb_core_resets**

    COVER random wait=1 retired=4120 cycles=10974 fwd_mem=427 fwd_wb=415 load_use=349 md_wait=5657 mem_wait=407 redirects=169 id_hold=814 bus_errors=0 resets=3
    COVER random md_starts mul=57 mulh=50 mulhsu=60 mulhu=51 div=51 divu=50 rem=55 remu=59
    COVER muldiv wait=1 retired=685 cycles=2992 fwd_mem=413 fwd_wb=271 load_use=0 md_wait=2177 mem_wait=54 redirects=1 id_hold=203 bus_errors=0 resets=3
    COVER muldiv md_starts mul=29 mulh=18 mulhsu=18 mulhu=19 div=20 divu=19 rem=20 remu=18
    COVER hazards wait=1 retired=60 cycles=255 fwd_mem=40 fwd_wb=43 load_use=28 md_wait=12 mem_wait=23 redirects=7 id_hold=32 bus_errors=0 resets=3
    COVER hazards md_starts mul=4 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0
    COVER memory wait=1 retired=40 cycles=198 fwd_mem=30 fwd_wb=18 load_use=0 md_wait=0 mem_wait=38 redirects=0 id_hold=28 bus_errors=0 resets=3
    COVER memory md_starts mul=0 mulh=0 mulhsu=0 mulhu=0 div=0 divu=0 rem=0 remu=0

## Unit synthesis (Yosys synth_xilinx, before place and route)

| Target | Top | LUTs | FFs | DSP48E1 | RAMB18 equiv. | LUTRAM cells |
|---|---|---|---|---|---|---|
| rv32im_core | rv32im_core | 1679 | 904 | 4 | 0 | 12 |
| cpu_muldiv | cpu_muldiv | 386 | 272 | 4 | 0 | 0 |

These are Yosys estimates for one module, not Vivado results and not place-and-route timing.

**Overall: PASS** (6/6 tests passed)
