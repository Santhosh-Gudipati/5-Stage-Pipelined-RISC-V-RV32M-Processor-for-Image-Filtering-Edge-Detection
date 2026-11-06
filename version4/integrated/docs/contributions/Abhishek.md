# Abhishek — current integrated contribution context

The current production filter uses parallel products and pipelined sum trees,
not the old serial two-MAC schedule. Gx/Gy are simultaneous; Gaussian/sharpen/
custom/Sobel postprocessing remains identical. The scalar MAC primitive is
retained for legacy reuse; kernel ROM and postprocessor arithmetic are retained.
See `../STREAMING_ARCHITECTURE.md` and `../TESTING.md`. Older standalone reports
or imported image captures do not establish FPGA success for this architecture.
