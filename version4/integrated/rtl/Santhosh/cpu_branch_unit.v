// =============================================================================
// cpu_branch_unit.v
// Group 18 - Processor                                    Owner: Gudipati Santhosh
//
// Decides in EX whether control flow changes and where to.
//   branches : target = pc + imm, taken when the funct3 condition holds
//   JAL      : target = pc + imm, always taken
//   JALR     : target = (rs1 + imm) with bit 0 cleared, always taken
// target_misaligned = a taken target that is not a multiple of 4
// (instruction-address-misaligned, fault code 2; no compressed instructions).
// =============================================================================
`timescale 1ns / 1ps

module cpu_branch_unit (
    input  wire        is_branch,
    input  wire        is_jal,
    input  wire        is_jalr,
    input  wire [2:0]  funct3,
    input  wire [31:0] pc,
    input  wire [31:0] imm,
    input  wire [31:0] rs1_value,
    input  wire [31:0] rs2_value,
    output wire        taken,
    output wire [31:0] target,
    output wire        target_misaligned
);

    reg condition;

    always @* begin
        case (funct3)
            3'b000:  condition = (rs1_value == rs2_value);                    // BEQ
            3'b001:  condition = (rs1_value != rs2_value);                    // BNE
            3'b100:  condition = ($signed(rs1_value) <  $signed(rs2_value));  // BLT
            3'b101:  condition = ($signed(rs1_value) >= $signed(rs2_value));  // BGE
            3'b110:  condition = (rs1_value <  rs2_value);                    // BLTU
            3'b111:  condition = (rs1_value >= rs2_value);                    // BGEU
            default: condition = 1'b0;
        endcase
    end

    wire [31:0] jalr_sum = rs1_value + imm;

    assign taken             = is_jal || is_jalr || (is_branch && condition);
    assign target            = is_jalr ? {jalr_sum[31:1], 1'b0} : (pc + imm);
    assign target_misaligned = taken && (target[1:0] != 2'b00);

endmodule
