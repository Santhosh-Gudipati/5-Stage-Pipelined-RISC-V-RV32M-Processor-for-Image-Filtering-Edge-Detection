// =============================================================================
// tb_soc_interconnect.v
// Group 18 - Srinivas's testbench              Owner: Tadi Lakshmi Sai Srinivas
//
// soc_interconnect with eight slave models (random wait states) and a small
// bus master (tasks below). The expected region of every address comes from
// the memory-map table typed in below from contract section 3, not from the
// RTL. Checks:
//   - each mapped address reaches exactly one slave, exactly once, with the
//     right write/byte-enable/data, and read data comes back from that slave
//   - unmapped addresses, IMEM data accesses and partial MMIO accesses give
//     dbus_err with dbus_ready = 1 and reach no slave
//   - byte and halfword accesses to RAM regions are allowed
//   - region boundaries (first/last byte, one byte count_before/after)
//   - 4000 random transactions
// =============================================================================
`timescale 1ns / 1ps

module tb_soc_interconnect;

    reg clk = 1'b0;
    always #20 clk = ~clk;

    reg rst_n = 1'b0;

    reg         dbus_req   = 1'b0;
    reg         dbus_we    = 1'b0;
    reg  [31:0] dbus_addr  = 32'd0;
    reg  [3:0]  dbus_be    = 4'd0;
    reg  [31:0] dbus_wdata = 32'd0;
    wire        dbus_ready;
    wire        dbus_err;
    wire [31:0] dbus_rdata;

    wire        slv_we;
    wire [31:0] slv_addr;
    wire [3:0]  slv_be;
    wire [31:0] slv_wdata;

    wire [7:0]  req;
    wire [7:0]  ready;
    wire [31:0] rdata [0:7];

    soc_interconnect dut (
        .clk (clk), .rst_n (rst_n),
        .dbus_req (dbus_req), .dbus_we (dbus_we), .dbus_addr (dbus_addr),
        .dbus_be (dbus_be), .dbus_wdata (dbus_wdata), .dbus_ready (dbus_ready),
        .dbus_err (dbus_err), .dbus_rdata (dbus_rdata),
        .slv_we (slv_we), .slv_addr (slv_addr), .slv_be (slv_be), .slv_wdata (slv_wdata),
        .dmem_req    (req[0]), .dmem_ready    (ready[0]), .dmem_rdata    (rdata[0]),
        .img_in_req  (req[1]), .img_in_ready  (ready[1]), .img_in_rdata  (rdata[1]),
        .img_hw_req  (req[2]), .img_hw_ready  (ready[2]), .img_hw_rdata  (rdata[2]),
        .img_sw_req  (req[3]), .img_sw_ready  (ready[3]), .img_sw_rdata  (rdata[3]),
        .accel_req   (req[4]), .accel_ready   (ready[4]), .accel_rdata   (rdata[4]),
        .uart_req    (req[5]), .uart_ready    (ready[5]), .uart_rdata    (rdata[5]),
        .counter_req (req[6]), .counter_ready (ready[6]), .counter_rdata (rdata[6]),
        .scratch_req (req[7]), .scratch_ready (ready[7]), .scratch_rdata (rdata[7])
    );

    genvar g;
    generate
        for (g = 0; g < 8; g = g + 1) begin : slaves
            slave_model #(
                .SLAVE_ID (g + 1),
                .SEED     (100 + g),
                .WAIT_PCT ((g == 0) ? 0 : 35)      // DMEM never waits, others do
            ) model (
                .clk (clk), .rst_n (rst_n),
                .s_req (req[g]), .s_we (slv_we), .s_addr (slv_addr),
                .s_be (slv_be), .s_wdata (slv_wdata),
                .s_ready (ready[g]), .s_rdata (rdata[g])
            );
        end
    endgenerate

    // ---- Expected memory map (contract section 3) -----------------------------------
    // Returns slave number 0..7, 8 = IMEM (error), 9 = unmapped (error).
    function integer region_of;
        input [31:0] a;
        begin
            if (a <= 32'h0000_7FFF)                          region_of = 8;
            else if (a >= 32'h0001_0000 && a <= 32'h0001_7FFF) region_of = 0;
            else if (a >= 32'h0002_0000 && a <= 32'h0002_0FFF) region_of = 1;
            else if (a >= 32'h0002_1000 && a <= 32'h0002_1FFF) region_of = 2;
            else if (a >= 32'h0002_2000 && a <= 32'h0002_2FFF) region_of = 3;
            else if (a >= 32'h4000_0000 && a <= 32'h4000_00FF) region_of = 4;
            else if (a >= 32'h4000_0100 && a <= 32'h4000_010F) region_of = 5;
            else if (a >= 32'h4000_0200 && a <= 32'h4000_020F) region_of = 6;
            else if (a >= 32'h4000_0300 && a <= 32'h4000_033F) region_of = 7;
            else                                               region_of = 9;
        end
    endfunction

    function integer slave_counts;
        input integer n;
        begin
            case (n)
                0: slave_counts = slaves[0].model.accepted_count;
                1: slave_counts = slaves[1].model.accepted_count;
                2: slave_counts = slaves[2].model.accepted_count;
                3: slave_counts = slaves[3].model.accepted_count;
                4: slave_counts = slaves[4].model.accepted_count;
                5: slave_counts = slaves[5].model.accepted_count;
                6: slave_counts = slaves[6].model.accepted_count;
                default: slave_counts = slaves[7].model.accepted_count;
            endcase
        end
    endfunction

    // ---- Bus master -------------------------------------------------------------------
    integer errors       = 0;
    integer transactions = 0;
    integer error_responses = 0;
    integer waits_seen   = 0;
    integer region_hits [0:9];
    integer count_before [0:7];
    integer n;
    integer expected_region;
    reg     got_error;

    task access;
        input        write;
        input [31:0] address;
        input [3:0]  be;
        input [31:0] data;
        integer is_mmio;
        integer expect_error;
        begin
            for (n = 0; n < 8; n = n + 1)
                count_before[n] = slave_counts(n);

            expected_region = region_of(address);
            is_mmio         = (address >= 32'h4000_0000);
            expect_error    = (expected_region >= 8) || (is_mmio && be != 4'hF);

            @(negedge clk);
            dbus_req   = 1'b1;
            dbus_we    = write;
            dbus_addr  = address;
            dbus_be    = be;
            dbus_wdata = data;
            #1;
            while (!dbus_ready) begin
                waits_seen = waits_seen + 1;
                @(negedge clk);
                #1;
            end
            got_error = dbus_err;
            @(negedge clk);
            dbus_req = 1'b0;

            if (got_error !== expect_error) begin
                $display("ERROR: address %h be %b: dbus_err=%b expected %0d", address, be, got_error, expect_error);
                errors = errors + 1;
            end

            for (n = 0; n < 8; n = n + 1) begin
                if (slave_counts(n) - count_before[n] != ((n == expected_region && !expect_error) ? 1 : 0)) begin
                    $display("ERROR: address %h: slave %0d saw %0d transactions", address, n,
                             slave_counts(n) - count_before[n]);
                    errors = errors + 1;
                end
            end

            if (!expect_error) begin
                case (expected_region)
                    0: check_log(slaves[0].model.last_we, slaves[0].model.last_addr, slaves[0].model.last_be, slaves[0].model.last_wdata, write, address, be, data);
                    1: check_log(slaves[1].model.last_we, slaves[1].model.last_addr, slaves[1].model.last_be, slaves[1].model.last_wdata, write, address, be, data);
                    2: check_log(slaves[2].model.last_we, slaves[2].model.last_addr, slaves[2].model.last_be, slaves[2].model.last_wdata, write, address, be, data);
                    3: check_log(slaves[3].model.last_we, slaves[3].model.last_addr, slaves[3].model.last_be, slaves[3].model.last_wdata, write, address, be, data);
                    4: check_log(slaves[4].model.last_we, slaves[4].model.last_addr, slaves[4].model.last_be, slaves[4].model.last_wdata, write, address, be, data);
                    5: check_log(slaves[5].model.last_we, slaves[5].model.last_addr, slaves[5].model.last_be, slaves[5].model.last_wdata, write, address, be, data);
                    6: check_log(slaves[6].model.last_we, slaves[6].model.last_addr, slaves[6].model.last_be, slaves[6].model.last_wdata, write, address, be, data);
                    default: check_log(slaves[7].model.last_we, slaves[7].model.last_addr, slaves[7].model.last_be, slaves[7].model.last_wdata, write, address, be, data);
                endcase
                if (!write && dbus_rdata !== {expected_region[3:0] + 4'd1, address[27:0]}) begin
                    $display("ERROR: read %h returned %h (wrong slave or timing)", address, dbus_rdata);
                    errors = errors + 1;
                end
            end else begin
                error_responses = error_responses + 1;
            end
            region_hits[expected_region] = region_hits[expected_region] + 1;
            transactions = transactions + 1;
        end
    endtask

    task check_log;
        input        log_we;
        input [31:0] log_addr;
        input [3:0]  log_be;
        input [31:0] log_wdata;
        input        write;
        input [31:0] address;
        input [3:0]  be;
        input [31:0] data;
        begin
            if (log_we !== write || log_addr !== address || log_be !== be ||
                (write && log_wdata !== data)) begin
                $display("ERROR: slave saw we=%b addr=%h be=%b data=%h", log_we, log_addr, log_be, log_wdata);
                errors = errors + 1;
            end
        end
    endtask

    // ---- Test sequence ----------------------------------------------------------------
    integer i;
    integer seed = 99;
    reg [31:0] bases [0:9];
    reg [31:0] sizes [0:9];
    reg [31:0] address;
    reg [3:0]  be;

    initial begin
        for (i = 0; i < 10; i = i + 1)
            region_hits[i] = 0;

        bases[0] = 32'h0001_0000; sizes[0] = 32'h8000;
        bases[1] = 32'h0002_0000; sizes[1] = 32'h1000;
        bases[2] = 32'h0002_1000; sizes[2] = 32'h1000;
        bases[3] = 32'h0002_2000; sizes[3] = 32'h1000;
        bases[4] = 32'h4000_0000; sizes[4] = 32'h100;
        bases[5] = 32'h4000_0100; sizes[5] = 32'h10;
        bases[6] = 32'h4000_0200; sizes[6] = 32'h10;
        bases[7] = 32'h4000_0300; sizes[7] = 32'h40;
        bases[8] = 32'h0000_0000; sizes[8] = 32'h8000;

        repeat (2) @(negedge clk);
        rst_n = 1'b1;

        // Boundaries of every region, read and write, plus neighbours.
        for (i = 0; i < 9; i = i + 1) begin
            access(0, bases[i], 4'hF, 0);
            access(1, bases[i] + sizes[i] - 4, 4'hF, 32'hC0DE0000 + i);
            access(0, bases[i] + sizes[i] - 4, 4'hF, 0);
            access(0, bases[i] + sizes[i], 4'hF, 0);                  // just after
            if (bases[i] != 0)
                access(0, bases[i] - 4, 4'hF, 0);                     // just count_before
        end

        // Partial accesses: allowed for RAM, errors for MMIO.
        access(1, 32'h0001_0001, 4'b0010, 32'h0000_AB00);
        access(1, 32'h0002_0002, 4'b1100, 32'h1234_0000);
        access(0, 32'h0002_2003, 4'b1000, 0);
        access(1, 32'h4000_0008, 4'b0001, 32'h1);                     // MMIO byte -> error
        access(0, 32'h4000_0104, 4'b0011, 0);                         // MMIO half -> error

        // Holes in the map.
        access(0, 32'h0000_8000, 4'hF, 0);
        access(0, 32'h0002_3000, 4'hF, 0);
        access(0, 32'h4000_0110, 4'hF, 0);
        access(0, 32'h4000_0340, 4'hF, 0);
        access(1, 32'h8000_0000, 4'hF, 32'h1);
        access(0, 32'hFFFF_FFFC, 4'hF, 0);

        // Random traffic: random region, random offset, random size.
        for (i = 0; i < 4000; i = i + 1) begin
            n = $unsigned($random(seed)) % 10;
            if (n == 9)
                address = $random(seed) & 32'hFFFF_FFFC;
            else
                address = bases[n] + (($unsigned($random(seed)) % sizes[n]) & 32'hFFFF_FFFC);
            case ($unsigned($random(seed)) % 3)
                0: be = 4'hF;
                1: be = 4'b0011 << (2 * ($unsigned($random(seed)) % 2));
                default: be = 4'b0001 << ($unsigned($random(seed)) % 4);
            endcase
            access($random(seed), address, be, $random(seed));
        end

        $display("COVER interconnect transactions=%0d error_responses=%0d wait_cycles=%0d", transactions,
                 error_responses, waits_seen);
        $display("COVER per_region dmem=%0d img_in=%0d img_hw=%0d img_sw=%0d accel=%0d uart=%0d counter=%0d scratch=%0d imem=%0d unmapped=%0d",
                 region_hits[0], region_hits[1], region_hits[2], region_hits[3], region_hits[4],
                 region_hits[5], region_hits[6], region_hits[7], region_hits[8], region_hits[9]);
        if (errors != 0)
            $fatal(1, "FAIL tb_soc_interconnect: %0d errors", errors);
        $display("PASS tb_soc_interconnect: %0d transactions decoded, routed and answered exactly once", transactions);
        $finish;
    end

    initial begin
        #50_000_000;
        $fatal(1, "TIMEOUT tb_soc_interconnect");
    end

endmodule
