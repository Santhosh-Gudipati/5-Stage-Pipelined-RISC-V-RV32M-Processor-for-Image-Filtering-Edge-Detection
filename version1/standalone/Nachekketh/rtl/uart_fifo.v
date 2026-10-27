// =============================================================================
// uart_fifo.v
// Group 18 - UART                                    Owner: Ambati N Nachekketh
//
// Synchronous first-in first-out buffer for received bytes.
//   - push is accepted when not full, or when a pop happens in the same
//     cycle (the pop frees a place). Otherwise push_dropped pulses.
//   - pop on an empty FIFO is ignored.
//   - read_data is the oldest byte (valid when !empty).
//   - flush empties the FIFO (a push in the same cycle is discarded).
// DEPTH must be a power of two.
// =============================================================================
`timescale 1ns / 1ps

module uart_fifo #(
    parameter DEPTH = 16,
    parameter WIDTH = 8
) (
    input  wire             clk,
    input  wire             rst_n,
    input  wire             flush,
    input  wire             push,
    input  wire [WIDTH-1:0] push_data,
    input  wire             pop,
    output wire [WIDTH-1:0] read_data,
    output wire             empty,
    output wire             full,
    output reg              push_dropped,
    output reg  [$clog2(DEPTH):0] count
);

    localparam PTR_BITS = $clog2(DEPTH);

    reg [WIDTH-1:0]    storage [0:DEPTH-1];
    reg [PTR_BITS-1:0] write_ptr;
    reg [PTR_BITS-1:0] read_ptr;

    assign empty     = (count == 0);
    assign full      = (count == DEPTH);
    assign read_data = storage[read_ptr];

    wire do_pop  = pop && !empty;
    wire do_push = push && (!full || do_pop);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            write_ptr    <= {PTR_BITS{1'b0}};
            read_ptr     <= {PTR_BITS{1'b0}};
            count        <= 0;
            push_dropped <= 1'b0;
        end else if (flush) begin
            write_ptr    <= {PTR_BITS{1'b0}};
            read_ptr     <= {PTR_BITS{1'b0}};
            count        <= 0;
            push_dropped <= 1'b0;
        end else begin
            push_dropped <= push && !do_push;

            if (do_push) begin
                storage[write_ptr] <= push_data;
                write_ptr          <= write_ptr + 1'b1;
            end
            if (do_pop)
                read_ptr <= read_ptr + 1'b1;

            if (do_push && !do_pop)
                count <= count + 1'b1;
            else if (do_pop && !do_push)
                count <= count - 1'b1;
        end
    end

endmodule
