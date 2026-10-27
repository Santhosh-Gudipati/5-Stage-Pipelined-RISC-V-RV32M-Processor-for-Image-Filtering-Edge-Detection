// =============================================================================
// tb_uart_fifo.v
// Group 18 - UART testbench                          Owner: Ambati N Nachekketh
//
// uart_fifo (depth 16) against a queue model in the testbench:
//   fill to exactly 16, push when full (dropped), push + pop when full
//   (accepted), pop when empty (ignored), flush, reset, and 20,000 random
//   cycles. empty/full/count/read_data are checked every cycle.
// =============================================================================
`timescale 1ns / 1ps

module tb_uart_fifo;

    reg clk = 1'b0;
    always #20 clk = ~clk;

    reg        rst_n     = 1'b0;
    reg        flush     = 1'b0;
    reg        push      = 1'b0;
    reg  [7:0] push_data = 8'd0;
    reg        pop       = 1'b0;
    wire [7:0] read_data;
    wire       empty;
    wire       full;
    wire       push_dropped;
    wire [4:0] count;

    uart_fifo #(.DEPTH(16), .WIDTH(8)) dut (
        .clk          (clk),
        .rst_n        (rst_n),
        .flush        (flush),
        .push         (push),
        .push_data    (push_data),
        .pop          (pop),
        .read_data    (read_data),
        .empty        (empty),
        .full         (full),
        .push_dropped (push_dropped),
        .count        (count)
    );

    // ---- Queue model --------------------------------------------------------------
    reg [7:0] model [0:15];
    integer   model_count = 0;
    integer   errors      = 0;
    integer   drops       = 0;
    integer   full_seen   = 0;
    integer   both_full   = 0;
    integer   k;
    reg       expect_drop;

    task check_state;
        begin
            if (count !== model_count || empty !== (model_count == 0) ||
                full !== (model_count == 16) ||
                (model_count != 0 && read_data !== model[0])) begin
                $display("ERROR: count %0d/%0d empty %b full %b head %h/%h",
                         count, model_count, empty, full, read_data, model[0]);
                errors = errors + 1;
            end
        end
    endtask

    // One cycle: apply inputs, update the model, check after the edge.
    task step;
        input do_push;
        input [7:0] data;
        input do_pop;
        input do_flush;
        integer will_pop;
        integer will_push;
        begin
            push      = do_push;
            push_data = data;
            pop       = do_pop;
            flush     = do_flush;
            check_state;

            will_pop    = do_pop && (model_count != 0);
            will_push   = do_push && (model_count < 16 || will_pop);
            expect_drop = do_push && !will_push && !do_flush;
            if (do_push && do_pop && model_count == 16)
                both_full = both_full + 1;

            @(posedge clk);
            #1;
            if (do_flush) begin
                model_count = 0;
            end else begin
                if (will_pop) begin
                    for (k = 0; k < 15; k = k + 1)
                        model[k] = model[k + 1];
                    model_count = model_count - 1;
                end
                if (will_push) begin
                    model[model_count] = data;
                    model_count = model_count + 1;
                end
            end
            if (push_dropped !== expect_drop) begin
                $display("ERROR: push_dropped = %b, expected %b", push_dropped, expect_drop);
                errors = errors + 1;
            end
            if (expect_drop)
                drops = drops + 1;
            if (model_count == 16)
                full_seen = full_seen + 1;
            @(negedge clk);
        end
    endtask

    integer i;
    integer seed = 16;

    initial begin
        repeat (2) @(negedge clk);
        rst_n = 1'b1;
        @(negedge clk);

        step(0, 0, 1, 0);                               // pop when empty
        for (i = 0; i < 16; i = i + 1)
            step(1, 8'h10 + i, 0, 0);                   // fill to 16
        step(1, 8'hEE, 0, 0);                           // dropped
        step(1, 8'h77, 1, 0);                           // push + pop when full
        for (i = 0; i < 16; i = i + 1)
            step(0, 0, 1, 0);                           // drain in order
        step(0, 0, 1, 0);                               // empty again

        for (i = 0; i < 10; i = i + 1)
            step(1, i, 0, 0);
        step(1, 8'hAB, 0, 1);                           // flush wins over push
        check_state;

        for (i = 0; i < 20000; i = i + 1)
            step($random(seed), $random(seed), $random(seed), ($random(seed) % 500) == 0);

        // Reset clears the FIFO.
        for (i = 0; i < 5; i = i + 1)
            step(1, i, 0, 0);
        rst_n = 1'b0;
        #1;
        model_count = 0;
        check_state;
        rst_n = 1'b1;
        @(negedge clk);

        $display("COVER fifo full_cycles=%0d dropped_pushes=%0d push_pop_when_full=%0d",
                 full_seen, drops, both_full);
        if (errors != 0 || drops == 0 || both_full == 0)
            $fatal(1, "FAIL tb_uart_fifo: %0d errors", errors);
        $display("PASS tb_uart_fifo: boundaries, overflow, flush, reset and 20000 random cycles correct");
        $finish;
    end

endmodule
