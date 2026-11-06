# Current source locations

The former embedded source listing described an obsolete integration and is
superseded by the actual files. Do not copy code from an earlier listing.

| Function | Current source |
|---|---|
| Async software lifecycle | `../firmware/src/accel_driver.c`, `../firmware/include/accel_driver.h` |
| Sequential frame control | `../rtl/Gowtham/frame_controller.v` |
| Synchronous line buffers/window | `../rtl/Gowtham/stream_window.v` |
| Parallel arithmetic pipeline | `../rtl/Abhishek/filter_datapath.v` |
| SoC connections | `../rtl/g18_fabric.v` |
| Exact complete change list | `CHANGED_FILES.md` |

The full and changed-files ZIPs contain the complete current code for review.
