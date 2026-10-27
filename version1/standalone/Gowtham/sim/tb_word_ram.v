// =============================================================================
// tb_word_ram.v
// Group 18 - Gowtham's testbench          Owner: Thotakura Gowtham Vijay Kasyap
//
// word_ram (8192 words, like DMEM) against a shadow model:
// initial file, all byte enables, one-cycle read latency, s_ready always 1,
// read-before-write behaviour and 20,000 random accesses over all addresses.
// =============================================================================
`timescale 1ns / 1ps

module tb_word_ram;

    reg clk = 1'b0;
    always #20 clk = ~clk;

    reg         s_req   = 1'b0;
    reg         s_we    = 1'b0;
    reg  [14:0] s_addr  = 15'd0;
    reg  [3:0]  s_be    = 4'd0;
    reg  [31:0] s_wdata = 32'd0;
    wire        s_ready;
    wire [31:0] s_rdata;

    word_ram #(
        .WORDS     (8192),
        .INIT_FILE ("img_random.hex")      // first 1024 words initialised
    ) dut (
        .clk     (clk),
        .s_req   (s_req),
        .s_we    (s_we),
        .s_addr  (s_addr),
        .s_be    (s_be),
        .s_wdata (s_wdata),
        .s_ready (s_ready),
        .s_rdata (s_rdata)
    );

    reg [31:0] shadow [0:8191];
    integer errors = 0;
    integer reads  = 0;
    integer writes = 0;
    integer i;
    integer b;
    integer seed = 2718;
    reg [31:0] expect_word;
    reg [12:0] word;

    task access;
        input        write;
        input [12:0] word_index;
        input [3:0]  be;
        input [31:0] data;
        begin
            s_req   = 1'b1;
            s_we    = write;
            s_addr  = {word_index, 2'b00};
            s_be    = be;
            s_wdata = data;
            expect_word = shadow[word_index];
            #1;
            if (s_ready !== 1'b1) begin
                $display("ERROR: s_ready not 1");
                errors = errors + 1;
            end
            @(posedge clk);
            #1;
            if (write) begin
                for (b = 0; b < 4; b = b + 1)
                    if (be[b])
                        shadow[word_index][b*8 +: 8] = data[b*8 +: 8];
                writes = writes + 1;
            end
            @(negedge clk);
            s_req = 1'b0;
            // Read-first: the registered word is the value before the write.
            if (s_rdata !== expect_word) begin
                $display("ERROR: word %0d read %h, expected %h", word_index, s_rdata, expect_word);
                errors = errors + 1;
            end
            reads = reads + 1;
        end
    endtask

    initial begin
        for (i = 0; i < 8192; i = i + 1)
            shadow[i] = 32'd0;
        $readmemh("img_random.hex", shadow, 0, 1023);

        @(negedge clk);
        for (i = 0; i < 1024; i = i + 1)
            access(0, i, 4'hF, 0);
        for (i = 0; i < 16; i = i + 1)
            access(1, 5000 + i, i, 32'h11223344 * (i + 1));
        for (i = 0; i < 16; i = i + 1)
            access(0, 5000 + i, 4'hF, 0);
        for (i = 0; i < 20000; i = i + 1) begin
            word = $random(seed);
            access($random(seed), word, $random(seed), $random(seed));
        end
        for (i = 0; i < 8192; i = i + 1)
            access(0, i, 4'hF, 0);

        $display("COVER word_ram accesses=%0d writes=%0d", reads, writes);
        if (errors != 0)
            $fatal(1, "FAIL tb_word_ram: %0d errors", errors);
        $display("PASS tb_word_ram: %0d accesses match the shadow model", reads);
        $finish;
    end

endmodule
