// =============================================================================
// cpu_hazard_unit.v
// Group 18 - Processor                                    Owner: Gudipati Santhosh
//
// Data hazards of the five-stage pipeline. Combinational.
//
// Forwarding to EX (per operand), youngest producer first:
//   FWD_MEM : the instruction in MEM writes the register and is not a load
//             (a load's data only arrives in WB)
//   FWD_WB  : the instruction in WB writes the register (any kind)
//   FWD_REG : the value read in ID (register file, with WB bypass)
//
// Load-use: the instruction in ID needs the register that a load in EX
// will write. ID and IF stall one cycle and a bubble goes into EX; one
// cycle later the load is in MEM, and when the consumer reaches EX the load
// is in WB, so FWD_WB supplies the data. x0 never causes a hazard.
// =============================================================================
`timescale 1ns / 1ps

module cpu_hazard_unit (
    // ID stage
    input  wire       id_valid,
    input  wire [4:0] id_rs1,
    input  wire [4:0] id_rs2,
    input  wire       id_uses_rs1,
    input  wire       id_uses_rs2,

    // EX stage
    input  wire       ex_valid,
    input  wire       ex_is_load,
    input  wire [4:0] ex_rd,
    input  wire [4:0] ex_rs1,
    input  wire [4:0] ex_rs2,

    // MEM stage
    input  wire       mem_valid,
    input  wire       mem_rd_write,
    input  wire       mem_is_load,
    input  wire [4:0] mem_rd,

    // WB stage
    input  wire       wb_valid,
    input  wire       wb_rd_write,
    input  wire [4:0] wb_rd,

    output wire       load_use,
    output wire [1:0] forward_a,
    output wire [1:0] forward_b
);

    localparam [1:0] FWD_REG = 2'd0;
    localparam [1:0] FWD_MEM = 2'd1;
    localparam [1:0] FWD_WB  = 2'd2;

    wire load_in_ex = ex_valid && ex_is_load && (ex_rd != 5'd0);

    assign load_use = id_valid && load_in_ex &&
                      ((id_uses_rs1 && (id_rs1 == ex_rd)) ||
                       (id_uses_rs2 && (id_rs2 == ex_rd)));

    wire mem_forwards = mem_valid && mem_rd_write && !mem_is_load && (mem_rd != 5'd0);
    wire wb_forwards  = wb_valid && wb_rd_write && (wb_rd != 5'd0);

    assign forward_a = (mem_forwards && (mem_rd == ex_rs1)) ? FWD_MEM :
                       (wb_forwards  && (wb_rd  == ex_rs1)) ? FWD_WB  : FWD_REG;
    assign forward_b = (mem_forwards && (mem_rd == ex_rs2)) ? FWD_MEM :
                       (wb_forwards  && (wb_rd  == ex_rs2)) ? FWD_WB  : FWD_REG;

endmodule
