// =============================================================================
// uart_rx.v
// Group 18 - UART                                    Owner: Ambati N Nachekketh
//
// 8N1 serial receiver (contract section 7).
//
//   - rx is asynchronous; it passes through a two-flip-flop synchroniser.
//   - A falling edge starts a frame. Each bit (start, 8 data, stop) is
//     sampled three times around its centre and decided by majority vote,
//     which rejects single-cycle glitches.
//   - If the start bit votes 1, it was a glitch: back to idle.
//   - If the stop bit votes 0, the byte is dropped and frame_error pulses.
//     The receiver then waits until the line is idle (1) again before it
//     looks for the next start bit (recovery from breaks/noise).
//   - rx_valid pulses for one cycle with the byte in rx_data.
// =============================================================================
`timescale 1ns / 1ps

module uart_rx #(
    parameter CLKS_PER_BIT = 217
) (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       rx,
    output reg        rx_valid,
    output reg  [7:0] rx_data,
    output reg        frame_error
);

    localparam COUNT_BITS = $clog2(CLKS_PER_BIT);
    localparam MIDDLE     = CLKS_PER_BIT / 2;

    localparam [2:0] S_IDLE  = 3'd0;
    localparam [2:0] S_START = 3'd1;
    localparam [2:0] S_DATA  = 3'd2;
    localparam [2:0] S_STOP  = 3'd3;
    localparam [2:0] S_BREAK = 3'd4;     // wait for idle line after a framing error

    // ---- Synchroniser ----------------------------------------------------------
    (* ASYNC_REG = "TRUE" *) reg rx_meta;
    (* ASYNC_REG = "TRUE" *) reg rx_sync;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            rx_meta <= 1'b1;
            rx_sync <= 1'b1;
        end else begin
            rx_meta <= rx;
            rx_sync <= rx_meta;
        end
    end

    // ---- Receiver ----------------------------------------------------------------
    reg [2:0]            state;
    reg [COUNT_BITS-1:0] clock_in_bit;   // 0 .. CLKS_PER_BIT-1
    reg [2:0]            bit_number;     // data bit 0..7
    reg [1:0]            ones;           // samples equal to 1 (of 3)
    reg [7:0]            data_shift;

    wire sample_now = (clock_in_bit == MIDDLE - 1) ||
                      (clock_in_bit == MIDDLE)     ||
                      (clock_in_bit == MIDDLE + 1);
    wire decide_now = (clock_in_bit == MIDDLE + 1);
    wire bit_end    = (clock_in_bit == CLKS_PER_BIT - 1);

    // Majority of three samples, including the sample taken this cycle.
    wire [1:0] ones_now   = ones + (rx_sync ? 2'd1 : 2'd0);
    wire       bit_is_one = (ones_now >= 2'd2);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state        <= S_IDLE;
            clock_in_bit <= {COUNT_BITS{1'b0}};
            bit_number   <= 3'd0;
            ones         <= 2'd0;
            data_shift   <= 8'd0;
            rx_valid     <= 1'b0;
            rx_data      <= 8'd0;
            frame_error  <= 1'b0;
        end else begin
            rx_valid    <= 1'b0;
            frame_error <= 1'b0;

            if (state != S_IDLE && state != S_BREAK) begin
                clock_in_bit <= bit_end ? {COUNT_BITS{1'b0}} : clock_in_bit + 1'b1;
                if (sample_now)
                    ones <= decide_now ? 2'd0 : ones_now;
            end

            case (state)
                S_IDLE: begin
                    clock_in_bit <= {COUNT_BITS{1'b0}};
                    ones         <= 2'd0;
                    if (!rx_sync)
                        state <= S_START;       // first low sample = start of frame
                end

                S_START: begin
                    if (decide_now && bit_is_one)
                        state <= S_IDLE;        // glitch, not a real start bit
                    else if (bit_end) begin
                        state      <= S_DATA;
                        bit_number <= 3'd0;
                    end
                end

                S_DATA: begin
                    if (decide_now)
                        data_shift <= {bit_is_one, data_shift[7:1]};   // LSB first
                    if (bit_end) begin
                        if (bit_number == 3'd7)
                            state <= S_STOP;
                        bit_number <= bit_number + 3'd1;
                    end
                end

                S_STOP: begin
                    if (decide_now) begin
                        if (bit_is_one) begin
                            rx_valid <= 1'b1;
                            rx_data  <= data_shift;
                            state    <= S_IDLE;  // ready for the next start bit
                        end else begin
                            frame_error <= 1'b1;
                            state       <= S_BREAK;
                        end
                    end
                end

                S_BREAK: begin
                    if (rx_sync)
                        state <= S_IDLE;
                end

                default: state <= S_IDLE;
            endcase
        end
    end

endmodule
