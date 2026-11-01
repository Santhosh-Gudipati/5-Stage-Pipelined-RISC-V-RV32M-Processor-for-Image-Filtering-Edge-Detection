// =============================================================================
// tb_accel_regs.v
// Group 18 - Srinivas's testbench              Owner: Tadi Lakshmi Sai Srinivas
//
// accel_regs with the controller handshake model (sim/models/
// accel_ctrl_model.v, 60 busy cycles per frame). Expected values are from
// the register table in contract section 4. Checks:
//   reset values, read/write registers, sign extension, range errors,
//   read-only and unused offsets, CTRL reads 0, START -> BUSY -> DONE,
//   exact CYCLES count, DONE/ERROR stickiness and clearing, START while busy,
//   configuration lock while busy, clear bits while busy, DONE and
//   CLEAR_DONE in the same cycle, combined CTRL writes, cfg_* outputs.
// =============================================================================
`timescale 1ns / 1ps

module tb_accel_regs;

    localparam FRAME = 60;

    reg clk = 1'b0;
    always #20 clk = ~clk;

    reg         rst_n   = 1'b0;
    reg         s_req   = 1'b0;
    reg         s_we    = 1'b0;
    reg  [7:0]  s_addr  = 8'd0;
    reg  [31:0] s_wdata = 32'd0;
    wire        s_ready;
    wire [31:0] s_rdata;
    wire        acc_start;
    wire        acc_busy;
    wire        acc_done;
    wire [1:0]  cfg_mode;
    wire [4:0]  cfg_shift;
    wire [15:0] cfg_threshold;
    wire [71:0] cfg_coeff;
    wire        status_done;
    wire        status_error;

    accel_regs dut (
        .clk (clk), .rst_n (rst_n),
        .s_req (s_req), .s_we (s_we), .s_addr (s_addr), .s_be (4'hF),
        .s_wdata (s_wdata), .s_ready (s_ready), .s_rdata (s_rdata),
        .acc_start (acc_start), .acc_busy (acc_busy), .acc_done (acc_done),
        .cfg_mode (cfg_mode), .cfg_shift (cfg_shift), .cfg_threshold (cfg_threshold),
        .cfg_coeff (cfg_coeff), .status_done (status_done), .status_error (status_error)
    );

    accel_ctrl_model #(.FRAME_CYCLES(FRAME)) controller (
        .clk (clk), .rst_n (rst_n), .acc_start (acc_start),
        .acc_busy (acc_busy), .acc_done (acc_done)
    );

    // ---- Bus master -----------------------------------------------------------------
    integer errors = 0;
    integer checks = 0;

    task reg_write;
        input [7:0]  offset;
        input [31:0] value;
        begin
            @(negedge clk);
            s_req = 1'b1; s_we = 1'b1; s_addr = offset; s_wdata = value;
            @(negedge clk);
            s_req = 1'b0; s_we = 1'b0;
        end
    endtask

    task reg_read;
        input  [7:0]  offset;
        output [31:0] value;
        begin
            @(negedge clk);
            s_req = 1'b1; s_we = 1'b0; s_addr = offset;
            @(negedge clk);
            s_req = 1'b0;
            value = s_rdata;
        end
    endtask

    reg [31:0] value;

    task expect_reg;
        input [7:0]  offset;
        input [31:0] expected;
        begin
            reg_read(offset, value);
            checks = checks + 1;
            if (value !== expected) begin
                $display("ERROR: offset %h read %h, expected %h", offset, value, expected);
                errors = errors + 1;
            end
        end
    endtask

    task expect_status;
        input busy;
        input done;
        input error;
        begin
            expect_reg(8'h04, {29'd0, error, done, busy});
        end
    endtask

    task clear_error;
        begin
            reg_write(8'h00, 32'h4);
        end
    endtask

    integer i;
    integer k;
    integer starts_before;

    initial begin
        repeat (2) @(negedge clk);
        rst_n = 1'b1;

        // ---- Reset values --------------------------------------------------------------
        expect_status(0, 0, 0);
        expect_reg(8'h00, 0);
        expect_reg(8'h08, 0);
        expect_reg(8'h0C, 0);
        expect_reg(8'h10, 128);
        expect_reg(8'h14, 0);
        expect_reg(8'h18, 64);
        expect_reg(8'h1C, 64);
        expect_reg(8'h40, 1);  expect_reg(8'h44, 2);  expect_reg(8'h48, 1);
        expect_reg(8'h4C, 2);  expect_reg(8'h50, 4);  expect_reg(8'h54, 2);
        expect_reg(8'h58, 1);  expect_reg(8'h5C, 2);  expect_reg(8'h60, 1);

        // ---- Read/write registers and their limits -----------------------------------
        reg_write(8'h08, 3);       expect_reg(8'h08, 3);
        reg_write(8'h0C, 31);      expect_reg(8'h0C, 31);
        reg_write(8'h10, 65535);   expect_reg(8'h10, 65535);
        reg_write(8'h10, 0);       expect_reg(8'h10, 0);
        expect_status(0, 0, 0);

        // Coefficients: sign extension and limits.
        reg_write(8'h40, 32'hFFFF_FF80);   expect_reg(8'h40, 32'hFFFF_FF80);   // -128
        reg_write(8'h44, 32'd127);         expect_reg(8'h44, 32'd127);
        reg_write(8'h60, 32'hFFFF_FFFF);   expect_reg(8'h60, 32'hFFFF_FFFF);   // -1
        expect_status(0, 0, 0);
        if (cfg_coeff[7:0] !== 8'h80 || cfg_coeff[15:8] !== 8'h7F || cfg_coeff[71:64] !== 8'hFF) begin
            $display("ERROR: cfg_coeff packing wrong: %h", cfg_coeff);
            errors = errors + 1;
        end
        if (cfg_mode !== 2'd3 || cfg_shift !== 5'd31 || cfg_threshold !== 16'd0) begin
            $display("ERROR: cfg outputs do not follow the registers");
            errors = errors + 1;
        end

        // ---- Range errors (register must not change) -----------------------------------
        reg_write(8'h08, 4);              expect_status(0, 0, 1);  expect_reg(8'h08, 3);  clear_error;
        reg_write(8'h0C, 32);             expect_status(0, 0, 1);  expect_reg(8'h0C, 31); clear_error;
        reg_write(8'h10, 65536);          expect_status(0, 0, 1);  expect_reg(8'h10, 0);  clear_error;
        reg_write(8'h48, 32'd128);        expect_status(0, 0, 1);  expect_reg(8'h48, 1);  clear_error;
        reg_write(8'h48, 32'hFFFF_FF7F);  expect_status(0, 0, 1);  expect_reg(8'h48, 1);  clear_error;
        reg_write(8'h48, 32'h0001_0001);  expect_status(0, 0, 1);  expect_reg(8'h48, 1);  clear_error;
        expect_status(0, 0, 0);

        // ---- Read-only and unused offsets ---------------------------------------------------
        reg_write(8'h04, 32'hFFFF_FFFF);  expect_status(0, 0, 1);  clear_error;
        reg_write(8'h14, 32'd5);          expect_status(0, 0, 1);  expect_reg(8'h14, 0); clear_error;
        reg_write(8'h18, 32'd5);          expect_status(0, 0, 1);  expect_reg(8'h18, 64); clear_error;
        reg_write(8'h1C, 32'd5);          expect_status(0, 0, 1);  clear_error;
        reg_write(8'h20, 32'd5);          expect_status(0, 0, 1);  clear_error;
        reg_write(8'h64, 32'd5);          expect_status(0, 0, 1);  clear_error;
        reg_write(8'h42, 32'd5);          expect_status(0, 0, 1);  clear_error;   // not word aligned
        expect_reg(8'h20, 0);
        expect_reg(8'h64, 0);
        expect_reg(8'hFC, 0);
        expect_status(0, 0, 0);

        // ---- START, BUSY, DONE, CYCLES ---------------------------------------------------------
        reg_write(8'h00, 32'h1);
        expect_status(1, 0, 0);
        while (acc_busy) @(negedge clk);
        expect_status(0, 1, 0);
        expect_reg(8'h14, FRAME);
        repeat (10) @(negedge clk);
        expect_status(0, 1, 0);                        // DONE is sticky
        reg_write(8'h00, 32'h2);
        expect_status(0, 0, 0);                        // CLEAR_DONE

        // ---- While busy: START, config writes and clears ---------------------------------
        reg_write(8'h08, 1);
        reg_write(8'h00, 32'h1);
        starts_before = controller.starts;
        reg_write(8'h00, 32'h1);                       // START while busy
        expect_status(1, 0, 1);
        if (controller.starts != starts_before) begin
            $display("ERROR: a START while busy reached the controller");
            errors = errors + 1;
        end
        reg_write(8'h00, 32'h4);                       // CLEAR_ERROR works while busy
        expect_status(1, 0, 0);
        reg_write(8'h08, 2);                           // config locked
        reg_write(8'h0C, 3);
        reg_write(8'h10, 9);
        reg_write(8'h50, 32'd7);
        expect_status(1, 0, 1);
        expect_reg(8'h08, 1);
        expect_reg(8'h0C, 31);
        expect_reg(8'h10, 0);
        expect_reg(8'h50, 4);
        while (acc_busy) @(negedge clk);
        expect_status(0, 1, 1);
        expect_reg(8'h14, FRAME);

        // START clears DONE and CYCLES; combined CLEAR_ERROR + START.
        reg_write(8'h00, 32'h5);
        expect_status(1, 0, 0);
        reg_read(8'h14, value);
        if (value > 5) begin
            $display("ERROR: CYCLES not restarted (%0d)", value);
            errors = errors + 1;
        end

        // DONE and CLEAR_DONE in the same cycle: DONE must stay set.
        while (!(acc_busy && controller.remaining == 2)) @(negedge clk);
        @(negedge clk);                                 // now remaining == 1 (done cycle)
        s_req = 1'b1; s_we = 1'b1; s_addr = 8'h00; s_wdata = 32'h2;
        if (!acc_done) begin
            $display("ERROR: test timing - acc_done not in this cycle");
            errors = errors + 1;
        end
        @(negedge clk);
        s_req = 1'b0; s_we = 1'b0;
        expect_status(0, 1, 0);

        // New error and CLEAR_ERROR in the same write: CTRL with bits 2 and 0
        // while busy -> clear, then START-while-busy error wins.
        reg_write(8'h00, 32'h1);
        reg_write(8'h00, 32'h5);
        expect_status(1, 0, 1);
        while (acc_busy) @(negedge clk);
        clear_error;

        // ---- Reset clears flags and restores defaults ------------------------------------------
        rst_n = 1'b0;
        @(negedge clk);
        rst_n = 1'b1;
        expect_status(0, 0, 0);
        expect_reg(8'h08, 0);
        expect_reg(8'h50, 4);

        $display("COVER accel_regs register_checks=%0d frames=%0d", checks, controller.starts);
        if (errors != 0)
            $fatal(1, "FAIL tb_accel_regs: %0d errors", errors);
        $display("PASS tb_accel_regs: permissions, ranges, lock, sticky flags, START/BUSY/DONE and CYCLES correct");
        $finish;
    end

    initial begin
        #10_000_000;
        $fatal(1, "TIMEOUT tb_accel_regs");
    end

endmodule
