# Srinivas — current integrated contribution context

Input, hardware and software image buffers are 64 KiB at 0x20000, 0x30000 and
0x40000. IMEM/DMEM stay 32 KiB. The new C driver provides start/poll/collect with
single ownership and elapsed-cycle timeout recovery. The UART benchmark keeps
the blocking API; a separate real-CPU async example demonstrates independent
DMEM work. Register behavior is preserved; its stale WIDTH/HEIGHT comments now
say 256. No DMA or interrupt/CSR support is added. See `../ASYNC_DRIVER.md`.
