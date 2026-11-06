# Nonblocking driver lifecycle

The software driver is C running on the existing RV32IM CPU. Implementing its
API in Verilog would mean replacing software with another hardware controller;
that would not preserve `accel_run` or the existing firmware. All added hardware
is Verilog. No DMA, interrupt, CSR, WFI or custom instruction is introduced.

| Call | Behavior |
|---|---|
| `accel_start(config, timeout_cycles)` | Validate; refuse an existing owner or busy device; clear old flags; configure; issue START; return immediately |
| `accel_poll()` | At most one STATUS sample, no waiting loop; return IN_PROGRESS, OK or a latched error |
| `accel_collect(&timing)` | At most one poll; return IN_PROGRESS if hardware still busy; otherwise copy timing, clear flags, release ownership and return outcome |
| `accel_run(config, timeout_cycles, &timing)` | Existing blocking function signature implemented with start/poll/collect |
| `accel_configure(config)` | Retained configuration API; refuses software ownership or busy hardware |

One bare-metal software owner exists globally. The API is single-threaded and
non-reentrant; callers must not access control/configuration registers behind
its back. A completed but uncollected operation is still owned, so repeated
start/configure cannot overwrite its result. Successful collection consumes the
operation; another poll/collect returns STATE. Null/bad configuration, invalid
shift/threshold, a null timing pointer and excessive timeout values are rejected.
A null collection pointer leaves ownership available for retry.

`ACCEL_OK=0`, BUSY=1, CONFIG=2, TIMEOUT=3 retain their old codes. IN_PROGRESS=4
and STATE=5 are added. Poll OK means completion observed, not collection done.
STATUS.ERROR has precedence over a timeout; it may be reported while the frame
continues. If the device unexpectedly becomes idle without DONE/ERROR, STATE
is reported, allowing safe collection/release without pretending a result exists.

## Timeout and recovery

The old second argument counted polling iterations. It now counts elapsed
**system clocks**, starting before configuration. Existing callers compile
unchanged, but their intended timeout budget must be reviewed. `measure.c`
uses 2,000,000 cycles = 80 ms at 25 MHz. Zero disables timeout. Nonzero budgets
must be at most `0x7fffffff`; callers must poll at least once per 2³¹ clocks
while active. Unsigned subtraction handles a 32-bit counter rollover within
this observation bound. Multiple unseen wraps cannot be detected. Do not reset
the free-running counter during an operation.

A completion already visible on a deadline poll wins over a newly detected
timeout. Once a timeout has been reported, late completion retains TIMEOUT as
the outcome. **A software timeout does not abort hardware, release image locks,
or release driver ownership.** Keep polling and call collect until hardware
is idle. Collection then returns the latched failure and releases ownership.
If hardware never becomes idle, reset the entire SoC; there is no abort register.
Do not initialize another software context and start a second operation.

The blocking wrapper returns promptly on timeout/error while BUSY, leaving the
same global ownership for this recovery path. It never waits indefinitely to
hide the timeout. On a normal successful operation it collects before returning.
This is a source-compatible API with deliberately corrected timeout units and
explicit recovery semantics, not identical old timeout behavior.

## Timing and useful work

`hardware_cycles` is the CYCLES register. `path_cycles` spans before configure
to the first observed terminal idle; delayed polling includes caller work and
observation delay. `check_cycles` sums counter deltas around each STATUS sample,
excluding work between calls and call/prologue/epilogue/most bookkeeping costs;
it is an instrumentation span, **not all CPU cycles consumed by the driver**.
`poll_count` counts those samples. `wait_cycles` is the blocking wrapper's loop
span; it is zero for asynchronous use. Timing is collected only at terminal idle.

The normal UART benchmark still computes software output first, then calls the
blocking wrapper and compares/downloads the two results. It has no newly invented
independent task, so exposing an API is not claimed to accelerate that benchmark.
`firmware/examples/async_main.c` is a separate reproducible demonstration: it
performs volatile DMEM scratch calculations between short polls, then collects.
The real-CPU `tb_async` test verifies progress while BUSY, no locked-buffer
accesses, exact output contents and timing. It uses a separate ELF/IMEM/DMEM set;
it is not the production UART firmware staged into a board bitstream.

Never read/write IMG_IN or IMG_HW while BUSY: their CPU ports deliberately wait.
Independent DMEM and IMG_SW work is permitted. Computing another software filter
from the locked input is not independent work. Standard UART commands and RES1
fields are unchanged; the extra diagnostic timing fields are not sent over UART.
