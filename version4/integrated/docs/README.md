# Current production documentation

- `STREAMING_ARCHITECTURE.md`: sequential reader, line buffers, pipeline and borders.
- `ASYNC_DRIVER.md`: lifecycle, ownership, elapsed timeout and recovery.
- `FIRMWARE.md`: production/example builds, initialization and provenance.
- `TESTING.md`, `PERFORMANCE.md`: executed tests and measurements.
- `TIMING_AND_BOARD.md`: physical timing/board acceptance still required.
- `CHANGED_FILES.md`, `UNCHANGED_FILES.md`: exact uploaded-baseline comparison.
- `DOCUMENTATION_AUDIT.md`: legacy/default/history classification.
- `UPGRADE_GUIDE.md`: Git staging and compatibility.
- `stream_preserved_sources.json`: current source/semantic preservation assertions.

`MUL_UPGRADE.md`, `original_sources.json`, `upgrade_preserved_sources.json` and
`diff_*.patch` are retained historical records from earlier upgrades. They are
not current unchanged-file manifests. Old copied full-code listings were
replaced with pointers to the actual source to prevent stale interfaces.
The standalone packages and imported reports have explicit historical scope.
