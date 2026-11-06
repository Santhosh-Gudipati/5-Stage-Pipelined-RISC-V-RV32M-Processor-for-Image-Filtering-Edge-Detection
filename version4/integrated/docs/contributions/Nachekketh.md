# Nachekketh — current integrated contribution context

Production host images are 256×256 unsigned grayscale; uploads contain 65536
bytes and results contain two such images. UART commands, divider, board pins,
clock and reset remain as uploaded. Windows Vivado scripts retain proper Tcl
file lists and partial-project recovery. The test-only simulated host endpoint
still returns inverted placeholder images; its timing is not a measurement.
See `../../README.md` for current Tcl/CMD commands. Imported board reports do
not validate the new accelerator.
