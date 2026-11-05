// =============================================================================
// imem_model.v                           *** SIMULATION-ONLY MODEL ***
// Group 18 - processor tests                              Owner: Gudipati Santhosh
//
// Behavioural instruction memory for contract 2.1: 8192 words (32 KiB),
// data valid in the cycle after ibus_req. In a cycle that does NOT follow a
// request the output is a random word, so a processor that relies on the
// old value being held is caught. Addresses beyond the memory read 0.
// =============================================================================
`timescale 1ns / 1ps

module imem_model #(
    parameter SEED = 11
) (
    input  wire        clk,
    input  wire        ibus_req,
    input  wire [31:0] ibus_addr,
    output reg  [31:0] ibus_rdata
);

    reg [31:0] rom [0:8191];
    integer    seed = SEED;
    integer    fetches = 0;
    integer    i;

    initial begin
        for (i = 0; i < 8192; i = i + 1)
            rom[i] = 32'd0;
    end

    always @(posedge clk) begin
        if (ibus_req) begin
            if (ibus_addr[1:0] != 2'b00)
                $fatal(1, "FAIL imem_model: misaligned fetch address %h", ibus_addr);
            ibus_rdata <= (ibus_addr < 32'h8000) ? rom[ibus_addr[14:2]] : 32'd0;
            fetches     = fetches + 1;
        end else begin
            ibus_rdata <= $random(seed);          // not valid: garbage
        end
    end

endmodule
