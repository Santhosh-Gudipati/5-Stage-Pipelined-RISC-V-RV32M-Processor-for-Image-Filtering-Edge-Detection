# Current upgrade and Git guide

This delivery is the **streaming/nonblocking** upgrade of the uploaded 256×256
one-cycle-MUL project. Geometry and CPU multiplication are already in the baseline.
The earlier geometry/MUL work is historical; see `MUL_UPGRADE.md` only for that
prior multiplier explanation.

Read `STREAMING_ARCHITECTURE.md` for old/new schedules, ports, pipeline, border
alignment and reset behavior; `ASYNC_DRIVER.md` for ownership, timeout-unit change
and blocking compatibility; `PERFORMANCE.md` for measured comparisons.
`FIRMWARE.md` explains both rebuilt ELF/initialization sets. Exact commands are
in `../README.md`; test scope and limitations are in `TESTING.md`.

`CHANGED_FILES.md` is generated from a byte comparison with the uploaded ZIP and
explains every added/modified file. The changed-files archive preserves repository
paths, with its application/verification helper outside the payload tree. The
complete archive excludes only metadata/tool caches listed in its manifest.

Suggested commits are recorded as exact staging lists in `commit_driver.txt`
and `commit_streaming.txt`. A single intermediate driver commit is intended to
work with the uploaded folded accelerator. Final regression reports and rebuilt
example firmware belong to the streaming/integration commit; regenerate firmware
when testing the intermediate commit rather than using final timing expectations.
Do not stage old imported reports as new synthesis evidence. Use `git diff --check`
and review the exact list before committing. No remote Git operation is performed.
