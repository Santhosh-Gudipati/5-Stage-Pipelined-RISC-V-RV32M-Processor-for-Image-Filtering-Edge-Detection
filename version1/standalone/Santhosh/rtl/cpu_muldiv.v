// =============================================================================
// cpu_muldiv.v
// Group 18 - Processor                                    Owner: Gudipati Santhosh
//
// RV32M unit: MUL, MULH, MULHSU, MULHU, DIV, DIVU, REM, REMU (op = funct3).
//
// Handshake with the EX stage
//   start  : accepted when busy = 0; operands and op are captured then
//   busy   : 1 while an operation is in progress
//   done   : one-cycle pulse when result is valid
//   result : stays valid until the next accepted start
//   kill   : abandons the current operation (pipeline flush); no done pulse
//
// Multiplication (3 cycles from start to done)
//   Both operands are extended to 33 bits: with a copy of the sign bit for
//   a signed operand, with a 0 for an unsigned one. The signed 33 x 33
//   product then gives the exact 64-bit result for all four variants
//   (MULHSU = signed rs1 x unsigned rs2). Two register stages let the
//   synthesis tool use DSP blocks.
//
// Division (34 cycles, or 1 cycle for the special cases)
//   Restoring division of the magnitudes, one quotient bit per cycle,
//   then the signs are applied (quotient rounds toward zero, remainder has
//   the sign of the dividend). Special cases from the RISC-V specification:
//     divide by zero        : quotient = all ones, remainder = dividend
//     -2^31 / -1 (overflow) : quotient = -2^31,    remainder = 0
// =============================================================================
`timescale 1ns / 1ps

module cpu_muldiv (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        start,
    input  wire        kill,
    input  wire [2:0]  op,
    input  wire [31:0] operand_a,
    input  wire [31:0] operand_b,
    output wire        busy,
    output reg         done,
    output reg  [31:0] result
);

    localparam [2:0] S_IDLE   = 3'd0;
    localparam [2:0] S_MUL    = 3'd1;    // multiply the captured operands
    localparam [2:0] S_MUL_WB = 3'd2;    // select the low or high word
    localparam [2:0] S_DIV    = 3'd3;    // 32 division steps
    localparam [2:0] S_DIV_WB = 3'd4;    // apply signs

    reg [2:0] state;

    assign busy = (state != S_IDLE);

    // ---- Operation decode (at start) -------------------------------------------------
    wire is_div_op    = op[2];
    wire is_remainder = op[1];                         // REM, REMU
    wire div_signed   = is_div_op && !op[0];           // DIV, REM
    wire a_signed     = is_div_op ? div_signed : (op == 3'd1 || op == 3'd2);   // MULH, MULHSU
    wire b_signed     = is_div_op ? div_signed : (op == 3'd1);                 // MULH

    wire a_negative = a_signed && operand_a[31];
    wire b_negative = b_signed && operand_b[31];

    wire divide_by_zero = (operand_b == 32'd0);
    wire overflow       = div_signed && (operand_a == 32'h8000_0000) && (operand_b == 32'hFFFF_FFFF);

    // ---- Multiplier registers ---------------------------------------------------------
    reg signed [32:0] mul_a;
    reg signed [32:0] mul_b;
    reg signed [65:0] product;
    reg               want_high;

    // ---- Divider registers -----------------------------------------------------------
    reg [31:0] dividend_bits;      // shifts out the dividend, shifts in the quotient
    reg [31:0] divisor;
    reg [31:0] remainder;
    reg [5:0]  steps_left;
    reg        negate_quotient;
    reg        negate_remainder;
    reg        want_remainder;

    wire [32:0] trial      = {remainder, dividend_bits[31]};
    wire [32:0] difference = trial - {1'b0, divisor};
    wire        fits       = !difference[32];          // trial >= divisor

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state            <= S_IDLE;
            done             <= 1'b0;
            result           <= 32'd0;
            mul_a            <= 33'sd0;
            mul_b            <= 33'sd0;
            product          <= 66'sd0;
            want_high        <= 1'b0;
            dividend_bits    <= 32'd0;
            divisor          <= 32'd0;
            remainder        <= 32'd0;
            steps_left       <= 6'd0;
            negate_quotient  <= 1'b0;
            negate_remainder <= 1'b0;
            want_remainder   <= 1'b0;
        end else if (kill) begin
            state <= S_IDLE;
            done  <= 1'b0;
        end else begin
            done <= 1'b0;

            case (state)
                S_IDLE: begin
                    if (start) begin
                        if (!is_div_op) begin
                            mul_a     <= {a_negative, operand_a};
                            mul_b     <= {b_negative, operand_b};
                            want_high <= (op != 3'd0);
                            state     <= S_MUL;
                        end else if (divide_by_zero) begin
                            result <= is_remainder ? operand_a : 32'hFFFF_FFFF;
                            done   <= 1'b1;
                        end else if (overflow) begin
                            result <= is_remainder ? 32'd0 : 32'h8000_0000;
                            done   <= 1'b1;
                        end else begin
                            dividend_bits    <= a_negative ? (32'd0 - operand_a) : operand_a;
                            divisor          <= b_negative ? (32'd0 - operand_b) : operand_b;
                            remainder        <= 32'd0;
                            steps_left       <= 6'd32;
                            negate_quotient  <= a_negative ^ b_negative;
                            negate_remainder <= a_negative;
                            want_remainder   <= is_remainder;
                            state            <= S_DIV;
                        end
                    end
                end

                S_MUL: begin
                    product <= mul_a * mul_b;
                    state   <= S_MUL_WB;
                end

                S_MUL_WB: begin
                    result <= want_high ? product[63:32] : product[31:0];
                    done   <= 1'b1;
                    state  <= S_IDLE;
                end

                S_DIV: begin
                    remainder     <= fits ? difference[31:0] : trial[31:0];
                    dividend_bits <= {dividend_bits[30:0], fits};
                    steps_left    <= steps_left - 6'd1;
                    if (steps_left == 6'd1)
                        state <= S_DIV_WB;
                end

                S_DIV_WB: begin
                    if (want_remainder)
                        result <= negate_remainder ? (32'd0 - remainder) : remainder;
                    else
                        result <= negate_quotient ? (32'd0 - dividend_bits) : dividend_bits;
                    done  <= 1'b1;
                    state <= S_IDLE;
                end

                default: state <= S_IDLE;
            endcase
        end
    end

endmodule
