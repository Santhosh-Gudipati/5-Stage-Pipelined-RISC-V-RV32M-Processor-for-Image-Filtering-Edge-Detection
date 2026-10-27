// =============================================================================
// filter_kernel_rom.v
// Group 18 - Filter datapath                       Owner: Themballi Abhishek
//
// Gives the two coefficients needed for one window tap:
//   coeff_x : coefficient for the main sum S (or Gx in Sobel mode)
//   coeff_y : coefficient for Gy (Sobel only, 0 in the other modes)
//
// Tap numbering (contract section 5.1):   0 1 2
//                                         3 4 5
//                                         6 7 8
// cfg_coeff holds the custom kernel: COEFF[k] = cfg_coeff[8k+7 : 8k] (signed).
// Purely combinational.
// =============================================================================
`timescale 1ns / 1ps

module filter_kernel_rom (
    input  wire        [1:0]  cfg_mode,
    input  wire        [71:0] cfg_coeff,
    input  wire        [3:0]  tap_index,
    output reg  signed [7:0]  coeff_x,
    output reg  signed [7:0]  coeff_y
);

    `include "g18_contract.vh"

    // Row (0..2) and column (0..2) of the tap inside the 3x3 window.
    reg [1:0] tap_row;
    reg [1:0] tap_col;

    always @* begin
        case (tap_index)
            4'd0, 4'd1, 4'd2: tap_row = 2'd0;
            4'd3, 4'd4, 4'd5: tap_row = 2'd1;
            default:          tap_row = 2'd2;
        endcase

        case (tap_index)
            4'd0, 4'd3, 4'd6: tap_col = 2'd0;
            4'd1, 4'd4, 4'd7: tap_col = 2'd1;
            default:          tap_col = 2'd2;
        endcase
    end

    // Weight 1 at a corner, 2 at an edge centre, 4 in the middle.
    wire is_centre      = (tap_row == 2'd1) && (tap_col == 2'd1);
    wire is_edge_centre = (tap_row == 2'd1) ^ (tap_col == 2'd1);

    // Sobel helper values: column/row position as -1, 0, +1.
    wire signed [7:0] col_sign = (tap_col == 2'd0) ? -8'sd1 :
                                 (tap_col == 2'd2) ?  8'sd1 : 8'sd0;
    wire signed [7:0] row_sign = (tap_row == 2'd0) ? -8'sd1 :
                                 (tap_row == 2'd2) ?  8'sd1 : 8'sd0;

    always @* begin
        coeff_x = 8'sd0;
        coeff_y = 8'sd0;

        case (cfg_mode)
            G18_MODE_GAUSSIAN: begin
                // 1 2 1 / 2 4 2 / 1 2 1
                if (is_centre)
                    coeff_x = 8'sd4;
                else if (is_edge_centre)
                    coeff_x = 8'sd2;
                else
                    coeff_x = 8'sd1;
            end

            G18_MODE_SHARPEN: begin
                // 0 -1 0 / -1 5 -1 / 0 -1 0
                if (is_centre)
                    coeff_x = 8'sd5;
                else if (is_edge_centre)
                    coeff_x = -8'sd1;
                else
                    coeff_x = 8'sd0;
            end

            G18_MODE_SOBEL: begin
                // Gx = column sign x (1 or 2 in the middle row)
                // Gy = row sign    x (1 or 2 in the middle column)
                coeff_x = (tap_row == 2'd1) ? (col_sign <<< 1) : col_sign;
                coeff_y = (tap_col == 2'd1) ? (row_sign <<< 1) : row_sign;
            end

            default: begin
                // Programmable signed kernel.
                if (tap_index <= 4'd8)
                    coeff_x = cfg_coeff[tap_index * 8 +: 8];
                else
                    coeff_x = 8'sd0;
            end
        endcase
    end

endmodule
