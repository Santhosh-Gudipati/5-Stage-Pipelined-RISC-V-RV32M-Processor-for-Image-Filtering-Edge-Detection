// =============================================================================
// filter_datapath.v
// Group 18 - Filter datapath                       Owner: Themballi Abhishek
//
// 3x3 filter arithmetic for the image accelerator. Receives the nine pixels
// of one window as a tap stream and returns one output pixel
// (contract sections 5.3 and 5.4).
//
//            tap stream                     two MAC lanes          result
//   tap_valid/index/pixel/last --> kernel ROM --> MAC X (S or Gx) --+
//                                           \--> MAC Y (Gy)    ----+--> postproc --> res_pixel
//
// Timing (fixed latency of two cycles):
//   cycle t   : last tap (index 8) valid        -> MACs hold the final sums
//   cycle t+1 : post-processing of those sums   -> result registered
//   cycle t+2 : res_valid = 1 for one cycle, res_pixel valid
//   A new window may start (tap 0) in cycle t+1; tap 0 reloads the MACs
//   only at the end of cycle t+1, after the old sums were used.
//
// res_pixel, res_sum_x and res_sum_y keep their value until the next result.
// res_sum_x / res_sum_y are for verification and debugging.
// Configuration (cfg_*) must not change in the middle of a window.
// =============================================================================
`timescale 1ns / 1ps

module filter_datapath (
    input  wire               clk,
    input  wire               rst_n,

    // Configuration from the register bank (stable while the accelerator runs)
    input  wire        [1:0]  cfg_mode,
    input  wire        [4:0]  cfg_shift,
    input  wire        [15:0] cfg_threshold,
    input  wire        [71:0] cfg_coeff,

    // Tap stream from the controller
    input  wire               tap_valid,
    input  wire        [3:0]  tap_index,
    input  wire        [7:0]  tap_pixel,
    input  wire               tap_last,

    // Result
    output reg                res_valid,
    output reg         [7:0]  res_pixel,
    output reg  signed [31:0] res_sum_x,
    output reg  signed [31:0] res_sum_y
);

    // ---- Coefficients for this tap -----------------------------------------
    wire signed [7:0] coeff_x;
    wire signed [7:0] coeff_y;

    filter_kernel_rom kernel_rom (
        .cfg_mode  (cfg_mode),
        .cfg_coeff (cfg_coeff),
        .tap_index (tap_index),
        .coeff_x   (coeff_x),
        .coeff_y   (coeff_y)
    );

    // ---- Two MAC lanes -------------------------------------------------------
    wire               first_tap = (tap_index == 4'd0);
    wire signed [31:0] acc_x;
    wire signed [31:0] acc_y;

    filter_mac mac_x (
        .clk   (clk),
        .rst_n (rst_n),
        .valid (tap_valid),
        .first (first_tap),
        .pixel (tap_pixel),
        .coeff (coeff_x),
        .acc   (acc_x)
    );

    filter_mac mac_y (
        .clk   (clk),
        .rst_n (rst_n),
        .valid (tap_valid),
        .first (first_tap),
        .pixel (tap_pixel),
        .coeff (coeff_y),
        .acc   (acc_y)
    );

    // ---- Window finished: remember for one cycle ---------------------------
    reg window_done;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            window_done <= 1'b0;
        else
            window_done <= tap_valid && tap_last;
    end

    // ---- Post-processing and result register --------------------------------
    wire [7:0] pixel_out;

    filter_postproc postproc (
        .cfg_mode      (cfg_mode),
        .cfg_shift     (cfg_shift),
        .cfg_threshold (cfg_threshold),
        .sum_x         (acc_x),
        .sum_y         (acc_y),
        .pixel_out     (pixel_out)
    );

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            res_valid <= 1'b0;
            res_pixel <= 8'd0;
            res_sum_x <= 32'sd0;
            res_sum_y <= 32'sd0;
        end else begin
            res_valid <= window_done;
            if (window_done) begin
                res_pixel <= pixel_out;
                res_sum_x <= acc_x;
                res_sum_y <= acc_y;
            end
        end
    end

endmodule
