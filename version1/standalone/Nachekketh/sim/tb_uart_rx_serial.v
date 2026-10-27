// =============================================================================
// tb_uart_rx_serial.v
// Group 18 - UART testbench                          Owner: Ambati N Nachekketh
//
// Controlled serial stimulus into uart_rx at the board divider (217 clocks
// per bit at 25 MHz). The line is driven with real-time bit lengths:
//   - all 256 byte values at exactly 115200 baud (8680.56 ns per bit)
//   - 2.5 % fast and 2.5 % slow senders
//   - a one-cycle glitch on the idle line (no byte, no error)
//   - a short start pulse (glitch, rejected by the majority vote)
//   - a bad stop bit: frame_error, no byte, then a long break; the next
//     byte after the line returns high must be received correctly
//   - reset in the middle of a frame
// =============================================================================
`timescale 1ps / 1ps

module tb_uart_rx_serial;

    reg clk = 1'b0;
    always #20000 clk = ~clk;                    // 25 MHz (40 ns)

    reg  rst_n = 1'b0;
    reg  line  = 1'b1;
    wire rx_valid;
    wire [7:0] rx_data;
    wire frame_error;

    uart_rx #(.CLKS_PER_BIT(217)) dut (
        .clk         (clk),
        .rst_n       (rst_n),
        .rx          (line),
        .rx_valid    (rx_valid),
        .rx_data     (rx_data),
        .frame_error (frame_error)
    );

    // ---- Monitor ----------------------------------------------------------------------
    integer bytes_seen  = 0;
    integer errors_seen = 0;
    reg [7:0] last_byte;

    always @(posedge clk) begin
        if (rx_valid) begin
            bytes_seen = bytes_seen + 1;
            last_byte  = rx_data;
        end
        if (frame_error)
            errors_seen = errors_seen + 1;
    end

    // ---- Serial driver ------------------------------------------------------------------
    real bit_ps;

    task send_frame;
        input [7:0] value;
        input       stop_level;
        integer n;
        begin
            line = 1'b0;
            #(bit_ps);
            for (n = 0; n < 8; n = n + 1) begin
                line = value[n];
                #(bit_ps);
            end
            line = stop_level;
            #(bit_ps);
            line = 1'b1;
        end
    endtask

    // ---- Noise injection (uses the receiver's bit timer to aim the spike) ----
    // The synchroniser delays the line by two clocks, so flipping the line
    // while the timer holds MIDDLE-1 corrupts the sample taken at MIDDLE+1,
    // the last of the three votes. The timer is read right at the clock edge,
    // before it updates, so the edge that shows MIDDLE-2 is the right one.
    integer spikes_injected = 0;

    task inject_spikes;
        integer bit_count;
        begin
            for (bit_count = 0; bit_count < 3; bit_count = bit_count + 1) begin
                @(posedge clk);
                while (!(dut.state == 3'd2 && dut.clock_in_bit == (217 / 2) - 2))
                    @(posedge clk);
                #1000;
                force line = ~line;
                @(posedge clk);
                #1000;
                release line;
                spikes_injected = spikes_injected + 1;
                // wait for the next bit
                repeat (150) @(posedge clk);
            end
        end
    endtask

    integer errors = 0;
    integer value;
    integer bytes_before;
    integer rate;

    task expect_byte;
        input [7:0] value_expected;
        begin
            #(bit_ps);       // allow the receiver to finish the stop bit
            if (bytes_seen != bytes_before + 1 || last_byte !== value_expected) begin
                $display("ERROR: expected byte %h, got %0d new bytes, last %h",
                         value_expected, bytes_seen - bytes_before, last_byte);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        bit_ps = 1.0e12 / 115200.0;              // 8,680,555 ps
        #200000;
        rst_n = 1'b1;
        #(bit_ps);

        // All byte values at the exact baud rate, then 2.5 % fast and slow.
        for (rate = 0; rate < 3; rate = rate + 1) begin
            if (rate == 1) bit_ps = 1.0e12 / (115200.0 * 1.025);
            if (rate == 2) bit_ps = 1.0e12 / (115200.0 * 0.975);
            for (value = 0; value < 256; value = value + 1) begin
                bytes_before = bytes_seen;
                send_frame(value, 1'b1);
                expect_byte(value);
            end
        end
        bit_ps = 1.0e12 / 115200.0;

        // One-cycle glitch on the idle line.
        bytes_before = bytes_seen;
        line = 1'b0;
        #40000;
        line = 1'b1;
        #(bit_ps * 12);
        if (bytes_seen != bytes_before || errors_seen != 0) begin
            $display("ERROR: glitch produced a byte or an error");
            errors = errors + 1;
        end

        // Short false start (one third of a bit): rejected.
        line = 1'b0;
        #(bit_ps / 3);
        line = 1'b1;
        #(bit_ps * 12);
        if (bytes_seen != bytes_before || errors_seen != 0) begin
            $display("ERROR: short start pulse was accepted");
            errors = errors + 1;
        end

        // One-cycle noise spikes timed to hit the deciding sample of data
        // bits: the majority vote must still give the right byte.
        for (value = 0; value < 64; value = value + 1) begin
            bytes_before = bytes_seen;
            fork
                send_frame(value * 4 + 1, 1'b1);
                inject_spikes;
            join
            expect_byte(value * 4 + 1);
        end
        if (spikes_injected < 64) begin
            $display("ERROR: only %0d noise spikes were injected", spikes_injected);
            errors = errors + 1;
        end

        // Bad stop bit, followed by a break (line low for 3 bit times).
        bytes_before = bytes_seen;
        send_frame(8'hC3, 1'b0);
        line = 1'b0;
        #(bit_ps * 3);
        line = 1'b1;
        #(bit_ps * 2);
        if (bytes_seen != bytes_before || errors_seen != 1) begin
            $display("ERROR: framing error not reported correctly (bytes %0d, errors %0d)",
                     bytes_seen - bytes_before, errors_seen);
            errors = errors + 1;
        end
        bytes_before = bytes_seen;
        send_frame(8'h5A, 1'b1);
        expect_byte(8'h5A);

        // Reset in the middle of a frame, then a clean byte.
        line = 1'b0;
        #(bit_ps * 4);
        rst_n = 1'b0;
        #100000;
        rst_n = 1'b1;
        line  = 1'b1;
        #(bit_ps * 12);
        bytes_before = bytes_seen;
        send_frame(8'h96, 1'b1);
        expect_byte(8'h96);

        $display("COVER rx_serial bytes=%0d baud_offsets=0,+2.5,-2.5 percent glitch=1 false_start=1 data_bit_spikes=%0d framing_errors=%0d reset_mid_frame=1",
                 bytes_seen, spikes_injected, errors_seen);
        if (errors != 0)
            $fatal(1, "FAIL tb_uart_rx_serial: %0d errors", errors);
        $display("PASS tb_uart_rx_serial: 834 bytes (256 values at 3 baud offsets, 64 with noise spikes, 2 after recovery), glitches rejected, framing error recovered");
        $finish;
    end

endmodule
