// =============================================================================
// tb_core_programs.v
// Group 18 - processor testbench                          Owner: Gudipati Santhosh
//
// Runs one program (sim/programs/<PROG>.hex) on rv32im_core with the
// behavioural instruction memory and the data-bus model, and compares with
// the independent reference (reference/rv32im_iss.py):
//   - every retired instruction: pc, instruction, register written, value
//   - the stop: fault code, fault pc, number of retired instructions
//   - the whole 64 KiB data memory at the end
//
// Plusargs:
//   +PROG=<name>    program to run (required)
//   +WAIT=<0..3>    bus wait states: none, 30 %, 75 %, always 3 cycles
//   +RESETS=1       reset the processor three times during the run (once
//                   while MUL/DIV is busy, once during a bus wait, once at a
//                   random point); after each reset the program restarts and
//                   the trace check starts again from the first instruction
// =============================================================================
`timescale 1ns / 1ps

module tb_core_programs;

    reg clk = 1'b0;
    always #20 clk = ~clk;

    reg rst_n = 1'b0;

    // ---- DUT and models ----------------------------------------------------------
    wire        ibus_req;
    wire [31:0] ibus_addr;
    wire [31:0] ibus_rdata;
    wire        dbus_req;
    wire        dbus_we;
    wire [31:0] dbus_addr;
    wire [3:0]  dbus_be;
    wire [31:0] dbus_wdata;
    wire        dbus_ready;
    wire        dbus_err;
    wire [31:0] dbus_rdata;
    wire        cpu_halted;
    wire [3:0]  cpu_fault_code;
    wire [31:0] cpu_fault_pc;
    wire        cpu_retire;
    wire        cpu_stall;
    wire [31:0] retire_pc;
    wire [31:0] retire_instr;
    wire        retire_rd_write;
    wire [4:0]  retire_rd;
    wire [31:0] retire_rd_data;
    reg  [1:0]  wait_mode = 2'd0;

    rv32im_core dut (
        .clk (clk), .rst_n (rst_n),
        .ibus_req (ibus_req), .ibus_addr (ibus_addr), .ibus_rdata (ibus_rdata),
        .dbus_req (dbus_req), .dbus_we (dbus_we), .dbus_addr (dbus_addr), .dbus_be (dbus_be),
        .dbus_wdata (dbus_wdata), .dbus_ready (dbus_ready), .dbus_err (dbus_err),
        .dbus_rdata (dbus_rdata),
        .cpu_halted (cpu_halted), .cpu_fault_code (cpu_fault_code), .cpu_fault_pc (cpu_fault_pc),
        .cpu_retire (cpu_retire), .cpu_stall (cpu_stall),
        .retire_pc (retire_pc), .retire_instr (retire_instr), .retire_rd_write (retire_rd_write),
        .retire_rd (retire_rd), .retire_rd_data (retire_rd_data)
    );

    imem_model instruction_memory (
        .clk (clk), .ibus_req (ibus_req), .ibus_addr (ibus_addr), .ibus_rdata (ibus_rdata)
    );

    dbus_mem_model data_memory (
        .clk (clk), .rst_n (rst_n), .wait_mode (wait_mode),
        .dbus_req (dbus_req), .dbus_we (dbus_we), .dbus_addr (dbus_addr), .dbus_be (dbus_be),
        .dbus_wdata (dbus_wdata), .dbus_ready (dbus_ready), .dbus_err (dbus_err),
        .dbus_rdata (dbus_rdata)
    );

    // ---- Files ------------------------------------------------------------------------
    reg [8*64-1:0]  program_name;
    reg [8*100-1:0] file_name;
    integer trace_file;
    integer status;
    integer errors  = 0;
    integer retired = 0;
    integer cycle   = 0;
    integer resets_wanted = 0;

    task open_trace;
        begin
            if (trace_file != 0)
                $fclose(trace_file);
            $sformat(file_name, "%0s_trace.txt", program_name);
            trace_file = $fopen(file_name, "r");
            if (trace_file == 0)
                $fatal(1, "FAIL tb_core_programs: cannot open %0s", file_name);
            retired = 0;
        end
    endtask

    // ---- Retirement check ----------------------------------------------------------
    reg [31:0] e_pc, e_instr, e_value;
    integer    e_write, e_rd;

    always @(posedge clk) begin
        if (rst_n) begin
            cycle = cycle + 1;
            if (cpu_retire) begin
                status = $fscanf(trace_file, "%h %h %d %d %h\n", e_pc, e_instr, e_write, e_rd, e_value);
                if (status != 5) begin
                    $display("ERROR: extra retirement pc=%h instr=%h", retire_pc, retire_instr);
                    errors = errors + 1;
                end else if (retire_pc !== e_pc || retire_instr !== e_instr ||
                             retire_rd_write !== e_write[0] ||
                             (e_write && (retire_rd !== e_rd[4:0] || retire_rd_data !== e_value))) begin
                    $display("ERROR: retirement %0d: got pc=%h instr=%h we=%b rd=%0d value=%h",
                             retired, retire_pc, retire_instr, retire_rd_write, retire_rd, retire_rd_data);
                    $display("       expected pc=%h instr=%h we=%0d rd=%0d value=%h",
                             e_pc, e_instr, e_write, e_rd, e_value);
                    errors = errors + 1;
                end
                retired = retired + 1;
                if (errors > 10)
                    $fatal(1, "FAIL tb_core_programs: too many errors");
            end
            if (cycle > 2_000_000)
                $fatal(1, "TIMEOUT tb_core_programs: program %0s did not stop", program_name);
        end
    end

    // ---- Coverage counters (internal signals of the core) ---------------------------
    integer cov_fwd_mem      = 0;
    integer cov_fwd_wb       = 0;
    integer cov_load_use     = 0;
    integer cov_md_wait      = 0;
    integer cov_mem_wait     = 0;
    integer cov_redirect     = 0;
    integer cov_hold_capture = 0;
    integer cov_md_start [0:7];
    integer k;

    initial begin
        for (k = 0; k < 8; k = k + 1)
            cov_md_start[k] = 0;
    end

    always @(posedge clk) begin
        if (rst_n && dut.e_valid) begin
            if (dut.forward_a == 2'd1 || dut.forward_b == 2'd1) cov_fwd_mem = cov_fwd_mem + 1;
            if (dut.forward_a == 2'd2 || dut.forward_b == 2'd2) cov_fwd_wb  = cov_fwd_wb + 1;
        end
        if (rst_n) begin
            if (dut.load_use)   cov_load_use = cov_load_use + 1;
            if (dut.md_pending) cov_md_wait  = cov_md_wait + 1;
            if (dut.mem_wait)   cov_mem_wait = cov_mem_wait + 1;
            if (dut.redirect)   cov_redirect = cov_redirect + 1;
            if (dut.md_start)   cov_md_start[dut.e_instr[14:12]] = cov_md_start[dut.e_instr[14:12]] + 1;
            if (dut.id_stall && dut.d_valid && !dut.d_hold_valid && !dut.stop_now && !dut.redirect)
                cov_hold_capture = cov_hold_capture + 1;
        end
    end

    // ---- Expected end and memory ------------------------------------------------------
    integer    end_file;
    integer    expected_code;
    reg [31:0] expected_pc;
    integer    expected_retired;
    reg [31:0] expected_ram [0:16383];
    integer    mem_file;
    integer    index;
    reg [31:0] value;
    integer    quiet;
    integer    r;
    integer    reset_point;
    integer    seed = 3;

    task restart_program;
        begin
            rst_n = 1'b0;
            for (index = 0; index < 16384; index = index + 1)
                data_memory.ram[index] = 32'd0;           // fresh data memory
            repeat (2) @(negedge clk);
            open_trace;
            rst_n = 1'b1;
            @(negedge clk);
            if (cpu_halted !== 1'b0 || dbus_req !== 1'b0 || cpu_fault_code !== 4'd0) begin
                $display("ERROR: state after reset not clean");
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        trace_file = 0;
        if (!$value$plusargs("PROG=%s", program_name))
            $fatal(1, "FAIL tb_core_programs: give +PROG=<name>");
        if (!$value$plusargs("WAIT=%d", r))
            r = 0;
        wait_mode = r;
        if (!$value$plusargs("RESETS=%d", resets_wanted))
            resets_wanted = 0;

        $sformat(file_name, "%0s.hex", program_name);
        $readmemh(file_name, instruction_memory.rom);

        $sformat(file_name, "%0s_end.txt", program_name);
        end_file = $fopen(file_name, "r");
        if (end_file == 0)
            $fatal(1, "FAIL tb_core_programs: cannot open %0s", file_name);
        status = $fscanf(end_file, "%d %h %d", expected_code, expected_pc, expected_retired);
        $fclose(end_file);

        for (index = 0; index < 16384; index = index + 1)
            expected_ram[index] = 32'd0;
        $sformat(file_name, "%0s_mem.txt", program_name);
        mem_file = $fopen(file_name, "r");
        while ($fscanf(mem_file, "%d %h\n", index, value) == 2)
            expected_ram[index] = value;
        $fclose(mem_file);

        restart_program;

        // ---- Optional resets in the middle of the run ---------------------------------
        if (resets_wanted) begin
            // 1: while the RV32M unit is busy
            while (!dut.md_busy && !cpu_halted) @(negedge clk);
            repeat (3) @(negedge clk);
            restart_program;
            // 2: during a bus wait state
            while (!dut.mem_wait && !cpu_halted) @(negedge clk);
            restart_program;
            // 3: at a random point
            reset_point = 50 + ($unsigned($random(seed)) % 500);
            repeat (reset_point) @(negedge clk);
            restart_program;
        end

        // ---- Run to the end ---------------------------------------------------------------
        wait (cpu_halted === 1'b1);
        quiet = 0;
        while (quiet < 20) begin                       // let older instructions drain
            @(negedge clk);
            quiet = (dbus_req || dut.w_valid || dut.m_valid) ? 0 : quiet + 1;
        end

        if (cpu_fault_code !== expected_code[3:0] || cpu_fault_pc !== expected_pc) begin
            $display("ERROR: stopped with fault %0d at %h, expected fault %0d at %h",
                     cpu_fault_code, cpu_fault_pc, expected_code, expected_pc);
            errors = errors + 1;
        end
        if (retired != expected_retired) begin
            $display("ERROR: %0d instructions retired, expected %0d", retired, expected_retired);
            errors = errors + 1;
        end
        for (index = 0; index < 16384; index = index + 1)
            if (data_memory.ram[index] !== expected_ram[index]) begin
                if (errors < 20)
                    $display("ERROR: memory word %0d (address %h) = %h, expected %h", index,
                             32'h10000 + 4 * index, data_memory.ram[index], expected_ram[index]);
                errors = errors + 1;
            end

        $display("COVER %0s wait=%0d retired=%0d cycles=%0d fwd_mem=%0d fwd_wb=%0d load_use=%0d md_wait=%0d mem_wait=%0d redirects=%0d id_hold=%0d bus_errors=%0d resets=%0d",
                 program_name, wait_mode, retired, cycle, cov_fwd_mem, cov_fwd_wb, cov_load_use,
                 cov_md_wait, cov_mem_wait, cov_redirect, cov_hold_capture, data_memory.errors,
                 resets_wanted ? 3 : 0);
        $display("COVER %0s md_starts mul=%0d mulh=%0d mulhsu=%0d mulhu=%0d div=%0d divu=%0d rem=%0d remu=%0d",
                 program_name, cov_md_start[0], cov_md_start[1], cov_md_start[2], cov_md_start[3],
                 cov_md_start[4], cov_md_start[5], cov_md_start[6], cov_md_start[7]);
        if (errors != 0)
            $fatal(1, "FAIL tb_core_programs: %0s wait=%0d: %0d errors", program_name, wait_mode, errors);
        $display("PASS tb_core_programs: %0s wait=%0d: %0d retirements, stop fault %0d and memory match the reference",
                 program_name, wait_mode, retired, cpu_fault_code);
        $finish;
    end

endmodule
