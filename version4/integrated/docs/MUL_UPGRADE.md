# Historical CPU multiplier upgrade (already present in this upload)

This file documents the earlier multiplier change. The current streaming upgrade
does not modify CPU MUL/DIV. References to “uploaded”, “new” or “Commit 1” below
refer only to that earlier 64×64-to-256×256 upgrade, not this delivery.

# Commit 1: one-cycle CPU multiplication

The uploaded multiplier took three registered operation cycles, not 32:

1. In `S_IDLE`, accept `start`, capture signed/zero-extended 33-bit operands and enter `S_MUL`.
2. In `S_MUL`, register the 66-bit parallel product and enter `S_MUL_WB`.
3. In `S_MUL_WB`, select low/high 32 bits, register `result`, assert `done` and return idle.

The divider has 32 restoring-division steps plus acceptance and final writeback:
34 cycles for ordinary DIV/REM, one for zero-divisor and signed-overflow cases.

The new implementation computes the same signed 33x33 product combinationally
and registers the selected 32-bit result with `done` on the accepting edge.
The `S_MUL` and `S_MUL_WB` states and intermediate operand/product registers
are removed. `kill` still has priority; division logic is retained.

| Instruction | Operand A | Operand B | Returned product bits |
|---|---|---|---|
| MUL | zero-extended | zero-extended | 31:0 (signedness cannot change the low word) |
| MULH | sign-extended | sign-extended | 63:32 |
| MULHSU | sign-extended | zero-extended | 63:32 |
| MULHU | zero-extended | zero-extended | 63:32 |

No new instruction or MAC instruction is introduced. The CPU pipeline,
forwarding, decoder and hazards are untouched. The separate filter MAC RTL
is untouched. A CPU software multiply/add sequence simply spends fewer
cycles waiting for its multiply result.

This is **one registered operation cycle**, including the accepting edge,
not CPI=1 for the whole processor. The existing EX handshake observes the
registered `done` on its next edge. The result remains available until the
next completion/reset; no multiply wait state is entered and `busy` stays low.
Back-to-back accepted requests may produce consecutive high `done` cycles,
each belonging to a distinct completed operation.

The tradeoff is a longer combinational path from forwarded CPU operands to
the result register. A synthesis tool can infer DSPs/logic from `*`; exact DSP
mapping, resource use and the achievable clock require synthesis and routing.
This task does not claim new FPGA timing closure.

From the repository's `integrated/` directory:

```sh
python3 -m pip install verilator==5.48.0
python3 scripts/run_tests.py muldiv filter cpu system
```

The integrated multiplier regression checks all 4,768 original arithmetic
vectors, exact 1/34/1 cycle latencies, pulse/result behavior, changed input pins,
kill priority, consecutive multiplications, start during division and reset.
The standalone multiplier bench is updated to expect one cycle too.

Measured on the same uploaded 64x64 firmware/image/custom-kernel test:
software 357,319 -> 288,127 clocks; accelerator 46,632 -> 46,632;
accelerator path 46,695 -> 46,695; mismatches 0 -> 0.
That is 19.36% fewer software clocks (about 1.24x). It is not a 3x whole-program speedup.

[Official RV32M instruction semantics](https://docs.riscv.org/reference/isa/v20240411/unpriv/m-st-ext.html)
are unchanged. The existing 5-stage pipeline and memory interface still govern
instruction issue, forwarding, retirement and bus-wait timing.
