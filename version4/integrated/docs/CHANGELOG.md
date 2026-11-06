# Streaming/nonblocking change log — 5 Nov 2026

- Added bounded nonblocking start/poll/collect software lifecycle with ownership,
  sticky flag handling, wrap-safe elapsed timeout, late-result recovery and
  compatible blocking entry point. Timeout units deliberately change to cycles.
- Replaced folded neighbor scheduling with one sequential input read per clock,
  two synchronous row memories, a complete sliding window, parallel arithmetic
  and six registered stages. Output order, borders and all filter math retained.
- Preserved CPU/MUL/DIV, map/register/serial behavior and board clock/pins.
- Rebuilt production and separate asynchronous-example firmware and memory files.
- Added independent pipeline/window/frame/driver/real-CPU tests and timing markers.
- Preserved Windows Tcl list/path fixes and restored the missing path regression.
- Audited comments, contracts, READMEs, contributions, source snapshots and claims.

Exact files and commit groups: `CHANGED_FILES.md`. Older records in `reports/upgrade`
refer to the earlier geometry/MUL delivery, not current streaming results.
