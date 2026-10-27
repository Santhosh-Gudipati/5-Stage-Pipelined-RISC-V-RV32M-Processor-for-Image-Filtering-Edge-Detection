// =============================================================================
// tb_uart_periph.v
// Group 18 - UART testbench                          Owner: Ambati N Nachekketh
//
// uart_periph through its slave port at the board divider (217 clocks/bit).
// A small bus master (tasks below) performs register accesses; an
// independent serial driver and decoder model the laptop side.
//
//   - TXDATA: 20 bytes in order on the line; writes wait while busy
//   - RXDATA: bytes from the line in order; a read on an empty FIFO waits
//     until a byte arrives
//   - FIFO boundary: 16 bytes fit, the 17th sets RX_OVERFLOW (sticky)
//   - framing error sets RX_FRAME_ERROR (sticky); CTRL bit0 clears both
//   - CTRL bit1 empties the FIFO
//   - STATUS bits, read-only/write-only behaviour, registered read latency
//   - reset in the middle of a transmission
// =============================================================================
`timescale 1ps / 1ps

module tb_uart_periph;

    localparam real CLK_PS = 40000.0;            // 25 MHz
    localparam CPB = 217;

    reg clk = 1'b0;
    always #20000 clk = ~clk;

    reg         rst_n   = 1'b0;
    reg         s_req   = 1'b0;
    reg         s_we    = 1'b0;
    reg  [3:0]  s_addr  = 4'd0;
    reg  [31:0] s_wdata = 32'd0;
    wire        s_ready;
    wire [31:0] s_rdata;
    reg         line_in = 1'b1;
    wire        line_out;
    wire        rx_overflow;
    wire        rx_frame_error;

    uart_periph #(.CLKS_PER_BIT(CPB), .FIFO_DEPTH(16)) dut (
        .clk            (clk),
        .rst_n          (rst_n),
        .s_req          (s_req),
        .s_we           (s_we),
        .s_addr         (s_addr),
        .s_be           (4'hF),
        .s_wdata        (s_wdata),
        .s_ready        (s_ready),
        .s_rdata        (s_rdata),
        .uart_rx        (line_in),
        .uart_tx        (line_out),
        .rx_overflow    (rx_overflow),
        .rx_frame_error (rx_frame_error)
    );

    integer errors = 0;

    // ---- Bus master ------------------------------------------------------------------
    integer wait_cycles;

    task bus_write;
        input [3:0]  offset;
        input [31:0] value;
        begin
            @(negedge clk);
            s_req = 1'b1; s_we = 1'b1; s_addr = offset; s_wdata = value;
            wait_cycles = 0;
            #1;
            while (!s_ready) begin
                @(negedge clk);
                #1;
                wait_cycles = wait_cycles + 1;
            end
            @(negedge clk);
            s_req = 1'b0; s_we = 1'b0;
        end
    endtask

    task bus_read;
        input  [3:0]  offset;
        output [31:0] value;
        begin
            @(negedge clk);
            s_req = 1'b1; s_we = 1'b0; s_addr = offset;
            wait_cycles = 0;
            #1;
            while (!s_ready) begin
                @(negedge clk);
                #1;
                wait_cycles = wait_cycles + 1;
            end
            @(negedge clk);                          // accepted on the edge just passed
            s_req = 1'b0;
            value = s_rdata;                         // registered data, one cycle later
        end
    endtask

    // ---- Laptop side: serial driver ------------------------------------------------
    real bit_ps;

    task serial_send;
        input [7:0] value;
        input       stop_level;
        integer n;
        begin
            line_in = 1'b0;
            #(bit_ps);
            for (n = 0; n < 8; n = n + 1) begin
                line_in = value[n];
                #(bit_ps);
            end
            line_in = stop_level;
            #(bit_ps);
            line_in = 1'b1;
            #(bit_ps);
        end
    endtask

    // ---- Laptop side: serial decoder (samples in the middle of each bit) ---------------
    reg [7:0] decoded [0:63];
    integer   decoded_count = 0;
    integer   n_bit;
    reg [7:0] shift_value;

    initial begin
        forever begin
            @(negedge line_out);
            if (rst_n) begin
                #(CPB * CLK_PS / 2);
                if (line_out == 1'b0) begin
                    for (n_bit = 0; n_bit < 8; n_bit = n_bit + 1) begin
                        #(CPB * CLK_PS);
                        shift_value[n_bit] = line_out;
                    end
                    #(CPB * CLK_PS);
                    if (line_out !== 1'b1) begin
                        $display("ERROR: bad stop bit from the transmitter");
                        errors = errors + 1;
                    end
                    decoded[decoded_count] = shift_value;
                    decoded_count = decoded_count + 1;
                end
            end
        end
    end

    // ---- Test sequence ---------------------------------------------------------------
    reg [31:0] value;
    integer i;
    integer max_tx_wait = 0;
    integer rx_wait     = 0;

    task check;
        input condition;
        input [8*60-1:0] message;
        begin
            if (!condition) begin
                $display("ERROR: %0s", message);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        bit_ps = 1.0e12 / 115200.0;
        #100000;
        rst_n = 1'b1;
        #200000;

        // Idle status
        bus_read(4'h4, value);
        check(value == 32'h1, "idle STATUS should be TX_READY only");
        bus_read(4'h0, value);
        check(value == 0, "TXDATA reads 0");
        bus_read(4'hC, value);
        check(value == 0, "CTRL reads 0");

        // Transmit 20 bytes; every write after the first must wait.
        for (i = 0; i < 20; i = i + 1) begin
            bus_write(4'h0, 32'hFFFFFF00 | (i * 13));
            if (wait_cycles > max_tx_wait)
                max_tx_wait = wait_cycles;
        end
        #(bit_ps * 12);
        check(decoded_count == 20, "20 bytes should be on the line");
        for (i = 0; i < 20; i = i + 1)
            check(decoded[i] == ((i * 13) & 8'hFF), "transmitted byte order/value");
        check(max_tx_wait > 2000, "TXDATA write did not wait while busy");

        // Writes to read-only registers are ignored.
        bus_write(4'h4, 32'hFFFF_FFFF);
        bus_write(4'h8, 32'hFFFF_FFFF);
        bus_read(4'h4, value);
        check(value == 32'h1, "STATUS changed by a write");

        // Receive 16 bytes: FIFO exactly full, no overflow.
        for (i = 0; i < 16; i = i + 1)
            serial_send(8'hA0 + i, 1'b1);
        bus_read(4'h4, value);
        check(value == 32'h3, "16 bytes: RX_AVAIL, no overflow");

        // 17th byte overflows; the first 16 stay intact.
        serial_send(8'hEE, 1'b1);
        bus_read(4'h4, value);
        check(value == 32'h7, "17th byte must set RX_OVERFLOW");
        for (i = 0; i < 16; i = i + 1) begin
            bus_read(4'h8, value);
            check(value == (8'hA0 + i), "RX byte order after overflow");
        end
        bus_read(4'h4, value);
        check(value == 32'h5, "FIFO empty, overflow still sticky");

        // A read of an empty FIFO waits until a byte arrives.
        fork
            begin
                bus_read(4'h8, value);
                rx_wait = wait_cycles;
            end
            begin
                #(bit_ps * 3);
                serial_send(8'h3C, 1'b1);
            end
        join
        check(value == 32'h3C && rx_wait > 1000, "RXDATA read on empty FIFO must wait for data");

        // Framing error, then clear both flags with CTRL bit0.
        serial_send(8'h81, 1'b0);
        #(bit_ps * 2);
        bus_read(4'h4, value);
        check(value == 32'hD, "framing error flag + overflow, FIFO empty");
        bus_write(4'hC, 32'h1);
        bus_read(4'h4, value);
        check(value == 32'h1, "CTRL bit0 clears error flags");

        // Recovery: a normal byte after the framing error.
        serial_send(8'h42, 1'b1);
        bus_read(4'h8, value);
        check(value == 32'h42, "byte after framing error");

        // CTRL bit1 empties the FIFO.
        for (i = 0; i < 5; i = i + 1)
            serial_send(i, 1'b1);
        bus_write(4'hC, 32'h2);
        bus_read(4'h4, value);
        check(value == 32'h1, "CTRL bit1 empties the FIFO");

        // Reset during a transmission: line returns to idle, flags clear.
        bus_write(4'h0, 32'h00);
        #(bit_ps * 3);
        rst_n = 1'b0;
        #100000;
        check(line_out == 1'b1, "TX line idle in reset");
        rst_n = 1'b1;
        #(bit_ps * 12);
        decoded_count = 0;
        bus_write(4'h0, 32'h99);
        #(bit_ps * 11);
        check(decoded_count == 1 && decoded[0] == 8'h99, "transmit after reset");

        $display("COVER uart_periph tx_bytes=20 rx_bytes=24 fifo_full=1 overflow=1 framing_error=1 flush=1 empty_read_wait=%0d tx_wait_max=%0d",
                 rx_wait, max_tx_wait);
        if (errors != 0)
            $fatal(1, "FAIL tb_uart_periph: %0d errors", errors);
        $display("PASS tb_uart_periph: registers, FIFO boundary, waits, errors and recovery correct at 217 clocks/bit");
        $finish;
    end

    initial begin
        #200_000_000_000;
        $fatal(1, "TIMEOUT tb_uart_periph");
    end

endmodule
