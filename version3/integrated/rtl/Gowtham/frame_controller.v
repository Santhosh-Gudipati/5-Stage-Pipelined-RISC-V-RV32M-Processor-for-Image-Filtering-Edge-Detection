// =============================================================================
// frame_controller.v
// Group 18 - Processing controller        Owner: Thotakura Gowtham Vijay Kasyap
//
// Walks a 2^COORD_BITS square input image in row-major order and produces every output
// pixel exactly once, in increasing index order (contract 5.5).
//
//   Border pixel   : read the pixel, write it unchanged.          2 cycles
//   Interior pixel : read the 9 window pixels (one per cycle),
//                    stream them to the datapath as taps, wait for
//                    the result, write it.                         12 cycles
//
// Timing of one interior pixel (cycle numbers relative to its first cycle):
//
//   cycle 0..8 : READ  - input BRAM read of tap 0..8
//   cycle 1..9 :         BRAM data returns -> tap_valid, tap 0..8
//   cycle 11   : WAIT  - res_valid (2 cycles after tap 8) -> output write
//   cycle 12   :         next pixel starts
//
// Frame time = (N-2)^2 * 12 + (4*N-4) * 2 busy cycles.
// N=64: 46,632 cycles; N=256: 776,232 cycles; datapath timing is unchanged.
//
// Handshake with the register bank (contract 4.1):
//   acc_start : one-cycle pulse; ignored while busy
//   acc_busy  : 1 from the edge after acc_start until the last write
//   acc_done  : 1 in the cycle of the last output write; busy is 0 after it
// =============================================================================
`timescale 1ns / 1ps

module frame_controller #(
    parameter COORD_BITS = 6
) (
    input  wire        clk,
    input  wire        rst_n,

    // Register bank handshake
    input  wire        acc_start,
    output reg         acc_busy,
    output wire        acc_done,

    // Input image buffer, read-only pixel port
    output wire        in_px_en,
    output wire [2*COORD_BITS-1:0] in_px_addr,
    input  wire [7:0]  in_px_rdata,

    // Output image buffer, write-only pixel port
    output wire        out_px_en,
    output wire        out_px_we,
    output wire [2*COORD_BITS-1:0] out_px_addr,
    output wire [7:0]  out_px_wdata,

    // Tap stream to the datapath
    output wire        tap_valid,
    output wire [3:0]  tap_index,
    output wire [7:0]  tap_pixel,
    output wire        tap_last,

    // Result from the datapath
    input  wire        res_valid,
    input  wire [7:0]  res_pixel
);

    // ---- States ------------------------------------------------------------------
    localparam [1:0] S_IDLE   = 2'd0;
    localparam [1:0] S_READ   = 2'd1;    // issue window reads (or the border read)
    localparam [1:0] S_BORDER = 2'd2;    // write the copied border pixel
    localparam [1:0] S_WAIT   = 2'd3;    // wait for the datapath result

    reg [1:0] state;
    reg [COORD_BITS-1:0] row;
    reg [COORD_BITS-1:0] col;
    reg [3:0] read_tap;                  // tap being read in S_READ

    // ---- Address generation -------------------------------------------------------
    wire        is_border;
    wire [2*COORD_BITS-1:0] tap_addr;

    neighbor_addr #(.COORD_BITS(COORD_BITS)) address_unit (
        .row       (row),
        .col       (col),
        .tap       (read_tap),
        .is_border (is_border),
        .addr      (tap_addr)
    );

    wire [2*COORD_BITS-1:0] pixel_index = {row, col};
    wire        last_pixel  = (row == {COORD_BITS{1'b1}}) && (col == {COORD_BITS{1'b1}});

    // ---- Input reads -----------------------------------------------------------------
    // Border pixels read the centre (tap 4 address equals the pixel itself).
    assign in_px_en   = (state == S_READ);
    assign in_px_addr = is_border ? pixel_index : tap_addr;

    // The BRAM answers one cycle later; remember which tap was read.
    reg       tap_pending;
    reg [3:0] tap_pending_index;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            tap_pending       <= 1'b0;
            tap_pending_index <= 4'd0;
        end else begin
            tap_pending       <= (state == S_READ) && !is_border;
            tap_pending_index <= read_tap;
        end
    end

    assign tap_valid = tap_pending;
    assign tap_index = tap_pending_index;
    assign tap_pixel = in_px_rdata;
    assign tap_last  = tap_pending && (tap_pending_index == 4'd8);

    // ---- Output writes ---------------------------------------------------------------
    wire write_border = (state == S_BORDER);
    wire write_result = (state == S_WAIT) && res_valid;
    wire write_now    = write_border || write_result;

    assign out_px_en    = write_now;
    assign out_px_we    = write_now;
    assign out_px_addr  = pixel_index;
    assign out_px_wdata = write_border ? in_px_rdata : res_pixel;

    assign acc_done = write_now && last_pixel;

    // ---- State machine -------------------------------------------------------------
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state    <= S_IDLE;
            acc_busy <= 1'b0;
            row      <= {COORD_BITS{1'b0}};
            col      <= {COORD_BITS{1'b0}};
            read_tap <= 4'd0;
        end else begin
            case (state)
                S_IDLE: begin
                    if (acc_start) begin
                        acc_busy <= 1'b1;
                        row      <= {COORD_BITS{1'b0}};
                        col      <= {COORD_BITS{1'b0}};
                        read_tap <= 4'd0;
                        state    <= S_READ;
                    end
                end

                S_READ: begin
                    if (is_border) begin
                        state <= S_BORDER;
                    end else if (read_tap == 4'd8) begin
                        read_tap <= 4'd0;
                        state    <= S_WAIT;
                    end else begin
                        read_tap <= read_tap + 4'd1;
                    end
                end

                S_BORDER, S_WAIT: begin
                    if (write_now) begin
                        if (last_pixel) begin
                            acc_busy <= 1'b0;
                            state    <= S_IDLE;
                        end else begin
                            // Next pixel in row-major order.
                            col   <= col + 1'b1;
                            if (col == {COORD_BITS{1'b1}})
                                row <= row + 1'b1;
                            state <= S_READ;
                        end
                    end
                end

                default: begin
                    state    <= S_IDLE;
                    acc_busy <= 1'b0;
                end
            endcase
        end
    end

endmodule
