# Gowtham — current integrated contribution context

Production images are 256×256 (65536 bytes). The sequential controller reads
each byte once, uses `stream_window` with two synchronous 256-byte row memories,
and writes every output in order. Measured BUSY duration is 65802 clocks; DONE
is latched with the final write. There is no interrupt signal. Image CPU locks
and memory map are preserved. `neighbor_addr` remains a legacy reusable/tested
primitive but is not used by the new controller. See `../STREAMING_ARCHITECTURE.md`.
