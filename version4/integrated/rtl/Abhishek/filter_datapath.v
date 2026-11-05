// Six-stage parallel 3x3 arithmetic, Verilog-2005, initiation interval 1.
// Synthesis-compatibility revision: a single clocked writer owns the product
// arrays; resettable valid/results and unreset arithmetic/tag registers have
// separate processes. Math, output ports and six-stage timing are preserved.
// Stages: 9 signed products -> 5 partials -> 3 partials -> 2 partials ->
// final sums -> unchanged postprocessing/border copy. Both Sobel gradients
// run in parallel. Unsigned 8-bit pixels are explicitly zero-extended before
// signed arithmetic. Products 17 bits, tree widths 18/19/20/21; no overflow
// for nine unsigned bytes times signed 8-bit coefficients (|sum|<=293760).
// Fixed coefficients use shifts/adds; custom X products retain multipliers.
// Window accepted on edge t: res_valid/pixel/address appear after edge t+5,
// and the output BRAM consumes them on t+6. Gaps propagate through valid.
// There is no backpressure; dedicated output BRAM accepts one result/clock.
// Per-window configuration and border/coordinate tags traverse the pipeline.
// The old scalar filter_mac remains as a reusable legacy primitive, unused
// by this production datapath. CPU MUL/DIV are completely separate.
`timescale 1ns/1ps
module filter_datapath #(
    parameter ADDR_BITS = 16
) (
    input wire clk, rst_n, frame_start,
    input wire [1:0] cfg_mode,
    input wire [4:0] cfg_shift,
    input wire [15:0] cfg_threshold,
    input wire [71:0] cfg_coeff,
    input wire window_valid,
    input wire [71:0] window_pixels,
    input wire window_border,
    input wire [7:0] window_center,
    input wire [ADDR_BITS-1:0] window_addr,
    output wire res_valid,
    output reg [7:0] res_pixel,
    output wire [ADDR_BITS-1:0] res_addr,
    output reg signed [31:0] res_sum_x, res_sum_y
);
    function signed [16:0] fixed_product;
        input [7:0] pixel;
        input signed [7:0] coeff;
        reg signed [16:0] p;
        begin
            p = $signed({9'd0,pixel});
            case (coeff)
                -8'sd2: fixed_product = -(p <<< 1);
                -8'sd1: fixed_product = -p;
                 8'sd1: fixed_product = p;
                 8'sd2: fixed_product = p <<< 1;
                 8'sd4: fixed_product = p <<< 2;
                 8'sd5: fixed_product = (p <<< 2) + p;
                default: fixed_product = 17'sd0;
            endcase
        end
    endfunction
    reg [5:0] valid;
    reg [ADDR_BITS-1:0] address [0:5];
    reg [7:0] centre [0:4];
    reg border [0:4];
    reg [1:0] mode [0:4];
    reg [4:0] shift [0:4];
    reg [15:0] threshold [0:4];
    reg signed [16:0] product_x [0:8], product_y [0:8];
    reg signed [17:0] a_x [0:4], a_y [0:4];
    reg signed [18:0] b_x [0:2], b_y [0:2];
    reg signed [19:0] c_x [0:1], c_y [0:1];
    reg signed [20:0] sum_x, sum_y;
    wire [71:0] coeff_x_bus, coeff_y_bus;
    genvar tap;
    generate for (tap=0; tap<9; tap=tap+1) begin : products
        filter_kernel_rom kernel (.cfg_mode(cfg_mode),.cfg_coeff(cfg_coeff),
            .tap_index(tap[3:0]),.coeff_x(coeff_x_bus[tap*8 +: 8]),
            .coeff_y(coeff_y_bus[tap*8 +: 8]));
    end endgenerate
    integer product_index;
    always @(posedge clk) begin
        if (window_valid) begin
            for (product_index=0; product_index<9; product_index=product_index+1) begin
                product_x[product_index] <= (cfg_mode == 2'd3) ?
                    ($signed({1'b0,window_pixels[product_index*8 +: 8]}) *
                     $signed(coeff_x_bus[product_index*8 +: 8])) :
                    fixed_product(window_pixels[product_index*8 +: 8],
                                  $signed(coeff_x_bus[product_index*8 +: 8]));
                product_y[product_index] <=
                    fixed_product(window_pixels[product_index*8 +: 8],
                                  $signed(coeff_y_bus[product_index*8 +: 8]));
            end
        end
    end
    wire [7:0] processed;
    wire signed [31:0] sx = {{11{sum_x[20]}},sum_x};
    wire signed [31:0] sy = {{11{sum_y[20]}},sum_y};
    filter_postproc postproc (.cfg_mode(mode[4]),.cfg_shift(shift[4]),
        .cfg_threshold(threshold[4]),.sum_x(sx),.sum_y(sy),.pixel_out(processed));
    assign res_valid = valid[5];
    assign res_addr = address[5];
    // Valid/result control has an explicit asynchronous reset. No arithmetic
    // or tag array is assigned here, avoiding a partially reset array process.
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            valid <= 0; res_pixel <= 0; res_sum_x <= 0; res_sum_y <= 0;
        end else if (frame_start) begin
            valid <= 0;
        end else begin
            valid <= {valid[4:0],window_valid};
            if (valid[4]) begin
                res_pixel <= border[4] ? centre[4] : processed;
                res_sum_x <= sx; res_sum_y <= sy;
            end
        end
    end

    // Unreset pipeline storage: invalid contents cannot reach a valid result.
    // These clock enables preserve the previous hold behavior during reset or
    // frame_start, without putting array updates in an asynchronous process.
    integer i;
    always @(posedge clk) begin
        if (rst_n && !frame_start) begin
            if (window_valid) begin
                address[0] <= window_addr; centre[0] <= window_center;
                border[0] <= window_border; mode[0] <= cfg_mode;
                shift[0] <= cfg_shift; threshold[0] <= cfg_threshold;
            end
            for (i=1; i<6; i=i+1) begin
                if (valid[i-1]) address[i] <= address[i-1];
            end
            for (i=1; i<5; i=i+1) begin
                if (valid[i-1]) begin
                    centre[i] <= centre[i-1]; border[i] <= border[i-1];
                    mode[i] <= mode[i-1]; shift[i] <= shift[i-1]; threshold[i] <= threshold[i-1];
                end
            end
            if (valid[0]) begin
                for (i=0; i<4; i=i+1) begin
                    a_x[i] <= $signed({product_x[2*i][16],product_x[2*i]}) + $signed({product_x[2*i+1][16],product_x[2*i+1]});
                    a_y[i] <= $signed({product_y[2*i][16],product_y[2*i]}) + $signed({product_y[2*i+1][16],product_y[2*i+1]});
                end
                a_x[4] <= {product_x[8][16],product_x[8]}; a_y[4] <= {product_y[8][16],product_y[8]};
            end
            if (valid[1]) begin
                for (i=0; i<2; i=i+1) begin
                    b_x[i] <= $signed({a_x[2*i][17],a_x[2*i]}) + $signed({a_x[2*i+1][17],a_x[2*i+1]});
                    b_y[i] <= $signed({a_y[2*i][17],a_y[2*i]}) + $signed({a_y[2*i+1][17],a_y[2*i+1]});
                end
                b_x[2] <= {a_x[4][17],a_x[4]}; b_y[2] <= {a_y[4][17],a_y[4]};
            end
            if (valid[2]) begin
                c_x[0] <= $signed({b_x[0][18],b_x[0]}) + $signed({b_x[1][18],b_x[1]});
                c_y[0] <= $signed({b_y[0][18],b_y[0]}) + $signed({b_y[1][18],b_y[1]});
                c_x[1] <= {b_x[2][18],b_x[2]}; c_y[1] <= {b_y[2][18],b_y[2]};
            end
            if (valid[3]) begin
                sum_x <= $signed({c_x[0][19],c_x[0]}) + $signed({c_x[1][19],c_x[1]});
                sum_y <= $signed({c_y[0][19],c_y[0]}) + $signed({c_y[1][19],c_y[1]});
            end
        end
    end
endmodule
