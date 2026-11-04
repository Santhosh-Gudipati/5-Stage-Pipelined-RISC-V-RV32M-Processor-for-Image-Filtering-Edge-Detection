// =============================================================================
// tb_counters_scratch.v
// Group 18 - Srinivas's testbench              Owner: Tadi Lakshmi Sai Srinivas
//
// perf_counters and scratch_regs:
//   - CYCLE advances by exactly the number of clocks between two reads
//   - INSTRET / STALL count random pulse patterns exactly (testbench counts)
//   - counter writes are ignored, reserved offset reads 0
//   - scratch words: all 16 read/write, byte enables, firmware_ready output
//   - reset clears everything
// =============================================================================
`timescale 1ns / 1ps

module tb_counters_scratch;

    reg clk = 1'b0;
    always #20 clk = ~clk;

    reg         rst_n      = 1'b0;
    reg         cpu_retire = 1'b0;
    reg         cpu_stall  = 1'b0;

    reg         c_req = 1'b0, c_we = 1'b0;
    reg  [3:0]  c_addr = 4'd0;
    wire        c_ready;
    wire [31:0] c_rdata;

    reg         x_req = 1'b0, x_we = 1'b0;
    reg  [5:0]  x_addr = 6'd0;
    reg  [3:0]  x_be = 4'hF;
    reg  [31:0] x_wdata = 32'd0;
    wire        x_ready;
    wire [31:0] x_rdata;
    wire        firmware_ready;

    perf_counters counters (
        .clk (clk), .rst_n (rst_n), .cpu_retire (cpu_retire), .cpu_stall (cpu_stall),
        .s_req (c_req), .s_we (c_we), .s_addr (c_addr), .s_be (4'hF),
        .s_wdata (32'hFFFF_FFFF), .s_ready (c_ready), .s_rdata (c_rdata)
    );

    scratch_regs scratch (
        .clk (clk), .rst_n (rst_n),
        .s_req (x_req), .s_we (x_we), .s_addr (x_addr), .s_be (x_be),
        .s_wdata (x_wdata), .s_ready (x_ready), .s_rdata (x_rdata),
        .firmware_ready (firmware_ready)
    );

    integer errors = 0;
    integer retire_pulses = 0;
    integer stall_cycles  = 0;
    integer seed = 5;
    integer i;
    integer w;
    reg [31:0] first;
    reg [31:0] second;
    reg [31:0] value;
    reg [31:0] shadow [0:15];

    task counter_read;
        input  [3:0]  offset;
        output [31:0] result;
        begin
            @(negedge clk);
            c_req = 1'b1; c_we = 1'b0; c_addr = offset;
            @(negedge clk);
            c_req = 1'b0;
            result = c_rdata;
        end
    endtask

    task scratch_access;
        input        write;
        input [3:0]  index;
        input [3:0]  be;
        input [31:0] data;
        begin
            @(negedge clk);
            x_req = 1'b1; x_we = write; x_addr = {index, 2'b00}; x_be = be; x_wdata = data;
            @(negedge clk);
            x_req = 1'b0; x_we = 1'b0;
        end
    endtask

    initial begin
        repeat (2) @(negedge clk);
        rst_n = 1'b1;

        if (!c_ready || !x_ready) begin
            $display("ERROR: counters/scratch must never wait");
            errors = errors + 1;
        end

        // CYCLE: two reads 100 clocks apart differ by exactly 102
        // (each read task takes 2 clocks; the value is taken on its edge).
        counter_read(4'h0, first);
        repeat (100) @(negedge clk);
        counter_read(4'h0, second);
        if (second - first != 102) begin
            $display("ERROR: CYCLE advanced by %0d, expected 102", second - first);
            errors = errors + 1;
        end

        // INSTRET and STALL with random pulses (counted here).
        for (i = 0; i < 5000; i = i + 1) begin
            @(negedge clk);
            cpu_retire = $random(seed);
            cpu_stall  = ($unsigned($random(seed)) % 3) == 0;
            retire_pulses = retire_pulses + cpu_retire;
            stall_cycles  = stall_cycles + cpu_stall;
        end
        @(negedge clk);
        cpu_retire = 1'b0;
        cpu_stall  = 1'b0;
        counter_read(4'h4, value);
        if (value != retire_pulses) begin
            $display("ERROR: INSTRET %0d, expected %0d", value, retire_pulses);
            errors = errors + 1;
        end
        counter_read(4'h8, value);
        if (value != stall_cycles) begin
            $display("ERROR: STALL %0d, expected %0d", value, stall_cycles);
            errors = errors + 1;
        end

        // Writes ignored, reserved reads 0.
        @(negedge clk);
        c_req = 1'b1; c_we = 1'b1; c_addr = 4'h4;
        @(negedge clk);
        c_req = 1'b0; c_we = 1'b0;
        counter_read(4'h4, value);
        if (value != retire_pulses) begin
            $display("ERROR: a write changed INSTRET");
            errors = errors + 1;
        end
        counter_read(4'hC, value);
        if (value != 0) begin
            $display("ERROR: reserved counter offset reads %h", value);
            errors = errors + 1;
        end

        // Scratch: write all words, byte enables, read back.
        for (w = 0; w < 16; w = w + 1) begin
            shadow[w] = 32'h1000_0000 * w + 32'h0102_0304 * (w + 1);
            scratch_access(1, w, 4'hF, shadow[w]);
        end
        scratch_access(1, 3, 4'b0101, 32'hAABB_CCDD);
        shadow[3] = {shadow[3][31:24], 8'hBB, shadow[3][15:8], 8'hDD};
        for (w = 0; w < 16; w = w + 1) begin
            scratch_access(0, w, 4'hF, 0);
            if (x_rdata !== shadow[w]) begin
                $display("ERROR: scratch word %0d = %h, expected %h", w, x_rdata, shadow[w]);
                errors = errors + 1;
            end
        end
        scratch_access(1, 0, 4'hF, 32'h1);
        if (firmware_ready !== 1'b1) begin
            $display("ERROR: firmware_ready not set by word 0 bit 0");
            errors = errors + 1;
        end

        // Reset.
        rst_n = 1'b0;
        @(negedge clk);
        rst_n = 1'b1;
        counter_read(4'h4, value);
        if (value != 0 || firmware_ready !== 1'b0) begin
            $display("ERROR: reset did not clear counters/scratch");
            errors = errors + 1;
        end

        $display("COVER counters retire_pulses=%0d stall_cycles=%0d scratch_words=16", retire_pulses, stall_cycles);
        if (errors != 0)
            $fatal(1, "FAIL tb_counters_scratch: %0d errors", errors);
        $display("PASS tb_counters_scratch: counters exact, writes ignored, scratch read/write and reset correct");
        $finish;
    end

endmodule
