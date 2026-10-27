// =============================================================================
// perf_counters.v
// Group 18 - Performance counters              Owner: Tadi Lakshmi Sai Srinivas
//
// Read-only counters at 0x4000_0200 (contract section 6):
//   0x0 CYCLE    clock cycles since reset
//   0x4 INSTRET  instructions retired (cpu_retire pulses)
//   0x8 STALL    cycles with cpu_stall = 1
//   0xC          reads 0
// Writes are accepted and ignored. Read data is registered (it shows the
// counter value at the edge that accepted the read). All counters wrap.
// =============================================================================
`timescale 1ns / 1ps

module perf_counters (
    input  wire        clk,
    input  wire        rst_n,

    input  wire        cpu_retire,
    input  wire        cpu_stall,

    // Slave port
    input  wire        s_req,
    input  wire        s_we,
    input  wire [3:0]  s_addr,
    input  wire [3:0]  s_be,
    input  wire [31:0] s_wdata,
    output wire        s_ready,
    output reg  [31:0] s_rdata
);

    `include "g18_contract.vh"

    reg [31:0] cycle_count;
    reg [31:0] retired_count;
    reg [31:0] stall_count;

    assign s_ready = 1'b1;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            cycle_count   <= 32'd0;
            retired_count <= 32'd0;
            stall_count   <= 32'd0;
        end else begin
            cycle_count <= cycle_count + 32'd1;
            if (cpu_retire)
                retired_count <= retired_count + 32'd1;
            if (cpu_stall)
                stall_count <= stall_count + 32'd1;
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            s_rdata <= 32'd0;
        end else if (s_req && !s_we) begin
            case (s_addr)
                G18_CNT_CYCLE:   s_rdata <= cycle_count;
                G18_CNT_INSTRET: s_rdata <= retired_count;
                G18_CNT_STALL:   s_rdata <= stall_count;
                default:         s_rdata <= 32'd0;
            endcase
        end
    end

endmodule
