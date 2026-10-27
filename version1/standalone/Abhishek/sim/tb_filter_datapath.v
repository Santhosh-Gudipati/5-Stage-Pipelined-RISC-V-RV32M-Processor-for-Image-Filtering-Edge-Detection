// =============================================================================
// tb_filter_datapath.v
// Group 18 - Filter datapath testbench              Owner: Themballi Abhishek
//
// Self-checking test of filter_datapath against the Python oracle
// (reference/filter_oracle.py -> sim/vectors/datapath_vectors.txt).
//
// Stimulus driver:
//   - sends the nine taps of every window in order 0..8,
//   - inserts deterministic pseudo-random gaps (tap_valid = 0) between taps,
//   - sends windows back to back (tap 0 right after tap 8) when two windows
//     share the same configuration,
//   - waits two idle cycles before changing the configuration (the contract
//     keeps the configuration constant while a frame is running).
//
// Checker (scoreboard):
//   - every result must appear exactly 2 cycles after its last tap,
//   - pixel, Gx/S and Gy sums must match the oracle,
//   - no unexpected res_valid pulse, res_pixel holds between results.
// Finally a reset is applied in the middle of a window.
// =============================================================================
`timescale 1ns / 1ps

module tb_filter_datapath;

    // ---- Clock and reset -----------------------------------------------------
    reg clk = 1'b0;
    always #20 clk = ~clk;                       // 25 MHz

    reg rst_n = 1'b0;

    // ---- DUT -----------------------------------------------------------------
    reg         [1:0]  cfg_mode      = 2'd0;
    reg         [4:0]  cfg_shift     = 5'd0;
    reg         [15:0] cfg_threshold = 16'd0;
    reg         [71:0] cfg_coeff     = 72'd0;
    reg                tap_valid     = 1'b0;
    reg         [3:0]  tap_index     = 4'd0;
    reg         [7:0]  tap_pixel     = 8'd0;
    reg                tap_last      = 1'b0;
    wire               res_valid;
    wire        [7:0]  res_pixel;
    wire signed [31:0] res_sum_x;
    wire signed [31:0] res_sum_y;

    filter_datapath dut (
        .clk           (clk),
        .rst_n         (rst_n),
        .cfg_mode      (cfg_mode),
        .cfg_shift     (cfg_shift),
        .cfg_threshold (cfg_threshold),
        .cfg_coeff     (cfg_coeff),
        .tap_valid     (tap_valid),
        .tap_index     (tap_index),
        .tap_pixel     (tap_pixel),
        .tap_last      (tap_last),
        .res_valid     (res_valid),
        .res_pixel     (res_pixel),
        .res_sum_x     (res_sum_x),
        .res_sum_y     (res_sum_y)
    );

    // ---- Scoreboard: expected results in order -------------------------------
    localparam QUEUE_SIZE = 8;

    integer q_due   [0:QUEUE_SIZE-1];            // cycle in which res_valid is due
    integer q_pixel [0:QUEUE_SIZE-1];
    integer q_sum_x [0:QUEUE_SIZE-1];
    integer q_sum_y [0:QUEUE_SIZE-1];
    integer q_line  [0:QUEUE_SIZE-1];
    integer q_head  = 0;
    integer q_count = 0;

    integer cycle       = 0;
    integer errors      = 0;
    integer results     = 0;
    integer last_pixel  = 0;
    integer check_on    = 1;

    // One call per clock cycle, in the middle of the cycle (falling edge).
    task check_outputs;
        integer slot;
        begin
            if (check_on) begin
                if (res_valid) begin
                    if (q_count == 0) begin
                        $display("ERROR: unexpected res_valid in cycle %0d", cycle);
                        errors = errors + 1;
                    end else begin
                        slot = q_head;
                        if (q_due[slot] != cycle) begin
                            $display("ERROR: vector line %0d result in cycle %0d, expected cycle %0d",
                                     q_line[slot], cycle, q_due[slot]);
                            errors = errors + 1;
                        end
                        if (res_pixel !== q_pixel[slot] || res_sum_x !== q_sum_x[slot] ||
                            res_sum_y !== q_sum_y[slot]) begin
                            $display("ERROR: vector line %0d expected pixel %0d sums %0d/%0d, got %0d sums %0d/%0d",
                                     q_line[slot], q_pixel[slot], q_sum_x[slot], q_sum_y[slot],
                                     res_pixel, res_sum_x, res_sum_y);
                            errors = errors + 1;
                        end
                        last_pixel = res_pixel;
                        q_head     = (q_head + 1) % QUEUE_SIZE;
                        q_count    = q_count - 1;
                        results    = results + 1;
                    end
                end else begin
                    if (q_count != 0 && q_due[q_head] <= cycle) begin
                        $display("ERROR: vector line %0d result missing in cycle %0d",
                                 q_line[q_head], cycle);
                        errors = errors + 1;
                        q_head  = (q_head + 1) % QUEUE_SIZE;
                        q_count = q_count - 1;
                    end
                    if (results != 0 && res_pixel !== last_pixel) begin
                        $display("ERROR: res_pixel changed without res_valid in cycle %0d", cycle);
                        errors = errors + 1;
                    end
                end
            end
        end
    endtask

    // Advance one clock cycle: check, then wait for the next falling edge.
    task next_cycle;
        begin
            @(negedge clk);
            cycle = cycle + 1;
            check_outputs;
        end
    endtask

    // ---- Deterministic pseudo-random gaps (16-bit LFSR) ----------------------
    reg [15:0] lfsr = 16'hACE1;
    integer gaps_inserted = 0;

    function [15:0] lfsr_next;
        input [15:0] value;
        begin
            lfsr_next = {value[14:0], value[15] ^ value[13] ^ value[12] ^ value[10]};
        end
    endfunction

    // ---- Vector reading -------------------------------------------------------
    integer file;
    integer status;
    integer line_number = 0;
    integer v_mode, v_shift, v_threshold, v_pixel_out, v_sum_x, v_sum_y, v_flags;
    integer v_coeff [0:8];
    integer v_pix   [0:8];
    integer k;
    integer gap;
    integer same_config;
    integer slot;

    reg [1:0]  prev_mode;
    reg [4:0]  prev_shift;
    reg [15:0] prev_threshold;
    reg [71:0] prev_coeff;
    reg [71:0] new_coeff;

    // ---- Coverage counters -----------------------------------------------------
    integer cover_mode [0:3];
    integer cover_clamp_low       = 0;
    integer cover_clamp_high      = 0;
    integer cover_threshold_equal = 0;
    integer cover_threshold_below = 0;
    integer cover_limit           = 0;
    integer cover_gauss_shift     = 0;
    integer cover_back_to_back    = 0;

    initial begin
        for (k = 0; k < 4; k = k + 1)
            cover_mode[k] = 0;

        file = $fopen("datapath_vectors.txt", "r");
        if (file == 0)
            $fatal(1, "FAIL tb_filter_datapath: cannot open datapath_vectors.txt");

        prev_mode      = 2'd0;
        prev_shift     = 5'd0;
        prev_threshold = 16'd0;
        prev_coeff     = 72'd0;

        repeat (3) @(negedge clk);
        rst_n = 1'b1;
        next_cycle;

        while (!$feof(file)) begin
            status = $fscanf(file, "%d %d %d", v_mode, v_shift, v_threshold);
            for (k = 0; k < 9; k = k + 1)
                status = status + $fscanf(file, "%d", v_coeff[k]);
            for (k = 0; k < 9; k = k + 1)
                status = status + $fscanf(file, "%d", v_pix[k]);
            status = status + $fscanf(file, "%d %d %d %d\n",
                                      v_pixel_out, v_sum_x, v_sum_y, v_flags);
            if (status == 25) begin
                line_number = line_number + 1;

                for (k = 0; k < 9; k = k + 1)
                    new_coeff[k*8 +: 8] = v_coeff[k];

                same_config = (v_mode == prev_mode) && (v_shift == prev_shift) &&
                              (v_threshold == prev_threshold) && (new_coeff == prev_coeff);

                // A new configuration only after the previous result is out.
                if (!same_config) begin
                    tap_valid = 1'b0;
                    while (q_count != 0)
                        next_cycle;
                    next_cycle;
                    cfg_mode      = v_mode;
                    cfg_shift     = v_shift;
                    cfg_threshold = v_threshold;
                    cfg_coeff     = new_coeff;
                end else if (q_count != 0) begin
                    // Previous result still in flight: tap 0 follows tap 8 directly.
                    cover_back_to_back = cover_back_to_back + 1;
                end

                prev_mode      = v_mode;
                prev_shift     = v_shift;
                prev_threshold = v_threshold;
                prev_coeff     = new_coeff;

                // Drive the nine taps, sometimes with gaps.
                for (k = 0; k < 9; k = k + 1) begin
                    lfsr = lfsr_next(lfsr);
                    if (k != 0 && lfsr[2:0] == 3'd0) begin
                        tap_valid = 1'b0;
                        for (gap = 0; gap <= lfsr[4:3]; gap = gap + 1)
                            next_cycle;
                        gaps_inserted = gaps_inserted + 1;
                    end
                    tap_valid = 1'b1;
                    tap_index = k;
                    tap_pixel = v_pix[k];
                    tap_last  = (k == 8);

                    if (k == 8) begin
                        slot = (q_head + q_count) % QUEUE_SIZE;
                        q_due[slot]   = cycle + 2;
                        q_pixel[slot] = v_pixel_out;
                        q_sum_x[slot] = v_sum_x;
                        q_sum_y[slot] = v_sum_y;
                        q_line[slot]  = line_number;
                        q_count       = q_count + 1;
                    end
                    next_cycle;
                end
                tap_valid = 1'b0;
                tap_last  = 1'b0;

                cover_mode[v_mode] = cover_mode[v_mode] + 1;
                if (v_flags & 1)  cover_clamp_low       = cover_clamp_low + 1;
                if (v_flags & 2)  cover_clamp_high      = cover_clamp_high + 1;
                if (v_flags & 4)  cover_threshold_equal = cover_threshold_equal + 1;
                if (v_flags & 8)  cover_threshold_below = cover_threshold_below + 1;
                if (v_flags & 16) cover_limit           = cover_limit + 1;
                if (v_flags & 32) cover_gauss_shift     = cover_gauss_shift + 1;
            end else if (status > 0) begin
                $fatal(1, "FAIL tb_filter_datapath: bad vector line after line %0d", line_number);
            end
        end
        $fclose(file);

        // Drain the last results.
        tap_valid = 1'b0;
        repeat (4) next_cycle;
        if (q_count != 0) begin
            $display("ERROR: %0d results never arrived", q_count);
            errors = errors + 1;
        end

        // ---- Reset in the middle of a window ----------------------------------
        cfg_mode = 2'd0;
        for (k = 0; k < 4; k = k + 1) begin
            tap_valid = 1'b1;
            tap_index = k;
            tap_pixel = 8'd200;
            tap_last  = 1'b0;
            next_cycle;
        end
        tap_valid = 1'b0;
        check_on  = 0;
        rst_n     = 1'b0;
        next_cycle;
        if (res_valid !== 1'b0 || res_pixel !== 8'd0 || res_sum_x !== 0)
            begin
                $display("ERROR: outputs not cleared by reset");
                errors = errors + 1;
            end
        rst_n = 1'b1;
        for (k = 0; k < 6; k = k + 1) begin
            next_cycle;
            if (res_valid) begin
                $display("ERROR: result produced after reset without a full window");
                errors = errors + 1;
            end
        end

        // A full Gaussian window after reset: 9 taps of 16 -> sum 256 -> 16.
        results  = 0;
        check_on = 1;
        for (k = 0; k < 9; k = k + 1) begin
            tap_valid = 1'b1;
            tap_index = k;
            tap_pixel = 8'd16;
            tap_last  = (k == 8);
            if (k == 8) begin
                slot = (q_head + q_count) % QUEUE_SIZE;
                q_due[slot]   = cycle + 2;
                q_pixel[slot] = 16;
                q_sum_x[slot] = 256;
                q_sum_y[slot] = 0;
                q_line[slot]  = -1;
                q_count       = q_count + 1;
            end
            next_cycle;
        end
        tap_valid = 1'b0;
        repeat (4) next_cycle;
        if (q_count != 0 || results != 1) begin
            $display("ERROR: window after reset did not complete correctly");
            errors = errors + 1;
        end

        // ---- Report ---------------------------------------------------------------
        $display("COVER windows=%0d gaussian=%0d sharpen=%0d sobel=%0d custom=%0d",
                 line_number, cover_mode[0], cover_mode[1], cover_mode[2], cover_mode[3]);
        $display("COVER clamp_low=%0d clamp_high=%0d accumulation_limit=%0d gaussian_shift_ignored=%0d",
                 cover_clamp_low, cover_clamp_high, cover_limit, cover_gauss_shift);
        $display("COVER sobel_threshold_equal=%0d sobel_threshold_minus_1=%0d",
                 cover_threshold_equal, cover_threshold_below);
        $display("COVER tap_gaps=%0d back_to_back_windows=%0d reset_mid_window=1",
                 gaps_inserted, cover_back_to_back);

        if (errors != 0 || line_number < 1000 || cover_back_to_back == 0 || gaps_inserted == 0)
            $fatal(1, "FAIL tb_filter_datapath: %0d errors", errors);
        $display("PASS tb_filter_datapath: %0d windows match the oracle with exact 2-cycle latency",
                 line_number);
        $finish;
    end

    // ---- Global timeout ------------------------------------------------------------
    initial begin
        #500_000_000;
        $fatal(1, "TIMEOUT tb_filter_datapath");
    end

endmodule
