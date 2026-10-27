// =============================================================================
// tb_filter_kernel_rom.v
// Group 18 - Filter datapath testbench              Owner: Themballi Abhishek
//
// Checks every coefficient of every mode. The expected kernels below are
// typed in from the contract (section 5.4), not taken from the RTL.
// Custom mode is checked with 50 random coefficient sets, including -128
// and 127.
// =============================================================================
`timescale 1ns / 1ps

module tb_filter_kernel_rom;

    reg         [1:0]  cfg_mode;
    reg         [71:0] cfg_coeff;
    reg         [3:0]  tap_index;
    wire signed [7:0]  coeff_x;
    wire signed [7:0]  coeff_y;

    filter_kernel_rom dut (
        .cfg_mode  (cfg_mode),
        .cfg_coeff (cfg_coeff),
        .tap_index (tap_index),
        .coeff_x   (coeff_x),
        .coeff_y   (coeff_y)
    );

    // Expected kernels, taps 0..8 (row-major)
    integer gauss   [0:8];
    integer sharpen [0:8];
    integer sobel_x [0:8];
    integer sobel_y [0:8];
    integer custom  [0:8];

    integer errors = 0;
    integer checks = 0;
    integer k;
    integer set;
    integer seed = 77;

    task check_coeff;
        input integer exp_x;
        input integer exp_y;
        begin
            #1;
            if (coeff_x !== exp_x || coeff_y !== exp_y) begin
                $display("ERROR: mode %0d tap %0d: expected %0d/%0d got %0d/%0d",
                         cfg_mode, tap_index, exp_x, exp_y, coeff_x, coeff_y);
                errors = errors + 1;
            end
            checks = checks + 1;
        end
    endtask

    initial begin
        gauss[0]   =  1;  gauss[1]   =  2;  gauss[2]   =  1;
        gauss[3]   =  2;  gauss[4]   =  4;  gauss[5]   =  2;
        gauss[6]   =  1;  gauss[7]   =  2;  gauss[8]   =  1;

        sharpen[0] =  0;  sharpen[1] = -1;  sharpen[2] =  0;
        sharpen[3] = -1;  sharpen[4] =  5;  sharpen[5] = -1;
        sharpen[6] =  0;  sharpen[7] = -1;  sharpen[8] =  0;

        sobel_x[0] = -1;  sobel_x[1] =  0;  sobel_x[2] =  1;
        sobel_x[3] = -2;  sobel_x[4] =  0;  sobel_x[5] =  2;
        sobel_x[6] = -1;  sobel_x[7] =  0;  sobel_x[8] =  1;

        sobel_y[0] = -1;  sobel_y[1] = -2;  sobel_y[2] = -1;
        sobel_y[3] =  0;  sobel_y[4] =  0;  sobel_y[5] =  0;
        sobel_y[6] =  1;  sobel_y[7] =  2;  sobel_y[8] =  1;

        cfg_coeff = {9{8'h55}};      // must not affect the fixed kernels

        for (k = 0; k < 9; k = k + 1) begin
            tap_index = k;
            cfg_mode  = 2'd0;  check_coeff(gauss[k],   0);
            cfg_mode  = 2'd1;  check_coeff(sharpen[k], 0);
            cfg_mode  = 2'd2;  check_coeff(sobel_x[k], sobel_y[k]);
        end

        for (set = 0; set < 50; set = set + 1) begin
            for (k = 0; k < 9; k = k + 1) begin
                if (set == 0)
                    custom[k] = -128;
                else if (set == 1)
                    custom[k] = 127;
                else
                    custom[k] = ($random(seed) % 128);
                cfg_coeff[k*8 +: 8] = custom[k];
            end
            cfg_mode = 2'd3;
            for (k = 0; k < 9; k = k + 1) begin
                tap_index = k;
                check_coeff(custom[k], 0);
            end
        end

        $display("COVER kernel_rom checks=%0d (4 modes, 9 taps, 50 custom sets)", checks);
        if (errors != 0)
            $fatal(1, "FAIL tb_filter_kernel_rom: %0d errors", errors);
        $display("PASS tb_filter_kernel_rom: %0d coefficients correct", checks);
        $finish;
    end

endmodule
