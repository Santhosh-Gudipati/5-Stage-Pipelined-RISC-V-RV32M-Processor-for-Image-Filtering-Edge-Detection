// Synthesis-check helper only: an empty black box with the contract ports of
// g18_soc, so nexys_a7_top can be synthesised before the SoC exists.
(* blackbox *)
module g18_soc (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        uart_rx,
    output wire        uart_tx,
    output wire [13:0] soc_led
);
endmodule
