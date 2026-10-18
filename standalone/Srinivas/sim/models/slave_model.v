// =============================================================================
// slave_model.v                          *** SIMULATION-ONLY MODEL ***
// Group 18 - Srinivas's tests                  Owner: Tadi Lakshmi Sai Srinivas
//
// Generic slave following contract 3.1, used in place of the real memories
// and peripherals when testing the interconnect:
//   - random wait states (s_ready = 0) from a seeded generator,
//   - registered read data = SLAVE_ID in bits 31:28 and the address below,
//     so the testbench can tell which slave answered,
//   - counts accepted transactions and logs the last one,
//   - $fatal if the request changes while it is waiting (master rule).
// =============================================================================
`timescale 1ns / 1ps

module slave_model #(
    parameter [3:0] SLAVE_ID = 4'd0,
    parameter       SEED     = 1,
    parameter       WAIT_PCT = 30            // percent of cycles not ready
) (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        s_req,
    input  wire        s_we,
    input  wire [31:0] s_addr,
    input  wire [3:0]  s_be,
    input  wire [31:0] s_wdata,
    output reg         s_ready,
    output reg  [31:0] s_rdata
);

    integer seed = SEED;
    integer accepted_count = 0;
    reg        last_we;
    reg [31:0] last_addr;
    reg [3:0]  last_be;
    reg [31:0] last_wdata;

    reg        waiting = 1'b0;
    reg [31:0] wait_addr;
    reg        wait_we;

    // New ready decision in the middle of every cycle.
    always @(negedge clk) begin
        s_ready = (($unsigned($random(seed)) % 100) >= WAIT_PCT);
    end

    always @(posedge clk) begin
        if (rst_n && s_req) begin
            if (waiting && (s_addr !== wait_addr || s_we !== wait_we))
                $fatal(1, "FAIL slave_model %0d: request changed while waiting", SLAVE_ID);
            if (s_ready) begin
                accepted_count = accepted_count + 1;
                last_we    = s_we;
                last_addr  = s_addr;
                last_be    = s_be;
                last_wdata = s_wdata;
                s_rdata   <= {SLAVE_ID, s_addr[27:0]};
                waiting    = 1'b0;
            end else begin
                waiting   = 1'b1;
                wait_addr = s_addr;
                wait_we   = s_we;
            end
        end
    end

endmodule
