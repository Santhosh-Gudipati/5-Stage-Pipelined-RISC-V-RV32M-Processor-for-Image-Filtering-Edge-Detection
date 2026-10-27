// =============================================================================
// datapath_model.v                       *** SIMULATION-ONLY VERIFICATION MODEL ***
// Group 18 - used by Gowtham's tests      Owner: Thotakura Gowtham Vijay Kasyap
//
// This is NOT Abhishek's filter datapath and must never be synthesised.
// It only follows the tap-stream interface of contract section 5.3 so the
// controller can be tested on its own:
//
//   - taps must arrive in order 0..8, tap_last exactly on tap 8
//     (violations stop the simulation with $fatal),
//   - res_valid is a one-cycle pulse exactly 2 cycles after the last tap,
//   - res_pixel is held until the next result.
//
// Instead of real filtering it returns a position-weighted checksum
//     res_pixel = (1*p0 + 2*p1 + ... + 9*p8) mod 256
// so a wrong neighbour address or a wrong tap order changes the result.
// reference/frame_reference.py calculates the same function independently.
// =============================================================================
`timescale 1ns / 1ps

module datapath_model (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       tap_valid,
    input  wire [3:0] tap_index,
    input  wire [7:0] tap_pixel,
    input  wire       tap_last,
    output reg        res_valid,
    output reg  [7:0] res_pixel
);

    integer   expected_index;
    integer   checksum;
    integer   finished_sum;
    reg       window_finished;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            expected_index  = 0;
            checksum        = 0;
            finished_sum    = 0;
            window_finished <= 1'b0;
            res_valid       <= 1'b0;
            res_pixel       <= 8'd0;
        end else begin
            // Stage 2: publish the result one cycle after the window ended.
            res_valid <= window_finished;
            if (window_finished)
                res_pixel <= finished_sum % 256;

            // Stage 1: accept taps.
            window_finished <= 1'b0;
            if (tap_valid) begin
                if (tap_index != expected_index)
                    $fatal(1, "FAIL model: tap %0d received, tap %0d expected", tap_index, expected_index);
                if (tap_last != (tap_index == 8))
                    $fatal(1, "FAIL model: tap_last wrong on tap %0d", tap_index);

                checksum = checksum + (tap_index + 1) * tap_pixel;
                if (tap_last) begin
                    finished_sum    = checksum;
                    window_finished <= 1'b1;
                    checksum        = 0;
                    expected_index  = 0;
                end else begin
                    expected_index = expected_index + 1;
                end
            end
        end
    end

endmodule
