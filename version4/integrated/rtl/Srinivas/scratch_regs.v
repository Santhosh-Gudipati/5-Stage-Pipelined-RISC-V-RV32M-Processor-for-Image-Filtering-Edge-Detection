// =============================================================================
// scratch_regs.v
// Group 18 - Scratch/status registers          Owner: Tadi Lakshmi Sai Srinivas
//
// Sixteen 32-bit read/write words at 0x4000_0300 (contract section 6) for
// firmware status. Word 0 bit 0 = "firmware ready" (LED 2).
// Byte enables are honoured (the interconnect only sends full words to
// MMIO, but this block does not depend on it). Read data is registered.
// =============================================================================
`timescale 1ns / 1ps

module scratch_regs (
    input  wire        clk,
    input  wire        rst_n,

    // Slave port
    input  wire        s_req,
    input  wire        s_we,
    input  wire [5:0]  s_addr,
    input  wire [3:0]  s_be,
    input  wire [31:0] s_wdata,
    output wire        s_ready,
    output reg  [31:0] s_rdata,

    output wire        firmware_ready
);

    integer w;
    integer b;

    reg [31:0] words [0:15];

    wire [3:0] index = s_addr[5:2];

    assign s_ready        = 1'b1;
    assign firmware_ready = words[0][0];

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (w = 0; w < 16; w = w + 1)
                words[w] <= 32'd0;
            s_rdata <= 32'd0;
        end else if (s_req) begin
            if (s_we) begin
                for (b = 0; b < 4; b = b + 1)
                    if (s_be[b])
                        words[index][b*8 +: 8] <= s_wdata[b*8 +: 8];
            end else begin
                s_rdata <= words[index];
            end
        end
    end

endmodule
