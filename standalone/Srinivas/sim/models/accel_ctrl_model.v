// =============================================================================
// accel_ctrl_model.v                     *** SIMULATION-ONLY MODEL ***
// Group 18 - Srinivas's tests                  Owner: Tadi Lakshmi Sai Srinivas
//
// Stand-in for Gowtham's frame controller, only the handshake of contract
// 4.1: after acc_start it is busy for FRAME_CYCLES cycles; acc_done pulses
// in the last busy cycle. It is NOT the real controller.
// A start pulse while busy is a protocol violation by the register bank.
// =============================================================================
`timescale 1ns / 1ps

module accel_ctrl_model #(
    parameter FRAME_CYCLES = 100
) (
    input  wire clk,
    input  wire rst_n,
    input  wire acc_start,
    output reg  acc_busy,
    output wire acc_done
);

    integer remaining;
    integer starts = 0;

    assign acc_done = acc_busy && (remaining == 1);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            acc_busy  <= 1'b0;
            remaining  = 0;
        end else if (acc_start) begin
            if (acc_busy)
                $fatal(1, "FAIL accel_ctrl_model: acc_start while busy");
            acc_busy  <= 1'b1;
            remaining  = FRAME_CYCLES;
            starts     = starts + 1;
        end else if (acc_busy) begin
            remaining = remaining - 1;
            if (remaining == 0)
                acc_busy <= 1'b0;
        end
    end

endmodule
