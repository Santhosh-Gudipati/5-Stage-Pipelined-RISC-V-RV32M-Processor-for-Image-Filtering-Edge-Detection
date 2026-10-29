// =============================================================================
// accel_regs.v
// Group 18 - Accelerator register bank         Owner: Tadi Lakshmi Sai Srinivas
//
// Memory-mapped configuration and control of the image accelerator
// (contract section 4). Slave port, never waits; read data is registered.
//
//   0x00 CTRL       W   bit0 START, bit1 CLEAR_DONE, bit2 CLEAR_ERROR (reads 0)
//   0x04 STATUS     R   bit0 BUSY, bit1 DONE, bit2 ERROR
//   0x08 MODE       RW  0..3
//   0x0C SHIFT      RW  0..31
//   0x10 THRESHOLD  RW  0..65535
//   0x14 CYCLES     R   busy cycles of the last/current frame
//   0x18 WIDTH      R   64
//   0x1C HEIGHT     R   64
//   0x40+4k COEFF   RW  signed -128..127 (sign-extended on read)
//
// Errors (sticky ERROR flag, register unchanged): START while busy, any
// configuration write while busy, out-of-range values, writes to read-only
// or unused offsets. Clear bits are applied before START in the same write.
// =============================================================================
`timescale 1ns / 1ps

module accel_regs (
    input  wire        clk,
    input  wire        rst_n,

    // Slave port
    input  wire        s_req,
    input  wire        s_we,
    input  wire [7:0]  s_addr,
    input  wire [3:0]  s_be,
    input  wire [31:0] s_wdata,
    output wire        s_ready,
    output reg  [31:0] s_rdata,

    // Controller handshake
    output wire        acc_start,
    input  wire        acc_busy,
    input  wire        acc_done,

    // Configuration to the datapath
    output reg  [1:0]  cfg_mode,
    output reg         cfg_rgb,
    output reg  [4:0]  cfg_shift,
    output reg  [15:0] cfg_threshold,
    output wire [71:0] cfg_coeff,

    // Status (also for LEDs)
    output reg         status_done,
    output reg         status_error
);

    `include "g18_contract.vh"

    integer k;

    reg signed [7:0] coeff [0:8];
    reg        [31:0] cycles;

    assign s_ready = 1'b1;

    // ---- Decode the current access ----------------------------------------------------
    wire write = s_req && s_we;
    wire read  = s_req && !s_we;

    wire       is_coeff    = (s_addr >= G18_ACC_COEFF0) && (s_addr <= G18_ACC_COEFF0 + 8'd32) &&
                             (s_addr[1:0] == 2'b00);
    wire [3:0] coeff_index = (s_addr - G18_ACC_COEFF0) >> 2;

    wire is_ctrl   = (s_addr == G18_ACC_CTRL);
    wire is_config = (s_addr == G18_ACC_MODE) || (s_addr == G18_ACC_SHIFT) ||
                     (s_addr == G18_ACC_THRESHOLD) || (s_addr == G18_ACC_FORMAT) || is_coeff;

    // A coefficient is valid if the upper 24 bits are the sign extension of bit 7.
    wire coeff_in_range = (s_wdata[31:7] == 25'h0000000) || (s_wdata[31:7] == 25'h1FFFFFF);

    wire value_in_range = (s_addr == G18_ACC_FORMAT)    ? (s_wdata <= 32'd1) :
 (s_addr == G18_ACC_MODE)      ? (s_wdata <= 32'd3)     :
                          (s_addr == G18_ACC_SHIFT)     ? (s_wdata <= 32'd31)    :
                          (s_addr == G18_ACC_THRESHOLD) ? (s_wdata <= 32'd65535) :
                          is_coeff                      ? coeff_in_range         :
                                                          1'b0;

    // ---- START ---------------------------------------------------------------------------
    wire start_bit = write && is_ctrl && s_wdata[0];

    assign acc_start = start_bit && !acc_busy;

    // ---- Error causes ---------------------------------------------------------------------
    wire start_while_busy  = start_bit && acc_busy;
    wire config_while_busy = write && is_config && acc_busy;
    wire bad_value         = write && is_config && !acc_busy && !value_in_range;
    wire bad_offset        = write && !is_ctrl && !is_config;   // RO or unused
    wire new_error         = start_while_busy || config_while_busy || bad_value || bad_offset;

    wire config_write_ok   = write && is_config && !acc_busy && value_in_range;

    // ---- Registers -----------------------------------------------------------------------
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            cfg_mode      <= G18_MODE_GAUSSIAN;
            cfg_rgb       <= 1'b0;
            cfg_shift     <= 5'd0;
            cfg_threshold <= 16'd128;
            status_done   <= 1'b0;
            status_error  <= 1'b0;
            cycles        <= 32'd0;
            for (k = 0; k < 9; k = k + 1)
                coeff[k] <= ((k == 4) ? 8'sd4 : ((k == 1) || (k == 3) || (k == 5) || (k == 7)) ? 8'sd2 : 8'sd1);
        end else begin
            // Clear bits first ...
            if (write && is_ctrl && s_wdata[1])
                status_done <= 1'b0;
            if (write && is_ctrl && s_wdata[2])
                status_error <= 1'b0;

            // ... then START, then new events (a new event wins over a clear).
            if (acc_start) begin
                status_done <= 1'b0;
                cycles      <= 32'd0;
            end else if (acc_busy) begin
                cycles <= cycles + 32'd1;
            end

            if (acc_done)
                status_done <= 1'b1;
            if (new_error)
                status_error <= 1'b1;

            if (config_write_ok) begin
                if (s_addr == G18_ACC_MODE)
                    cfg_mode <= s_wdata[1:0];
                else if (s_addr == G18_ACC_FORMAT)
                    cfg_rgb <= s_wdata[0];
                else if (s_addr == G18_ACC_SHIFT)
                    cfg_shift <= s_wdata[4:0];
                else if (s_addr == G18_ACC_THRESHOLD)
                    cfg_threshold <= s_wdata[15:0];
                else
                    coeff[coeff_index] <= s_wdata[7:0];
            end
        end
    end

    // ---- Registered read data ---------------------------------------------------------
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            s_rdata <= 32'd0;
        end else if (read) begin
            if (is_coeff)
                s_rdata <= {{24{coeff[coeff_index][7]}}, coeff[coeff_index]};
            else begin
                case (s_addr)
                    G18_ACC_STATUS:    s_rdata <= {29'd0, status_error, status_done, acc_busy};
                    G18_ACC_MODE:      s_rdata <= {30'd0, cfg_mode};
                    G18_ACC_FORMAT:    s_rdata <= {31'd0, cfg_rgb};
                    G18_ACC_SHIFT:     s_rdata <= {27'd0, cfg_shift};
                    G18_ACC_THRESHOLD: s_rdata <= {16'd0, cfg_threshold};
                    G18_ACC_CYCLES:    s_rdata <= cycles;
                    G18_ACC_WIDTH:     s_rdata <= G18_IMG_WIDTH;
                    G18_ACC_HEIGHT:    s_rdata <= G18_IMG_HEIGHT;
                    default:           s_rdata <= 32'd0;     // CTRL and unused offsets
                endcase
            end
        end
    end

    assign cfg_coeff = {coeff[8], coeff[7], coeff[6], coeff[5], coeff[4],
                        coeff[3], coeff[2], coeff[1], coeff[0]};

endmodule
