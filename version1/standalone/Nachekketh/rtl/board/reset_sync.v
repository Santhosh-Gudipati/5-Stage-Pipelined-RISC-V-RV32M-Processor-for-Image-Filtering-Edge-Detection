// =============================================================================
// reset_sync.v
// Group 18 - Board support                           Owner: Ambati N Nachekketh
//
// Makes the system reset (contract section 1):
//   - asserted at once (asynchronously) while reset_request = 1,
//   - released synchronously, STAGES clock edges after reset_request = 0.
// =============================================================================
`timescale 1ns / 1ps

module reset_sync #(
    parameter STAGES = 3
) (
    input  wire clk,
    input  wire reset_request,       // 1 = hold the system in reset
    output wire rst_n
);

    (* ASYNC_REG = "TRUE" *) reg [STAGES-1:0] chain;

    always @(posedge clk or posedge reset_request) begin
        if (reset_request)
            chain <= {STAGES{1'b0}};
        else
            chain <= {chain[STAGES-2:0], 1'b1};
    end

    assign rst_n = chain[STAGES-1];

endmodule
