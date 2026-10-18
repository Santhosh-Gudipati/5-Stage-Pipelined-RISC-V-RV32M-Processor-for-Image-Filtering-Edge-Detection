// =============================================================================
// tb_frame_controller.v
// Group 18 - Gowtham's testbench          Owner: Thotakura Gowtham Vijay Kasyap
//
// frame_controller + two image_buffers (Gowtham's real RTL) + the
// simulation-only datapath MODEL (sim/models/datapath_model.v, which is not
// Abhishek's datapath).
//
// For each test image:
//   - load the input buffer through the CPU port,
//   - pulse acc_start and run a whole frame,
//   - check every input read: an interior pixel must read its 9 neighbours
//     in tap order, a border pixel must read only itself,
//   - check every output write: strictly increasing index, exactly once,
//   - check acc_done is one pulse on the last write and busy falls after it,
//   - check the busy time equals the documented schedule (frame_timing.txt),
//   - check that the CPU waits on both buffers while busy,
//   - read the output buffer through the CPU port and compare with
//     reference/frame_reference.py (exp_*.hex).
// Then: START while busy (ignored), restart right after DONE, and reset in
// the middle of a frame followed by a clean frame.
// =============================================================================
`timescale 1ns / 1ps

module tb_frame_controller;

    reg clk = 1'b0;
    always #20 clk = ~clk;

    reg rst_n = 1'b0;

    // ---- Controller ----------------------------------------------------------------
    reg         acc_start = 1'b0;
    wire        acc_busy;
    wire        acc_done;
    wire        in_px_en;
    wire [11:0] in_px_addr;
    wire [7:0]  in_px_rdata;
    wire        out_px_en;
    wire        out_px_we;
    wire [11:0] out_px_addr;
    wire [7:0]  out_px_wdata;
    wire        tap_valid;
    wire [3:0]  tap_index;
    wire [7:0]  tap_pixel;
    wire        tap_last;
    wire        res_valid;
    wire [7:0]  res_pixel;

    frame_controller dut (
        .clk          (clk),
        .rst_n        (rst_n),
        .acc_start    (acc_start),
        .acc_busy     (acc_busy),
        .acc_done     (acc_done),
        .in_px_en     (in_px_en),
        .in_px_addr   (in_px_addr),
        .in_px_rdata  (in_px_rdata),
        .out_px_en    (out_px_en),
        .out_px_we    (out_px_we),
        .out_px_addr  (out_px_addr),
        .out_px_wdata (out_px_wdata),
        .tap_valid    (tap_valid),
        .tap_index    (tap_index),
        .tap_pixel    (tap_pixel),
        .tap_last     (tap_last),
        .res_valid    (res_valid),
        .res_pixel    (res_pixel)
    );

    // Verification model of the datapath (simulation only).
    datapath_model model (
        .clk       (clk),
        .rst_n     (rst_n),
        .tap_valid (tap_valid),
        .tap_index (tap_index),
        .tap_pixel (tap_pixel),
        .tap_last  (tap_last),
        .res_valid (res_valid),
        .res_pixel (res_pixel)
    );

    // ---- Buffers: CPU ports are driven by the testbench -----------------------------
    reg         cpu_in_req   = 1'b0;
    reg         cpu_in_we    = 1'b0;
    reg  [11:0] cpu_in_addr  = 12'd0;
    reg  [31:0] cpu_in_wdata = 32'd0;
    wire        cpu_in_ready;
    wire [31:0] cpu_in_rdata;
    reg         cpu_out_req  = 1'b0;
    reg  [11:0] cpu_out_addr = 12'd0;
    wire        cpu_out_ready;
    wire [31:0] cpu_out_rdata;

    image_buffer input_buffer (
        .clk      (clk),
        .lock     (acc_busy),
        .s_req    (cpu_in_req),
        .s_we     (cpu_in_we),
        .s_addr   (cpu_in_addr),
        .s_be     (4'hF),
        .s_wdata  (cpu_in_wdata),
        .s_ready  (cpu_in_ready),
        .s_rdata  (cpu_in_rdata),
        .px_en    (in_px_en),
        .px_we    (1'b0),
        .px_addr  (in_px_addr),
        .px_wdata (8'd0),
        .px_rdata (in_px_rdata)
    );

    image_buffer output_buffer (
        .clk      (clk),
        .lock     (acc_busy),
        .s_req    (cpu_out_req),
        .s_we     (1'b0),
        .s_addr   (cpu_out_addr),
        .s_be     (4'hF),
        .s_wdata  (32'd0),
        .s_ready  (cpu_out_ready),
        .s_rdata  (cpu_out_rdata),
        .px_en    (out_px_en),
        .px_we    (out_px_we),
        .px_addr  (out_px_addr),
        .px_wdata (out_px_wdata),
        .px_rdata ()
    );

    // ---- Expected data ----------------------------------------------------------------
    reg [31:0] image_words    [0:1023];
    reg [31:0] expected_words [0:1023];
    integer    expected_busy;
    integer    timing_file;
    integer    status;

    // ---- Monitors (sample just after each rising edge, before the next one) ------------
    integer errors        = 0;
    integer monitor_on    = 0;
    integer next_write    = 0;
    integer writes        = 0;
    integer done_pulses   = 0;
    integer busy_cycles   = 0;
    integer reads_since   = 0;
    integer read_log [0:15];
    integer done_seen_at  = -1;
    integer cycle         = 0;
    integer was_busy      = 0;
    integer r;
    integer c;
    integer k;

    function integer neighbour;
        input integer pixel;
        input integer tap;
        begin
            neighbour = pixel + ((tap / 3) - 1) * 64 + ((tap % 3) - 1);
        end
    endfunction

    function integer on_border;
        input integer pixel;
        begin
            on_border = (pixel / 64 == 0) || (pixel / 64 == 63) ||
                        (pixel % 64 == 0) || (pixel % 64 == 63);
        end
    endfunction

    always @(negedge clk) begin
        cycle = cycle + 1;
        if (monitor_on) begin
            if (acc_busy)
                busy_cycles = busy_cycles + 1;

            if (was_busy && !acc_busy && done_seen_at != cycle - 1) begin
                $display("ERROR: busy fell without a DONE pulse in the cycle before");
                errors = errors + 1;
            end
            was_busy = acc_busy;

            if (in_px_en) begin
                if (reads_since < 16)
                    read_log[reads_since] = in_px_addr;
                reads_since = reads_since + 1;
            end

            if (out_px_en && out_px_we) begin
                if (out_px_addr != next_write) begin
                    $display("ERROR: wrote pixel %0d, expected %0d", out_px_addr, next_write);
                    errors = errors + 1;
                end
                // Check the reads that produced this pixel.
                if (on_border(out_px_addr)) begin
                    if (reads_since != 1 || read_log[0] != out_px_addr) begin
                        $display("ERROR: border pixel %0d: %0d reads, first %0d", out_px_addr, reads_since, read_log[0]);
                        errors = errors + 1;
                    end
                end else begin
                    if (reads_since != 9) begin
                        $display("ERROR: interior pixel %0d used %0d reads", out_px_addr, reads_since);
                        errors = errors + 1;
                    end
                    for (k = 0; k < 9; k = k + 1)
                        if (read_log[k] != neighbour(out_px_addr, k)) begin
                            $display("ERROR: pixel %0d tap %0d read %0d, expected %0d",
                                     out_px_addr, k, read_log[k], neighbour(out_px_addr, k));
                            errors = errors + 1;
                        end
                end
                reads_since = 0;
                next_write  = next_write + 1;
                writes      = writes + 1;
            end

            if (acc_done) begin
                done_pulses  = done_pulses + 1;
                done_seen_at = cycle;
                if (!(out_px_en && out_px_addr == 4095)) begin
                    $display("ERROR: acc_done not on the write of pixel 4095");
                    errors = errors + 1;
                end
            end
        end else begin
            // Monitor disabled (e.g. during a deliberate reset): forget history.
            was_busy = 0;
        end
    end

    // ---- Helper tasks -------------------------------------------------------------------
    task load_image;
        integer w;
        begin
            for (w = 0; w < 1024; w = w + 1) begin
                cpu_in_req   = 1'b1;
                cpu_in_we    = 1'b1;
                cpu_in_addr  = w * 4;
                cpu_in_wdata = image_words[w];
                @(negedge clk);
            end
            cpu_in_req = 1'b0;
            cpu_in_we  = 1'b0;
        end
    endtask

    task pulse_start;
        begin
            acc_start = 1'b1;
            @(negedge clk);
            acc_start = 1'b0;
        end
    endtask

    task reset_monitor;
        begin
            next_write   = 0;
            writes       = 0;
            done_pulses  = 0;
            busy_cycles  = 0;
            reads_since  = 0;
            done_seen_at = -1;
            was_busy     = 0;
        end
    endtask

    task check_output_buffer;
        input [8*16-1:0] name;
        integer w;
        integer mismatches;
        begin
            mismatches = 0;
            for (w = 0; w < 1024; w = w + 1) begin
                cpu_out_req  = 1'b1;
                cpu_out_addr = w * 4;
                @(negedge clk);
                cpu_out_req = 1'b0;
                if (cpu_out_rdata !== expected_words[w])
                    mismatches = mismatches + 1;
            end
            if (mismatches != 0) begin
                $display("ERROR: image %0s: %0d output words differ from the reference", name, mismatches);
                errors = errors + 1;
            end
        end
    endtask

    // Run a full frame and check everything about it.
    integer wait_cycles;
    integer cpu_wait;
    integer frames = 0;

    task run_frame;
        input [8*16-1:0] name;
        input            poke_start_while_busy;
        begin
            reset_monitor;
            pulse_start;
            if (!acc_busy) begin
                $display("ERROR: busy did not rise after acc_start");
                errors = errors + 1;
            end

            // A CPU read of the input buffer must wait for the whole frame.
            cpu_in_req  = 1'b1;
            cpu_in_we   = 1'b0;
            cpu_in_addr = 12'd8;
            cpu_wait    = 0;
            wait_cycles = 0;
            while (acc_busy && wait_cycles < 100000) begin
                if (cpu_in_ready) begin
                    $display("ERROR: CPU port ready while busy");
                    errors = errors + 1;
                end
                if (poke_start_while_busy && wait_cycles == 5000)
                    acc_start = 1'b1;              // must be ignored
                else
                    acc_start = 1'b0;
                cpu_wait    = cpu_wait + 1;
                wait_cycles = wait_cycles + 1;
                @(negedge clk);
            end
            acc_start = 1'b0;
            if (!cpu_in_ready) begin
                $display("ERROR: CPU port not ready after the frame");
                errors = errors + 1;
            end
            @(negedge clk);                        // request accepted on this edge
            cpu_in_req = 1'b0;
            if (cpu_in_rdata !== image_words[2]) begin
                $display("ERROR: delayed CPU read returned %h, expected %h", cpu_in_rdata, image_words[2]);
                errors = errors + 1;
            end

            if (writes != 4096 || done_pulses != 1 || busy_cycles != expected_busy) begin
                $display("ERROR: image %0s: writes=%0d done_pulses=%0d busy_cycles=%0d (expected 4096, 1, %0d)",
                         name, writes, done_pulses, busy_cycles, expected_busy);
                errors = errors + 1;
            end
            check_output_buffer(name);
            frames = frames + 1;
            $display("  frame %0s: %0d busy cycles, CPU waited %0d cycles", name, busy_cycles, cpu_wait);
        end
    endtask

    integer reset_writes;

    initial begin
        timing_file = $fopen("frame_timing.txt", "r");
        status      = $fscanf(timing_file, "%d", expected_busy);
        $fclose(timing_file);

        repeat (3) @(negedge clk);
        rst_n      = 1'b1;
        monitor_on = 1;
        @(negedge clk);

        // ---- Four images, one with START pulsed while busy -------------------------------
        $readmemh("img_random.hex", image_words);
        $readmemh("exp_random.hex", expected_words);
        load_image;
        run_frame("random", 1);

        $readmemh("img_gradient.hex", image_words);
        $readmemh("exp_gradient.hex", expected_words);
        load_image;
        run_frame("gradient", 0);

        // Restart immediately after DONE with the same input (no reload).
        run_frame("gradient-again", 0);

        $readmemh("img_constant.hex", image_words);
        $readmemh("exp_constant.hex", expected_words);
        load_image;
        run_frame("constant", 0);

        // ---- Reset in the middle of a frame -------------------------------------------
        $readmemh("img_index.hex", image_words);
        $readmemh("exp_index.hex", expected_words);
        load_image;
        reset_monitor;
        pulse_start;
        repeat (20000) @(negedge clk);
        monitor_on = 0;
        rst_n = 1'b0;
        @(negedge clk);
        if (acc_busy !== 1'b0) begin
            $display("ERROR: busy not cleared by reset");
            errors = errors + 1;
        end
        rst_n = 1'b1;
        reset_writes = 0;
        for (k = 0; k < 100; k = k + 1) begin
            @(negedge clk);
            if (out_px_en || in_px_en || acc_busy)
                reset_writes = reset_writes + 1;
        end
        if (reset_writes != 0) begin
            $display("ERROR: controller active after reset without START");
            errors = errors + 1;
        end
        monitor_on = 1;
        run_frame("index", 0);

        $display("COVER frames=%0d images=random,gradient,constant,index start_while_busy=1 restart_after_done=1 reset_mid_frame=1",
                 frames);
        $display("COVER busy_cycles_per_frame=%0d throughput=%0d.%03d pixels/cycle",
                 expected_busy, 4096 / expected_busy, (4096 * 1000 / expected_busy) % 1000);
        if (errors != 0)
            $fatal(1, "FAIL tb_frame_controller: %0d errors", errors);
        $display("PASS tb_frame_controller: %0d frames correct (order, neighbours, borders, done, timing, lock, reset)",
                 frames);
        $finish;
    end

    initial begin
        #200_000_000;
        $fatal(1, "TIMEOUT tb_frame_controller");
    end

endmodule
