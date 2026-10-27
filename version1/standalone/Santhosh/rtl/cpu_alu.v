// =============================================================================
// cpu_alu.v
// Group 18 - Processor                                    Owner: Gudipati Santhosh
// RV32I arithmetic and logic. Shifts use operand_b[4:0]. Combinational.
// =============================================================================
`timescale 1ns / 1ps

module cpu_alu (
    input  wire [3:0]  alu_op,
    input  wire [31:0] operand_a,
    input  wire [31:0] operand_b,
    output reg  [31:0] result
);

    `include "cpu_defs.vh"

    wire [4:0] shift_amount = operand_b[4:0];

    always @* begin
        case (alu_op)
            ALU_ADD:    result = operand_a + operand_b;
            ALU_SUB:    result = operand_a - operand_b;
            ALU_SLL:    result = operand_a << shift_amount;
            ALU_SLT:    result = ($signed(operand_a) < $signed(operand_b)) ? 32'd1 : 32'd0;
            ALU_SLTU:   result = (operand_a < operand_b) ? 32'd1 : 32'd0;
            ALU_XOR:    result = operand_a ^ operand_b;
            ALU_SRL:    result = operand_a >> shift_amount;
            ALU_SRA:    result = $signed(operand_a) >>> shift_amount;
            ALU_OR:     result = operand_a | operand_b;
            ALU_AND:    result = operand_a & operand_b;
            ALU_PASS_B: result = operand_b;
            default:    result = 32'd0;
        endcase
    end

endmodule
