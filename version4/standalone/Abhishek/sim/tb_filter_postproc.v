// =============================================================================
// tb_filter_postproc.v
// Group 18 - Filter datapath testbench              Owner: Themballi Abhishek
//
// Checks normalisation, saturation and the Sobel threshold of
// filter_postproc against the oracle (postproc_vectors.txt): every shift
// 0..31, exact clamp boundaries, the full sum range and threshold - 1 /
// threshold / threshold + 1 for Sobel.
// =============================================================================
`timescale 1ns / 1ps

module tb_filter_postproc;

    reg         [1:0]  cfg_mode;
    reg         [4:0]  cfg_shift;
    reg         [15:0] cfg_threshold;
    reg  signed [31:0] sum_x;
    reg  signed [31:0] sum_y;
    wire        [7:0]  pixel_out;

    filter_postproc dut (
        .cfg_mode      (cfg_mode),
        .cfg_shift     (cfg_shift),
        .cfg_threshold (cfg_threshold),
        .sum_x         (sum_x),
        .sum_y         (sum_y),
        .pixel_out     (pixel_out)
    );

    integer file;
    integer status;
    integer cases  = 0;
    integer errors = 0;
    integer v_mode, v_shift, v_threshold, v_sum_x, v_sum_y, v_expected;
    integer cover_zero = 0;
    integer cover_full = 0;
    integer cover_mid  = 0;

    initial begin
        file = $fopen("postproc_vectors.txt", "r");
        if (file == 0)
            $fatal(1, "FAIL tb_filter_postproc: cannot open postproc_vectors.txt");

        while (!$feof(file)) begin
            status = $fscanf(file, "%d %d %d %d %d %d\n",
                             v_mode, v_shift, v_threshold, v_sum_x, v_sum_y, v_expected);
            if (status == 6) begin
                cfg_mode      = v_mode;
                cfg_shift     = v_shift;
                cfg_threshold = v_threshold;
                sum_x         = v_sum_x;
                sum_y         = v_sum_y;
                #1;
                if (pixel_out !== v_expected) begin
                    $display("ERROR: mode %0d shift %0d threshold %0d sums %0d/%0d: expected %0d got %0d",
                             v_mode, v_shift, v_threshold, v_sum_x, v_sum_y, v_expected, pixel_out);
                    errors = errors + 1;
                end
                cases = cases + 1;
                if (v_expected == 0)
                    cover_zero = cover_zero + 1;
                else if (v_expected == 255)
                    cover_full = cover_full + 1;
                else
                    cover_mid = cover_mid + 1;
            end
        end
        $fclose(file);

        $display("COVER postproc cases=%0d output_0=%0d output_255=%0d output_between=%0d",
                 cases, cover_zero, cover_full, cover_mid);
        if (errors != 0 || cases < 1000)
            $fatal(1, "FAIL tb_filter_postproc: %0d errors in %0d cases", errors, cases);
        $display("PASS tb_filter_postproc: %0d cases match the oracle", cases);
        $finish;
    end

endmodule
