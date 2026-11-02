// =============================================================================
// uart_periph.v
// Group 18 - UART                                    Owner: Ambati N Nachekketh
//
// UART peripheral on the interconnect slave port (contract sections 3.1, 7).
//
//   Offset  Name    Access  Behaviour
//   0x0     TXDATA  W       send bits 7:0; waits (s_ready = 0) while the
//                           transmitter is busy. Reads return 0.
//   0x4     STATUS  R       bit0 TX_READY, bit1 RX_AVAIL,
//                           bit2 RX_OVERFLOW (sticky), bit3 RX_FRAME_ERROR (sticky)
//   0x8     RXDATA  R       oldest received byte, removed by the read;
//                           waits while the receive FIFO is empty
//   0xC     CTRL    W       bit0 clear error flags, bit1 empty the RX FIFO
//
// Read data is registered: valid in the cycle after the read is accepted.
// The interconnect only forwards aligned 32-bit accesses (s_be ignored).
// =============================================================================
`timescale 1ns / 1ps

module uart_periph #(
    parameter CLKS_PER_BIT = 217,
    parameter FIFO_DEPTH   = 16
) (
    input  wire        clk,
    input  wire        rst_n,

    // Slave port
    input  wire        s_req,
    input  wire        s_we,
    input  wire [3:0]  s_addr,
    input  wire [3:0]  s_be,
    input  wire [31:0] s_wdata,
    output wire        s_ready,
    output reg  [31:0] s_rdata,

    // Serial pins
    input  wire        uart_rx,
    output wire        uart_tx,

    // Status for LEDs
    output reg         rx_overflow,
    output reg         rx_frame_error
);

    `include "g18_contract.vh"

    // ---- Transmitter -------------------------------------------------------------
    wire tx_ready;
    wire tx_write = s_req && s_we && (s_addr == G18_UART_TXDATA);

    uart_tx #(
        .CLKS_PER_BIT (CLKS_PER_BIT)
    ) transmitter (
        .clk      (clk),
        .rst_n    (rst_n),
        .tx_start (tx_write && tx_ready),
        .tx_data  (s_wdata[7:0]),
        .tx_ready (tx_ready),
        .tx       (uart_tx)
    );

    // ---- Receiver and FIFO ------------------------------------------------------------
    wire       byte_valid;
    wire [7:0] byte_data;
    wire       byte_bad;

    uart_rx #(
        .CLKS_PER_BIT (CLKS_PER_BIT)
    ) receiver (
        .clk         (clk),
        .rst_n       (rst_n),
        .rx          (uart_rx),
        .rx_valid    (byte_valid),
        .rx_data     (byte_data),
        .frame_error (byte_bad)
    );

    wire       rx_read  = s_req && !s_we && (s_addr == G18_UART_RXDATA);
    wire       ctrl_write = s_req && s_we && (s_addr == G18_UART_CTRL);
    wire       fifo_empty;
    wire       fifo_full;
    wire       fifo_dropped;
    wire [7:0] fifo_head;
    wire [$clog2(FIFO_DEPTH):0] fifo_count;

    uart_fifo #(
        .DEPTH (FIFO_DEPTH),
        .WIDTH (8)
    ) rx_fifo (
        .clk          (clk),
        .rst_n        (rst_n),
        .flush        (ctrl_write && s_wdata[1]),
        .push         (byte_valid),
        .push_data    (byte_data),
        .pop          (rx_read && !fifo_empty),
        .read_data    (fifo_head),
        .empty        (fifo_empty),
        .full         (fifo_full),
        .push_dropped (fifo_dropped),
        .count        (fifo_count)
    );

    // ---- Wait states -----------------------------------------------------------------
    assign s_ready = !(tx_write && !tx_ready) && !(rx_read && fifo_empty);

    wire accepted = s_req && s_ready;

    // ---- Sticky error flags ------------------------------------------------------------
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            rx_overflow    <= 1'b0;
            rx_frame_error <= 1'b0;
        end else begin
            if (ctrl_write && s_wdata[0]) begin
                rx_overflow    <= 1'b0;
                rx_frame_error <= 1'b0;
            end
            // A new event in the same cycle as a clear wins.
            if (fifo_dropped)
                rx_overflow <= 1'b1;
            if (byte_bad)
                rx_frame_error <= 1'b1;
        end
    end

    // ---- Registered read data -------------------------------------------------------
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            s_rdata <= 32'd0;
        end else if (accepted && !s_we) begin
            case (s_addr)
                G18_UART_STATUS: s_rdata <= {28'd0, rx_frame_error, rx_overflow, !fifo_empty, tx_ready};
                G18_UART_RXDATA: s_rdata <= {24'd0, fifo_head};
                default:         s_rdata <= 32'd0;
            endcase
        end
    end

endmodule
