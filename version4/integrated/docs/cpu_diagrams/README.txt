Santhosh Gudipati — RV32IM CPU diagrams

The PNG diagrams cover the five-stage RV32IM CPU, its internal units, I/O,
forwarding, and control. Other team members' hardware appears only at the
external instruction/data-bus boundary.

Timing diagram: all 72 cycles of an actual Verilator execution, grouped into
two 36-cycle panels. Each column describes signals immediately BEFORE its
closing rising edge; that edge applies transfers/holds/flushes.

Environment: 25 MHz; synchronous instruction reads; 3 inserted wait cycles on
every data transaction; dbus_err=0. These waits are a deliberate stimulus, not
an assertion about production memory latency. All traces come from the original
CPU RTL; no CPU modification was made for this diagram.

PASS: 16 instructions retired. Final architectural checks include x6=585,
x7=597, x9=39, x13=51, x14=1; memory words 27 and 51; x8 and x15 remain 0.
Wrong-path instructions and the faulting EBREAK do not retire. Fault PC=0x48.

Evidence: trace.csv is the cycle trace, program.json maps instruction IDs to
assembly/PC/encoding, and simulation.log contains retirement and PASS results.
This is simulation evidence, not physical-board or Vivado validation.
