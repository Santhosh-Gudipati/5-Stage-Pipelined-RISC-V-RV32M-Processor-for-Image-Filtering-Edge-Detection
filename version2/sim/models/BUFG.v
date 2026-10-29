// =============================================================================
// BUFG.v                                *** SIMULATION-ONLY MODEL ***
// Group 18 - board test support                      Owner: Ambati N Nachekketh
// Behavioural stand-in for the Xilinx global clock buffer (wire).
// =============================================================================
`timescale 1ps / 1ps

module BUFG (
    input  wire I,
    output wire O
);
    assign O = I;
endmodule
