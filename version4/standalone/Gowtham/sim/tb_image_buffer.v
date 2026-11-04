// =============================================================================
// tb_image_buffer.v
// Group 18 - Gowtham's testbench          Owner: Thotakura Gowtham Vijay Kasyap
//
// Checks image_buffer against a simple byte-array shadow model kept in the
// testbench:
//   1. initial contents from a hex file, seen through both ports
//   2. CPU writes with all 16 byte-enable patterns
//   3. pixel-port writes into every byte lane, read back as CPU words
//   4. exact one-cycle read latency on both ports
//   5. 6000 random operations, CPU and pixel port in the same cycle
//   6. lock: CPU waits (s_ready = 0) and cannot change the buffer
// =============================================================================
`timescale 1ns / 1ps

module tb_image_buffer;

    reg clk = 1'b0;
    always #20 clk = ~clk;

    reg         lock     = 1'b0;
    reg         s_req    = 1'b0;
    reg         s_we     = 1'b0;
    reg  [11:0] s_addr   = 12'd0;
    reg  [3:0]  s_be     = 4'd0;
    reg  [31:0] s_wdata  = 32'd0;
    wire        s_ready;
    wire [31:0] s_rdata;
    reg         px_en    = 1'b0;
    reg         px_we    = 1'b0;
    reg  [11:0] px_addr  = 12'd0;
    reg  [7:0]  px_wdata = 8'd0;
    wire [7:0]  px_rdata;

    image_buffer #(
        .INIT_FILE ("img_index.hex")
    ) dut (
        .clk      (clk),
        .lock     (lock),
        .s_req    (s_req),
        .s_we     (s_we),
        .s_addr   (s_addr),
        .s_be     (s_be),
        .s_wdata  (s_wdata),
        .s_ready  (s_ready),
        .s_rdata  (s_rdata),
        .px_en    (px_en),
        .px_we    (px_we),
        .px_addr  (px_addr),
        .px_wdata (px_wdata),
        .px_rdata (px_rdata)
    );

    // ---- Shadow model: 4096 bytes -------------------------------------------
    reg [7:0]  shadow [0:4095];
    reg [31:0] init_words [0:1023];

    integer errors = 0;
    integer i;
    integer b;
    integer seed = 31337;

    function [31:0] shadow_word;
        input integer word;
        begin
            shadow_word = {shadow[word*4+3], shadow[word*4+2], shadow[word*4+1], shadow[word*4]};
        end
    endfunction

    // Pending reads, checked exactly one cycle later.
    reg        cpu_read_pending = 1'b0;
    reg [31:0] cpu_read_expect;
    reg        px_read_pending  = 1'b0;
    reg [7:0]  px_read_expect;
    integer    cpu_reads = 0;
    integer    px_reads  = 0;

    // Present one cycle of operations at the falling edge; the rising edge
    // performs them; results of reads are checked at the next falling edge.
    task cycle_ops;
        input        do_cpu;
        input        cpu_write;
        input [9:0]  cpu_word;
        input [3:0]  cpu_be;
        input [31:0] cpu_data;
        input        do_px;
        input        px_write;
        input [11:0] pixel;
        input [7:0]  pixel_data;
        begin
            s_req    = do_cpu;
            s_we     = cpu_write;
            s_addr   = {cpu_word, 2'b00};
            s_be     = cpu_be;
            s_wdata  = cpu_data;
            px_en    = do_px;
            px_we    = px_write;
            px_addr  = pixel;
            px_wdata = pixel_data;

            // Expected read data = contents before this cycle's writes.
            if (do_cpu && !cpu_write && !lock) begin
                cpu_read_pending = 1'b1;
                cpu_read_expect  = shadow_word(cpu_word);
            end
            if (do_px && !px_write) begin
                px_read_pending = 1'b1;
                px_read_expect  = shadow[pixel];
            end

            @(posedge clk);
            #1;
            if (do_cpu && cpu_write && !lock) begin
                for (b = 0; b < 4; b = b + 1)
                    if (cpu_be[b])
                        shadow[cpu_word*4 + b] = cpu_data[b*8 +: 8];
            end
            if (do_px && px_write)
                shadow[pixel] = pixel_data;

            @(negedge clk);
            s_req = 1'b0;
            px_en = 1'b0;
            if (cpu_read_pending) begin
                if (s_rdata !== cpu_read_expect) begin
                    $display("ERROR: CPU read word %0d = %h, expected %h", cpu_word, s_rdata, cpu_read_expect);
                    errors = errors + 1;
                end
                cpu_read_pending = 1'b0;
                cpu_reads = cpu_reads + 1;
            end
            if (px_read_pending) begin
                if (px_rdata !== px_read_expect) begin
                    $display("ERROR: pixel read %0d = %h, expected %h", pixel, px_rdata, px_read_expect);
                    errors = errors + 1;
                end
                px_read_pending = 1'b0;
                px_reads = px_reads + 1;
            end
        end
    endtask

    reg [9:0]  rand_word;
    reg [11:0] rand_pixel;
    integer    lock_cycles;

    initial begin
        $readmemh("img_index.hex", init_words);
        for (i = 0; i < 1024; i = i + 1)
            for (b = 0; b < 4; b = b + 1)
                shadow[i*4 + b] = init_words[i][b*8 +: 8];

        @(negedge clk);

        // 1. Initial contents through both ports
        for (i = 0; i < 1024; i = i + 1)
            cycle_ops(1, 0, i, 4'hF, 0, 1, 0, i * 4 + (i % 4), 0);

        // 2. All byte-enable patterns
        for (i = 0; i < 16; i = i + 1) begin
            cycle_ops(1, 1, 100 + i, i, 32'hA1B2C3D4 + i, 0, 0, 0, 0);
            cycle_ops(1, 0, 100 + i, 4'hF, 0, 0, 0, 0, 0);
        end

        // 3. Pixel writes to every lane, read back as words
        for (i = 0; i < 64; i = i + 1)
            cycle_ops(0, 0, 0, 0, 0, 1, 1, 2048 + i, 8'hF0 - i);
        for (i = 0; i < 16; i = i + 1)
            cycle_ops(1, 0, 512 + i, 4'hF, 0, 0, 0, 0, 0);

        // 4/5. Random mixed traffic (different words when both write)
        for (i = 0; i < 6000; i = i + 1) begin
            rand_word  = $random(seed);
            rand_pixel = $random(seed);
            if (rand_pixel[11:2] == rand_word)
                rand_pixel = rand_pixel ^ 12'h400;
            cycle_ops($random(seed), $random(seed), rand_word, $random(seed), $random(seed),
                      $random(seed), $random(seed), rand_pixel, $random(seed));
        end

        // 6. Lock: a CPU write must wait and must not change the memory.
        lock = 1'b1;
        s_req   = 1'b1;
        s_we    = 1'b1;
        s_addr  = 12'd40;            // word 10
        s_be    = 4'hF;
        s_wdata = 32'hDEADBEEF;
        for (lock_cycles = 0; lock_cycles < 20; lock_cycles = lock_cycles + 1) begin
            #1;
            if (s_ready !== 1'b0) begin
                $display("ERROR: s_ready high while locked");
                errors = errors + 1;
            end
            @(negedge clk);
        end
        s_req = 1'b0;
        cycle_ops(0, 0, 0, 0, 0, 1, 0, 40, 0);   // pixel port still works
        cycle_ops(0, 0, 0, 0, 0, 1, 0, 43, 0);
        lock = 1'b0;
        #1;
        if (s_ready !== 1'b1) begin
            $display("ERROR: s_ready low after unlock");
            errors = errors + 1;
        end
        cycle_ops(1, 1, 10, 4'hF, 32'hDEADBEEF, 0, 0, 0, 0);
        cycle_ops(1, 0, 10, 4'hF, 0, 0, 0, 0, 0);

        // Final full comparison through the CPU port
        for (i = 0; i < 1024; i = i + 1)
            cycle_ops(1, 0, i, 4'hF, 0, 0, 0, 0, 0);

        $display("COVER image_buffer cpu_reads=%0d pixel_reads=%0d byte_enable_patterns=16 lock_cycles=20",
                 cpu_reads, px_reads);
        if (errors != 0)
            $fatal(1, "FAIL tb_image_buffer: %0d errors", errors);
        $display("PASS tb_image_buffer: contents, byte lanes, latency, random traffic and lock correct");
        $finish;
    end

endmodule
