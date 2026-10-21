// =============================================================================
// uart_tx.v
// Group 18 - UART                                    Owner: Ambati N Nachekketh
//
// 8N1 serial transmitter (contract section 7).
//   frame = start bit (0), data bits 0..7 (LSB first), stop bit (1)
//   every bit lasts CLKS_PER_BIT clock cycles (217 at 25 MHz = 115200 baud)
//
// tx_start is accepted only while tx_ready = 1; tx_data is captured then.
// tx_ready returns to 1 after the full stop bit has been sent.
// The line (tx) is 1 when idle and during reset.
// =============================================================================
`timescale 1ns / 1ps

module uart_tx #(
    parameter CLKS_PER_BIT = 217
) (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       tx_start,
    input  wire [7:0] tx_data,
    output wire       tx_ready,
    output reg        tx
);

    localparam COUNT_BITS = $clog2(CLKS_PER_BIT);

    reg                  sending;
    reg [9:0]            shifter;        // bits still to send, LSB goes out first
    reg [3:0]            bits_left;      // 10 bits per frame
    reg [COUNT_BITS-1:0] bit_timer;      // clocks left in the current bit

    assign tx_ready = !sending;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            sending   <= 1'b0;
            shifter   <= 10'h3FF;
            bits_left <= 4'd0;
            bit_timer <= {COUNT_BITS{1'b0}};
            tx        <= 1'b1;
        end else if (!sending) begin
            tx <= 1'b1;
            if (tx_start) begin
                // Load {stop, data, start}; the start bit goes out at once.
                shifter   <= {1'b1, tx_data, 1'b0};
                tx        <= 1'b0;
                bits_left <= 4'd10;
                bit_timer <= CLKS_PER_BIT - 1;
                sending   <= 1'b1;
            end
        end else if (bit_timer != 0) begin
            bit_timer <= bit_timer - 1'b1;
        end else begin
            // Current bit finished.
            bits_left <= bits_left - 4'd1;
            if (bits_left == 4'd1) begin
                sending <= 1'b0;                   // stop bit done
                tx      <= 1'b1;
            end else begin
                shifter   <= {1'b1, shifter[9:1]};
                tx        <= shifter[1];
                bit_timer <= CLKS_PER_BIT - 1;
            end
        end
    end

endmodule
