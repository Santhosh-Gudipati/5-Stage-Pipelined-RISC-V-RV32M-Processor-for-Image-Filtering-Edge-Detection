// =============================================================================
// tb_cpu_muldiv.v
// Group 18 - processor testbench                          Owner: Gudipati Santhosh
//
// cpu_muldiv on its own, against the reference vectors (all eight RV32M
// operations, corner values: 0, +-1, -2^31, 2^31-1, divide by zero,
// signed overflow, high-half products, plus random values). Also checks:
//   - exact latency: MUL* done in 1 acceptance cycle, DIV*/REM* 34 cycles,
//     divide by zero and overflow 1 cycle
//   - done is a single-cycle pulse and the result stays valid afterwards
//   - inputs are captured at start (they are scrambled while busy)
//   - start while busy is ignored
//   - kill abandons an operation (no done) and a new start works at once
//   - reset in the middle of a division
// =============================================================================
`timescale 1ns / 1ps

module tb_cpu_muldiv;

    reg clk = 1'b0;
    always #20 clk = ~clk;

    reg         rst_n     = 1'b0;
    reg         start     = 1'b0;
    reg         kill      = 1'b0;
    reg  [2:0]  op        = 3'd0;
    reg  [31:0] operand_a = 32'd0;
    reg  [31:0] operand_b = 32'd0;
    wire        busy;
    wire        done;
    wire [31:0] result;

    cpu_muldiv dut (
        .clk (clk), .rst_n (rst_n), .start (start), .kill (kill), .op (op),
        .operand_a (operand_a), .operand_b (operand_b),
        .busy (busy), .done (done), .result (result)
    );

    integer errors = 0;
    integer vectors = 0;
    integer per_op [0:7];
    integer latency;
    integer expected_latency;
    integer file;
    integer status;
    integer v_op;
    reg [31:0] v_a, v_b, v_expected;
    integer k;

    // Start one operation and return the number of cycles until done.
    task run_op;
        input [2:0]  operation;
        input [31:0] a;
        input [31:0] b;
        output integer cycles;
        begin
            @(negedge clk);
            op = operation; operand_a = a; operand_b = b; start = 1'b1;
            @(negedge clk);
            start = 1'b0;
            cycles = 1;
            while (!done && cycles < 100) begin
                // Scramble inputs and poke start: both must be ignored.
                operand_a = $random;
                operand_b = $random;
                op        = $random;
                start     = (cycles == 2);
                @(negedge clk);
                cycles = cycles + 1;
            end
            start = 1'b0;
        end
    endtask

    initial begin
        for (k = 0; k < 8; k = k + 1)
            per_op[k] = 0;
        repeat (2) @(negedge clk);
        rst_n = 1'b1;

        file = $fopen("muldiv_vectors.txt", "r");
        if (file == 0)
            $fatal(1, "FAIL tb_cpu_muldiv: cannot open muldiv_vectors.txt");
        while (!$feof(file)) begin
            status = $fscanf(file, "%d %h %h %h\n", v_op, v_a, v_b, v_expected);
            if (status == 4) begin
                run_op(v_op, v_a, v_b, latency);
                if (v_op < 4)
                    expected_latency = 1;
                else if (v_b == 0 || ((v_op == 4 || v_op == 6) && v_a == 32'h80000000 && v_b == 32'hFFFFFFFF))
                    expected_latency = 1;
                else
                    expected_latency = 34;

                if (!done || result !== v_expected || latency != expected_latency) begin
                    $display("ERROR: op %0d a=%h b=%h: result %h (expected %h), latency %0d (expected %0d)",
                             v_op, v_a, v_b, result, v_expected, latency, expected_latency);
                    errors = errors + 1;
                end
                @(negedge clk);
                if (done || result !== v_expected) begin
                    $display("ERROR: done longer than one cycle or result not held");
                    errors = errors + 1;
                end
                vectors = vectors + 1;
                per_op[v_op] = per_op[v_op] + 1;
            end
        end
        $fclose(file);

        // Kill during a division, then start a multiplication straight away.
        @(negedge clk);
        op = 3'd4; operand_a = 1000; operand_b = 7; start = 1'b1;
        @(negedge clk);
        start = 1'b0;
        repeat (5) @(negedge clk);
        kill = 1'b1;
        @(negedge clk);
        kill = 1'b0;
        if (busy) begin
            $display("ERROR: kill did not stop the unit");
            errors = errors + 1;
        end
        for (k = 0; k < 40; k = k + 1) begin
            @(negedge clk);
            if (done) begin
                $display("ERROR: done after kill");
                errors = errors + 1;
            end
        end
        run_op(3'd0, 32'd12, 32'd11, latency);
        if (result !== 32'd132 || latency != 1) begin
            $display("ERROR: operation after kill failed");
            errors = errors + 1;
        end

        // Reset in the middle of a division.
        @(negedge clk);
        op = 3'd5; operand_a = 32'hFFFF_FFFF; operand_b = 32'd3; start = 1'b1;
        @(negedge clk);
        start = 1'b0;
        repeat (10) @(negedge clk);
        rst_n = 1'b0;
        @(negedge clk);
        if (busy || done || result !== 32'd0) begin
            $display("ERROR: reset did not clear the unit");
            errors = errors + 1;
        end
        rst_n = 1'b1;
        run_op(3'd7, 32'd100, 32'd7, latency);
        if (result !== 32'd2) begin
            $display("ERROR: operation after reset failed");
            errors = errors + 1;
        end

        $display("COVER muldiv vectors=%0d mul=%0d mulh=%0d mulhsu=%0d mulhu=%0d div=%0d divu=%0d rem=%0d remu=%0d kill=1 reset=1",
                 vectors, per_op[0], per_op[1], per_op[2], per_op[3], per_op[4], per_op[5], per_op[6], per_op[7]);
        if (errors != 0)
            $fatal(1, "FAIL tb_cpu_muldiv: %0d errors", errors);
        $display("PASS tb_cpu_muldiv: %0d vectors, exact latency, single-cycle done, kill and reset correct", vectors);
        $finish;
    end

endmodule
