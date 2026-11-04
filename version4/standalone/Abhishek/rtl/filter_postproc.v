// =============================================================================
// filter_postproc.v
// Group 18 - Filter datapath                       Owner: Themballi Abhishek
//
// Turns the finished window sums into one 8-bit output pixel
// (contract section 5.4). Purely combinational.
//
//   Gaussian : clamp(S >>> 4)            (cfg_shift is ignored)
//   Sharpen  : clamp(S >>> cfg_shift)
//   Custom   : clamp(S >>> cfg_shift)
//   Sobel    : (|Gx| + |Gy| >= cfg_threshold) ? 255 : 0
//
// ">>>" on a signed value is an arithmetic shift: the sign bit is copied in,
// so a negative sum stays negative and then clamps to 0. No rounding.
// =============================================================================
`timescale 1ns / 1ps

module filter_postproc (
    input  wire        [1:0]  cfg_mode,
    input  wire        [4:0]  cfg_shift,
    input  wire        [15:0] cfg_threshold,
    input  wire signed [31:0] sum_x,         // S, or Gx in Sobel mode
    input  wire signed [31:0] sum_y,         // Gy in Sobel mode
    output reg         [7:0]  pixel_out
);

    `include "g18_contract.vh"

    // ---- Normalisation and saturation --------------------------------------
    wire        [4:0]  shift_amount = (cfg_mode == G18_MODE_GAUSSIAN) ? G18_GAUSS_SHIFT[4:0]
                                                                      : cfg_shift;
    wire signed [31:0] shifted      = sum_x >>> shift_amount;

    wire below_zero = shifted[31];                         // negative
    wire above_max  = !shifted[31] && (shifted > 32'sd255);

    // ---- Sobel magnitude ----------------------------------------------------
    // |Gx| and |Gy| are at most 1020, so 11 bits are enough; 32 are kept for
    // clarity. The comparison is unsigned against the 16-bit threshold.
    wire [31:0] abs_x     = sum_x[31] ? (32'd0 - sum_x) : sum_x;
    wire [31:0] abs_y     = sum_y[31] ? (32'd0 - sum_y) : sum_y;
    wire [31:0] magnitude = abs_x + abs_y;
    wire        is_edge   = (magnitude >= {16'd0, cfg_threshold});

    always @* begin
        if (cfg_mode == G18_MODE_SOBEL)
            pixel_out = is_edge ? 8'd255 : 8'd0;
        else if (below_zero)
            pixel_out = 8'd0;
        else if (above_max)
            pixel_out = 8'd255;
        else
            pixel_out = shifted[7:0];
    end

endmodule
