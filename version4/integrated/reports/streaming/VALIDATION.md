# Current release validation

- Actual authoritative-upload inspection; production geometry/ISA/map confirmed.
- Both real firmware variants rebuilt with Zig 0.13.0 targeting only supported RV32IM.
- 70/70 batches/configurations passing; 65 HDL executions with 32,279,007 checks.
- 71 complete independently checked stress frames, all borders/order/timing verified.
- Real CPU asynchronous progress and complete production UART upload/download.
- 191 retained + 94 async native assertions; 21 host tests, no skips.
- Independent old goldens reproduced; arithmetic image fixtures preserved.
- 9 headless Tcl tests preserve space paths and partial-project recovery.
- 48 byte-protected sources and four comment-only RTL primitives audited.
- Production and example ELF, initialization files and source hashes agree.

Exact commands: build_firmware.py --zig; build_firmware.py --zig --example async;
run_all.py (all invoked with python3 from integrated/). Full outputs are in
complete_run.log and ../*_actual.log, with per-HDL logs in ../executed/.

A preliminary GCC precompiled-header build failed. Its diagnostic is retained;
the launcher disables compiler-specific PCH inclusion and the entire suite then
passed. This was not counted as an RTL pass.

No vendor synthesis/routing/resource/bitstream/physical board result is claimed.
Archive CRC, required files, SHA-256 contents and baseline+changes reconstruction
are independently checked by the packaging workflow; its final report accompanies
the archives. No generated cache or Git metadata is included.
