// =============================================================================
// MMCME2_BASE.v                         *** SIMULATION-ONLY MODEL ***
// Group 18 - board test support                      Owner: Ambati N Nachekketh
//
// Tiny behavioural stand-in for the Xilinx MMCME2_BASE primitive, so the
// board top can be simulated with Icarus. Only the features used by
// nexys_a7_top are modelled: CLKOUT0 frequency and LOCKED after a delay.
// Never add this file to Vivado (Vivado uses the real primitive).
// =============================================================================
`timescale 1ps / 1ps

module MMCME2_BASE #(
    parameter real    CLKIN1_PERIOD    = 10.0,
    parameter integer DIVCLK_DIVIDE    = 1,
    parameter real    CLKFBOUT_MULT_F  = 10.0,
    parameter real    CLKOUT0_DIVIDE_F = 40.0,
    parameter         STARTUP_WAIT     = "FALSE"
) (
    input  wire CLKIN1,
    input  wire CLKFBIN,
    output wire CLKFBOUT,
    output reg  CLKOUT0,
    output reg  LOCKED,
    input  wire PWRDWN,
    input  wire RST
);

    // Output period in picoseconds.
    localparam real OUT_PERIOD_PS = CLKIN1_PERIOD * 1000.0 * DIVCLK_DIVIDE *
                                    CLKOUT0_DIVIDE_F / CLKFBOUT_MULT_F;
    localparam integer LOCK_INPUT_CYCLES = 50;

    assign CLKFBOUT = CLKIN1;

    integer input_cycles = 0;

    initial begin
        CLKOUT0 = 1'b0;
        LOCKED  = 1'b0;
    end

    always @(posedge CLKIN1 or posedge RST) begin
        if (RST) begin
            input_cycles <= 0;
            LOCKED       <= 1'b0;
        end else if (input_cycles < LOCK_INPUT_CYCLES) begin
            input_cycles <= input_cycles + 1;
        end else begin
            LOCKED <= 1'b1;
        end
    end

    always begin
        #(OUT_PERIOD_PS / 2.0) CLKOUT0 = ~CLKOUT0;
    end

endmodule
