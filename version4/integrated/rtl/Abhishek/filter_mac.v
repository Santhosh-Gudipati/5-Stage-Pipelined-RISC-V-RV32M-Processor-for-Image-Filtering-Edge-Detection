// Legacy scalar MAC primitive: retained for standalone/reuse; the production
// streaming filter_datapath uses parallel products and a pipelined sum tree.
// =============================================================================
// filter_mac.v
// Group 18 - Filter datapath                       Owner: Themballi Abhishek
//
// One signed multiply-accumulate lane.
//
//   pixel    : unsigned 0..255
//   coeff    : signed  -128..127
//   product  : signed 17-bit  (range -32,640 .. 32,385)
//   acc      : signed 32-bit running sum
//
// On a valid tap:
//   first = 1 (tap 0) -> acc = product        (starts a new window)
//   first = 0         -> acc = acc + product
// Without a valid tap the accumulator keeps its value.
// The worst-case window sum is 9 x 255 x 128 = 293,760, far inside 32 bits.
// =============================================================================
`timescale 1ns / 1ps

module filter_mac (
    input  wire               clk,
    input  wire               rst_n,
    input  wire               valid,
    input  wire               first,
    input  wire        [7:0]  pixel,
    input  wire signed [7:0]  coeff,
    output reg  signed [31:0] acc
);

    // A zero is added on top so the unsigned pixel is treated as a
    // positive signed number (0..255) in the signed multiplication.
    wire signed [8:0]  pixel_signed = {1'b0, pixel};
    wire signed [16:0] product      = pixel_signed * coeff;

    // Sign-extend the product to the accumulator width.
    wire signed [31:0] product_wide = {{15{product[16]}}, product};

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            acc <= 32'sd0;
        end else if (valid) begin
            if (first)
                acc <= product_wide;
            else
                acc <= acc + product_wide;
        end
    end

endmodule
