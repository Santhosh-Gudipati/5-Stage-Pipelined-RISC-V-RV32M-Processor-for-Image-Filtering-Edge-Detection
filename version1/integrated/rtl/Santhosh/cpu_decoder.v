// =============================================================================
// cpu_decoder.v
// Group 18 - Processor                                    Owner: Gudipati Santhosh
//
// Combinational RV32I + RV32M decoder (ID stage). Follows the RISC-V
// Unprivileged ISA: every encoding that is not an RV32IM instruction is
// marked illegal, including all CSR instructions, FENCE.I, compressed
// encodings (bits 1:0 != 11) and reserved funct3/funct7 values.
// FENCE is accepted and does nothing (one in-order hart, no caches).
// =============================================================================
`timescale 1ns / 1ps

module cpu_decoder (
    input  wire [31:0] instr,

    output wire [4:0]  rd,
    output wire [4:0]  rs1,
    output wire [4:0]  rs2,
    output reg  [31:0] imm,

    output reg         uses_rs1,
    output reg         uses_rs2,
    output reg         rd_write,

    output reg  [3:0]  alu_op,
    output reg         alu_src_pc,       // operand A = PC (AUIPC)
    output reg         alu_src_imm,      // operand B = immediate

    output reg         is_load,
    output reg         is_store,
    output reg  [1:0]  mem_size,
    output reg         load_unsigned,

    output reg         is_branch,
    output reg         is_jal,
    output reg         is_jalr,

    output reg         is_muldiv,

    output reg         illegal,
    output reg         is_ecall,
    output reg         is_ebreak
);

    `include "cpu_defs.vh"

    wire [6:0] opcode = instr[6:0];
    wire [2:0] funct3 = instr[14:12];
    wire [6:0] funct7 = instr[31:25];

    assign rd  = instr[11:7];
    assign rs1 = instr[19:15];
    assign rs2 = instr[24:20];

    // Immediates of the five formats (sign bit is always instr[31]).
    wire [31:0] imm_i = {{21{instr[31]}}, instr[30:20]};
    wire [31:0] imm_s = {{21{instr[31]}}, instr[30:25], instr[11:7]};
    wire [31:0] imm_b = {{20{instr[31]}}, instr[7], instr[30:25], instr[11:8], 1'b0};
    wire [31:0] imm_u = {instr[31:12], 12'd0};
    wire [31:0] imm_j = {{12{instr[31]}}, instr[19:12], instr[20], instr[30:21], 1'b0};

    // ALU operation selected by funct3 (register and immediate forms).
    function [3:0] alu_from_funct3;
        input [2:0] f3;
        input       alternate;               // funct7 = 0x20 (SUB / SRA)
        input       allow_sub;               // only the register form has SUB
        begin
            case (f3)
                3'd0:    alu_from_funct3 = (alternate && allow_sub) ? ALU_SUB : ALU_ADD;
                3'd1:    alu_from_funct3 = ALU_SLL;
                3'd2:    alu_from_funct3 = ALU_SLT;
                3'd3:    alu_from_funct3 = ALU_SLTU;
                3'd4:    alu_from_funct3 = ALU_XOR;
                3'd5:    alu_from_funct3 = alternate ? ALU_SRA : ALU_SRL;
                3'd6:    alu_from_funct3 = ALU_OR;
                default: alu_from_funct3 = ALU_AND;
            endcase
        end
    endfunction

    always @* begin
        imm           = 32'd0;
        uses_rs1      = 1'b0;
        uses_rs2      = 1'b0;
        rd_write      = 1'b0;
        alu_op        = ALU_ADD;
        alu_src_pc    = 1'b0;
        alu_src_imm   = 1'b0;
        is_load       = 1'b0;
        is_store      = 1'b0;
        mem_size      = SIZE_WORD;
        load_unsigned = 1'b0;
        is_branch     = 1'b0;
        is_jal        = 1'b0;
        is_jalr       = 1'b0;
        is_muldiv     = 1'b0;
        illegal       = 1'b0;
        is_ecall      = 1'b0;
        is_ebreak     = 1'b0;

        case (opcode)
            7'b0110111: begin                                   // LUI
                imm         = imm_u;
                alu_op      = ALU_PASS_B;
                alu_src_imm = 1'b1;
                rd_write    = 1'b1;
            end

            7'b0010111: begin                                   // AUIPC
                imm         = imm_u;
                alu_src_pc  = 1'b1;
                alu_src_imm = 1'b1;
                rd_write    = 1'b1;
            end

            7'b1101111: begin                                   // JAL
                imm      = imm_j;
                is_jal   = 1'b1;
                rd_write = 1'b1;
            end

            7'b1100111: begin                                   // JALR
                imm      = imm_i;
                uses_rs1 = 1'b1;
                is_jalr  = 1'b1;
                rd_write = 1'b1;
                illegal  = (funct3 != 3'd0);
            end

            7'b1100011: begin                                   // BEQ .. BGEU
                imm       = imm_b;
                uses_rs1  = 1'b1;
                uses_rs2  = 1'b1;
                is_branch = 1'b1;
                illegal   = (funct3 == 3'd2) || (funct3 == 3'd3);
            end

            7'b0000011: begin                                   // LB LH LW LBU LHU
                imm           = imm_i;
                uses_rs1      = 1'b1;
                rd_write      = 1'b1;
                is_load       = 1'b1;
                alu_src_imm   = 1'b1;
                mem_size      = funct3[1:0];                // 0 byte, 1 half, 2 word
                load_unsigned = funct3[2];
                illegal       = (funct3 == 3'd3) || (funct3 == 3'd6) || (funct3 == 3'd7);
            end

            7'b0100011: begin                                   // SB SH SW
                imm         = imm_s;
                uses_rs1    = 1'b1;
                uses_rs2    = 1'b1;
                is_store    = 1'b1;
                alu_src_imm = 1'b1;
                mem_size    = funct3[1:0];
                illegal     = (funct3 > 3'd2);
            end

            7'b0010011: begin                                   // OP-IMM
                imm         = imm_i;
                uses_rs1    = 1'b1;
                rd_write    = 1'b1;
                alu_src_imm = 1'b1;
                alu_op      = alu_from_funct3(funct3, funct7 == 7'h20, 1'b0);
                if (funct3 == 3'd1)
                    illegal = (funct7 != 7'h00);                       // SLLI
                else if (funct3 == 3'd5)
                    illegal = (funct7 != 7'h00) && (funct7 != 7'h20);  // SRLI / SRAI
            end

            7'b0110011: begin                                   // OP and RV32M
                uses_rs1 = 1'b1;
                uses_rs2 = 1'b1;
                rd_write = 1'b1;
                if (funct7 == 7'h01) begin
                    is_muldiv = 1'b1;
                end else begin
                    alu_op  = alu_from_funct3(funct3, funct7 == 7'h20, 1'b1);
                    illegal = !((funct7 == 7'h00) ||
                                ((funct7 == 7'h20) && ((funct3 == 3'd0) || (funct3 == 3'd5))));
                end
            end

            7'b0001111: begin                                   // FENCE (no-op)
                illegal = (funct3 != 3'd0);
            end

            7'b1110011: begin                                   // ECALL / EBREAK only
                is_ecall  = (instr == 32'h0000_0073);
                is_ebreak = (instr == 32'h0010_0073);
                illegal   = !(is_ecall || is_ebreak);
            end

            default: begin
                illegal = 1'b1;
            end
        endcase

        // An illegal instruction must have no side effects.
        if (illegal) begin
            rd_write  = 1'b0;
            is_load   = 1'b0;
            is_store  = 1'b0;
            is_branch = 1'b0;
            is_jal    = 1'b0;
            is_jalr   = 1'b0;
            is_muldiv = 1'b0;
        end
    end

endmodule
