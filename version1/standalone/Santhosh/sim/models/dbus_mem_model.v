// =============================================================================
// dbus_mem_model.v                       *** SIMULATION-ONLY MODEL ***
// Group 18 - processor tests                              Owner: Gudipati Santhosh
//
// Data-bus slave for contract 2.2:
//   RAM 0x0001_0000 - 0x0001_FFFF (64 KiB). Any other address -> dbus_err.
//   Wait states: WAIT_MODE 0 = never, 1 = random 30 %, 2 = random 75 %,
//                3 = every request waits exactly 3 cycles.
//   Read data registered (valid the cycle after acceptance); garbage at
//   other times.
// Checks (any violation stops the simulation):
//   - request signals must not change while waiting,
//   - byte enables must match the address alignment.
// Counters: accepted reads, writes, errors and wait cycles.
// =============================================================================
`timescale 1ns / 1ps

module dbus_mem_model #(
    parameter SEED = 21
) (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [1:0]  wait_mode,
    input  wire        dbus_req,
    input  wire        dbus_we,
    input  wire [31:0] dbus_addr,
    input  wire [3:0]  dbus_be,
    input  wire [31:0] dbus_wdata,
    output reg         dbus_ready,
    output wire        dbus_err,
    output reg  [31:0] dbus_rdata
);

    localparam [31:0] RAM_BASE = 32'h0001_0000;
    localparam        WORDS    = 16384;

    reg [31:0] ram [0:WORDS-1];
    integer    seed = SEED;
    integer    reads = 0;
    integer    writes = 0;
    integer    errors = 0;
    integer    wait_cycles = 0;
    integer    waited_so_far = 0;
    integer    i;

    wire in_ram = (dbus_addr >= RAM_BASE) && (dbus_addr < RAM_BASE + 4 * WORDS);
    wire [13:0] word = dbus_addr[15:2];

    assign dbus_err = dbus_req && !in_ram;

    initial begin
        for (i = 0; i < WORDS; i = i + 1)
            ram[i] = 32'd0;
        dbus_ready = 1'b1;
    end

    // Decide ready in the middle of each cycle.
    always @(negedge clk) begin
        case (wait_mode)
            2'd0:    dbus_ready = 1'b1;
            2'd1:    dbus_ready = ($unsigned($random(seed)) % 100) >= 30;
            2'd2:    dbus_ready = ($unsigned($random(seed)) % 100) >= 75;
            default: dbus_ready = !dbus_req || (waited_so_far >= 3);
        endcase
    end

    // Protocol checking and memory behaviour.
    reg        holding = 1'b0;
    reg [31:0] held_addr;
    reg [31:0] held_wdata;
    reg [3:0]  held_be;
    reg        held_we;

    function [3:0] legal_be;
        input [3:0] be;
        input [1:0] low;
        begin
            legal_be = (be == 4'b1111 && low == 2'd0) ||
                       ((be == 4'b0011 || be == 4'b1100) && (be == (4'b0011 << low))) ||
                       ((be == 4'b0001 || be == 4'b0010 || be == 4'b0100 || be == 4'b1000) &&
                        (be == (4'b0001 << low)));
        end
    endfunction

    always @(posedge clk) begin
        if (!rst_n) begin
            holding       = 1'b0;
            waited_so_far = 0;
        end else if (dbus_req) begin
            if (holding && (dbus_addr !== held_addr || dbus_we !== held_we ||
                            dbus_be !== held_be || (dbus_we && dbus_wdata !== held_wdata)))
                $fatal(1, "FAIL dbus_mem_model: request changed while waiting");
            if (!legal_be(dbus_be, dbus_addr[1:0]))
                $fatal(1, "FAIL dbus_mem_model: byte enables %b do not match address %h", dbus_be, dbus_addr);

            if (dbus_ready) begin
                holding       = 1'b0;
                waited_so_far = 0;
                if (dbus_err) begin
                    errors = errors + 1;
                    dbus_rdata <= $random(seed);
                end else if (dbus_we) begin
                    writes = writes + 1;
                    for (i = 0; i < 4; i = i + 1)
                        if (dbus_be[i])
                            ram[word][i*8 +: 8] <= dbus_wdata[i*8 +: 8];
                    dbus_rdata <= $random(seed);
                end else begin
                    reads = reads + 1;
                    dbus_rdata <= ram[word];
                end
            end else begin
                holding       = 1'b1;
                held_addr     = dbus_addr;
                held_we       = dbus_we;
                held_be       = dbus_be;
                held_wdata    = dbus_wdata;
                waited_so_far = waited_so_far + 1;
                wait_cycles   = wait_cycles + 1;
                dbus_rdata   <= $random(seed);
            end
        end else begin
            dbus_rdata <= $random(seed);
        end
    end

endmodule
