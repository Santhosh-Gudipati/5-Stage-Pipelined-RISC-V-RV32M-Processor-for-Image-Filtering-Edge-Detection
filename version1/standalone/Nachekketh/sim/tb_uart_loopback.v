// =============================================================================
// tb_uart_loopback.v
// Group 18 - UART testbench                          Owner: Ambati N Nachekketh
//
// uart_tx output wired straight into uart_rx.
//   Part 1 (board divider, CLKS_PER_BIT = 217): 300 bytes including 0x00,
//          0xFF, 0x55, 0xAA; bit length and frame length measured on the line.
//   Part 2 (fast divider, CLKS_PER_BIT = 16): 3000 random bytes sent back to
//          back (a new byte as soon as tx_ready returns).
// Every received byte must equal the sent byte, in order, with no framing
// error.
// =============================================================================
`timescale 1ns / 1ps

module tb_uart_loopback;

    reg clk = 1'b0;
    always #20 clk = ~clk;                       // 25 MHz

    reg rst_n = 1'b0;

    // ---- Board-divider pair ------------------------------------------------------
    reg        slow_start = 1'b0;
    reg  [7:0] slow_data  = 8'd0;
    wire       slow_ready;
    wire       slow_line;
    wire       slow_valid;
    wire [7:0] slow_rx_data;
    wire       slow_error;

    uart_tx #(.CLKS_PER_BIT(217)) slow_tx (
        .clk (clk), .rst_n (rst_n), .tx_start (slow_start), .tx_data (slow_data),
        .tx_ready (slow_ready), .tx (slow_line)
    );
    uart_rx #(.CLKS_PER_BIT(217)) slow_rx (
        .clk (clk), .rst_n (rst_n), .rx (slow_line), .rx_valid (slow_valid),
        .rx_data (slow_rx_data), .frame_error (slow_error)
    );

    // ---- Fast pair ---------------------------------------------------------------
    reg        fast_start = 1'b0;
    reg  [7:0] fast_data  = 8'd0;
    wire       fast_ready;
    wire       fast_line;
    wire       fast_valid;
    wire [7:0] fast_rx_data;
    wire       fast_error;

    uart_tx #(.CLKS_PER_BIT(16)) fast_tx (
        .clk (clk), .rst_n (rst_n), .tx_start (fast_start), .tx_data (fast_data),
        .tx_ready (fast_ready), .tx (fast_line)
    );
    uart_rx #(.CLKS_PER_BIT(16)) fast_rx (
        .clk (clk), .rst_n (rst_n), .rx (fast_line), .rx_valid (fast_valid),
        .rx_data (fast_rx_data), .frame_error (fast_error)
    );

    // ---- Scoreboards -----------------------------------------------------------------
    reg [7:0] slow_sent [0:511];
    reg [7:0] fast_sent [0:4095];
    integer slow_tx_count = 0;
    integer slow_rx_count = 0;
    integer fast_tx_count = 0;
    integer fast_rx_count = 0;
    integer errors        = 0;

    always @(posedge clk) begin
        if (slow_valid) begin
            if (slow_rx_data !== slow_sent[slow_rx_count]) begin
                $display("ERROR: board divider byte %0d: got %h expected %h",
                         slow_rx_count, slow_rx_data, slow_sent[slow_rx_count]);
                errors = errors + 1;
            end
            slow_rx_count = slow_rx_count + 1;
        end
        if (fast_valid) begin
            if (fast_rx_data !== fast_sent[fast_rx_count]) begin
                $display("ERROR: fast byte %0d: got %h expected %h",
                         fast_rx_count, fast_rx_data, fast_sent[fast_rx_count]);
                errors = errors + 1;
            end
            fast_rx_count = fast_rx_count + 1;
        end
        if (slow_error || fast_error) begin
            $display("ERROR: unexpected framing error");
            errors = errors + 1;
        end
    end

    // ---- Line timing measurement (board divider) ---------------------------------
    integer low_start   = -1;
    integer cycle       = 0;
    integer start_bit_cycles;
    integer frame_cycles;
    integer frame_begin;

    always @(posedge clk) cycle = cycle + 1;

    integer seed = 115200;
    integer i;

    initial begin
        repeat (3) @(negedge clk);
        rst_n = 1'b1;
        @(negedge clk);

        // ---- Part 1: board divider, with timing measurement on byte 0x00 -----
        for (i = 0; i < 300; i = i + 1) begin
            while (!slow_ready) @(negedge clk);
            case (i)
                0: slow_data = 8'h00;
                1: slow_data = 8'hFF;
                2: slow_data = 8'h55;
                3: slow_data = 8'hAA;
                default: slow_data = $random(seed);
            endcase
            slow_sent[i]  = slow_data;
            slow_start    = 1'b1;
            @(negedge clk);
            // The start was accepted on the rising edge just passed; cycle
            // now counts that edge, so later edges are counted from here.
            frame_begin   = cycle;
            slow_start    = 1'b0;
            slow_tx_count = slow_tx_count + 1;

            if (i == 0) begin
                // Byte 0x00: the line stays low for start + 8 data bits.
                while (slow_line == 1'b0) @(negedge clk);
                start_bit_cycles = cycle - frame_begin;
                while (!slow_ready) @(negedge clk);
                frame_cycles = cycle - frame_begin;
                if (start_bit_cycles != 9 * 217 || frame_cycles != 10 * 217) begin
                    $display("ERROR: line timing low=%0d frame=%0d (expected %0d and %0d)",
                             start_bit_cycles, frame_cycles, 9 * 217, 10 * 217);
                    errors = errors + 1;
                end
            end
        end
        while (slow_rx_count < 300) @(negedge clk);

        // ---- Part 2: fast divider, back to back -----------------------------------
        for (i = 0; i < 3000; i = i + 1) begin
            while (!fast_ready) @(negedge clk);
            fast_data    = $random(seed);
            fast_sent[i] = fast_data;
            fast_start   = 1'b1;
            @(negedge clk);
            fast_start    = 1'b0;
            fast_tx_count = fast_tx_count + 1;
        end
        repeat (400) @(negedge clk);

        $display("COVER loopback board_divider_bytes=%0d fast_bytes=%0d frame_cycles=%0d bit_cycles=%0d",
                 slow_rx_count, fast_rx_count, frame_cycles, frame_cycles / 10);
        if (errors != 0 || slow_rx_count != 300 || fast_rx_count != 3000)
            $fatal(1, "FAIL tb_uart_loopback: %0d errors, %0d/%0d bytes", errors, slow_rx_count, fast_rx_count);
        $display("PASS tb_uart_loopback: 3300 bytes in order, 217 clocks per bit at the board divider");
        $finish;
    end

    initial begin
        #400_000_000;
        $fatal(1, "TIMEOUT tb_uart_loopback");
    end

endmodule
