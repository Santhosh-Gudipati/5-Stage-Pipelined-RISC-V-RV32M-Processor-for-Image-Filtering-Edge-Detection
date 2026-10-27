// =============================================================================
// rv32im_core.v
// Group 18 - Processor                                    Owner: Gudipati Santhosh
//
// Five-stage, in-order RV32IM processor (contract section 2).
//
//   IF  : pc_f addresses the instruction memory (ibus_req). The word arrives
//         one cycle later, while the instruction is in ID.
//   ID  : decode, register read (WB bypass inside the register file),
//         load-use detection. If ID stalls, the instruction word is copied
//         into id_hold, because the memory output is only valid for one cycle.
//   EX  : forwarding, ALU, branch decision, address and alignment check,
//         RV32M unit. Taken branches/jumps redirect fetch here (2 younger
//         instructions are flushed).
//   MEM : one data-bus request, held stable until dbus_ready.
//   WB  : load formatting and register write; retire pulse.
//
// Stalls (from strongest):
//   mem_wait   - MEM waits for dbus_ready: IF, ID, EX and MEM hold; WB gets
//                a bubble.
//   md_pending - EX waits for the RV32M unit: IF, ID, EX hold; MEM bubble.
//   load_use   - ID needs a load result: IF, ID hold; EX bubble.
// While EX holds, its operands are refreshed with the forwarded values every
// cycle, so a producer may leave MEM/WB without the value being lost.
//
// Faults (contract 2.3): an instruction that faults in EX, or a bus error
// in MEM, stops the processor. Older instructions finish; the faulting and
// all younger instructions have no effect. cpu_halted stays 1 until reset.
// A MEM fault has priority over an EX fault in the same cycle (it is older).
// =============================================================================
`timescale 1ns / 1ps

module rv32im_core #(
    parameter [31:0] RESET_PC = 32'h0000_0000
) (
    input  wire        clk,
    input  wire        rst_n,

    // Instruction port
    output wire        ibus_req,
    output wire [31:0] ibus_addr,
    input  wire [31:0] ibus_rdata,

    // Data bus
    output wire        dbus_req,
    output wire        dbus_we,
    output wire [31:0] dbus_addr,
    output wire [3:0]  dbus_be,
    output wire [31:0] dbus_wdata,
    input  wire        dbus_ready,
    input  wire        dbus_err,
    input  wire [31:0] dbus_rdata,

    // Status and performance
    output reg         cpu_halted,
    output reg  [3:0]  cpu_fault_code,
    output reg  [31:0] cpu_fault_pc,
    output wire        cpu_retire,
    output wire        cpu_stall,

    // Retirement trace (for testbenches; may be left open)
    output wire [31:0] retire_pc,
    output wire [31:0] retire_instr,
    output wire        retire_rd_write,
    output wire [4:0]  retire_rd,
    output wire [31:0] retire_rd_data
);

    `include "g18_contract.vh"
    `include "cpu_defs.vh"

    localparam [1:0] FWD_MEM = 2'd1;
    localparam [1:0] FWD_WB  = 2'd2;

    // =========================================================================
    // Pipeline registers
    // =========================================================================
    // IF
    reg  [31:0] pc_f;

    // IF/ID
    reg         d_valid;
    reg  [31:0] d_pc;
    reg         d_hold_valid;
    reg  [31:0] d_hold_instr;

    // ID/EX
    reg         e_valid;
    reg  [31:0] e_pc;
    reg  [31:0] e_instr;
    reg  [4:0]  e_rd;
    reg  [4:0]  e_rs1;
    reg  [4:0]  e_rs2;
    reg  [31:0] e_imm;
    reg  [31:0] e_a;                  // rs1 value (refreshed while EX holds)
    reg  [31:0] e_b;                  // rs2 value (refreshed while EX holds)
    reg         e_rd_write;
    reg  [3:0]  e_alu_op;
    reg         e_alu_src_pc;
    reg         e_alu_src_imm;
    reg         e_is_load;
    reg         e_is_store;
    reg  [1:0]  e_mem_size;
    reg         e_load_unsigned;
    reg         e_is_branch;
    reg         e_is_jal;
    reg         e_is_jalr;
    reg         e_is_muldiv;
    reg         e_illegal;
    reg         e_is_ecall;
    reg         e_is_ebreak;
    reg         e_md_started;         // RV32M operation sent to the unit
    reg         e_md_finished;        // result captured in e_md_value
    reg  [31:0] e_md_value;

    // EX/MEM
    reg         m_valid;
    reg  [31:0] m_pc;
    reg  [31:0] m_instr;
    reg  [4:0]  m_rd;
    reg         m_rd_write;
    reg  [31:0] m_result;             // ALU / link / RV32M result
    reg         m_is_load;
    reg         m_is_store;
    reg  [31:0] m_addr;
    reg  [3:0]  m_be;
    reg  [31:0] m_wdata;
    reg  [1:0]  m_mem_size;
    reg         m_load_unsigned;

    // MEM/WB
    reg         w_valid;
    reg  [31:0] w_pc;
    reg  [31:0] w_instr;
    reg  [4:0]  w_rd;
    reg         w_rd_write;
    reg  [31:0] w_result;
    reg         w_is_load;
    reg  [1:0]  w_mem_size;
    reg         w_load_unsigned;
    reg  [1:0]  w_addr_low;

    // =========================================================================
    // ID stage
    // =========================================================================
    wire [31:0] d_instr = d_hold_valid ? d_hold_instr : ibus_rdata;

    wire [4:0]  dec_rd;
    wire [4:0]  dec_rs1;
    wire [4:0]  dec_rs2;
    wire [31:0] dec_imm;
    wire        dec_uses_rs1;
    wire        dec_uses_rs2;
    wire        dec_rd_write;
    wire [3:0]  dec_alu_op;
    wire        dec_alu_src_pc;
    wire        dec_alu_src_imm;
    wire        dec_is_load;
    wire        dec_is_store;
    wire [1:0]  dec_mem_size;
    wire        dec_load_unsigned;
    wire        dec_is_branch;
    wire        dec_is_jal;
    wire        dec_is_jalr;
    wire        dec_is_muldiv;
    wire        dec_illegal;
    wire        dec_is_ecall;
    wire        dec_is_ebreak;

    cpu_decoder decoder (
        .instr         (d_instr),
        .rd            (dec_rd),
        .rs1           (dec_rs1),
        .rs2           (dec_rs2),
        .imm           (dec_imm),
        .uses_rs1      (dec_uses_rs1),
        .uses_rs2      (dec_uses_rs2),
        .rd_write      (dec_rd_write),
        .alu_op        (dec_alu_op),
        .alu_src_pc    (dec_alu_src_pc),
        .alu_src_imm   (dec_alu_src_imm),
        .is_load       (dec_is_load),
        .is_store      (dec_is_store),
        .mem_size      (dec_mem_size),
        .load_unsigned (dec_load_unsigned),
        .is_branch     (dec_is_branch),
        .is_jal        (dec_is_jal),
        .is_jalr       (dec_is_jalr),
        .is_muldiv     (dec_is_muldiv),
        .illegal       (dec_illegal),
        .is_ecall      (dec_is_ecall),
        .is_ebreak     (dec_is_ebreak)
    );

    // WB stage value (needed by the register file bypass and forwarding)
    wire [31:0] load_value;
    wire [31:0] wb_value   = w_is_load ? load_value : w_result;
    wire        wb_writes  = w_valid && w_rd_write;

    wire [31:0] reg_a;
    wire [31:0] reg_b;

    cpu_regfile regfile (
        .clk         (clk),
        .read_addr_a (dec_rs1),
        .read_addr_b (dec_rs2),
        .read_data_a (reg_a),
        .read_data_b (reg_b),
        .write_en    (wb_writes),
        .write_addr  (w_rd),
        .write_data  (wb_value)
    );

    // =========================================================================
    // Hazards and forwarding
    // =========================================================================
    wire       load_use;
    wire [1:0] forward_a;
    wire [1:0] forward_b;

    cpu_hazard_unit hazards (
        .id_valid     (d_valid),
        .id_rs1       (dec_rs1),
        .id_rs2       (dec_rs2),
        .id_uses_rs1  (dec_uses_rs1),
        .id_uses_rs2  (dec_uses_rs2),
        .ex_valid     (e_valid),
        .ex_is_load   (e_is_load),
        .ex_rd        (e_rd),
        .ex_rs1       (e_rs1),
        .ex_rs2       (e_rs2),
        .mem_valid    (m_valid),
        .mem_rd_write (m_rd_write),
        .mem_is_load  (m_is_load),
        .mem_rd       (m_rd),
        .wb_valid     (w_valid),
        .wb_rd_write  (w_rd_write),
        .wb_rd        (w_rd),
        .load_use     (load_use),
        .forward_a    (forward_a),
        .forward_b    (forward_b)
    );

    wire [31:0] ex_a = (forward_a == FWD_MEM) ? m_result :
                       (forward_a == FWD_WB)  ? wb_value : e_a;
    wire [31:0] ex_b = (forward_b == FWD_MEM) ? m_result :
                       (forward_b == FWD_WB)  ? wb_value : e_b;

    // =========================================================================
    // EX stage
    // =========================================================================
    wire [31:0] alu_result;

    cpu_alu alu (
        .alu_op    (e_alu_op),
        .operand_a (e_alu_src_pc  ? e_pc  : ex_a),
        .operand_b (e_alu_src_imm ? e_imm : ex_b),
        .result    (alu_result)
    );

    wire        branch_taken;
    wire [31:0] branch_target;
    wire        target_misaligned;

    cpu_branch_unit branch_unit (
        .is_branch         (e_is_branch),
        .is_jal            (e_is_jal),
        .is_jalr           (e_is_jalr),
        .funct3            (e_instr[14:12]),
        .pc                (e_pc),
        .imm               (e_imm),
        .rs1_value         (ex_a),
        .rs2_value         (ex_b),
        .taken             (branch_taken),
        .target            (branch_target),
        .target_misaligned (target_misaligned)
    );

    // Address, byte lanes and store data (memory address = ALU result).
    wire [3:0]  store_be;
    wire [31:0] store_data;
    wire        data_misaligned;

    cpu_load_store load_store (
        .size             (e_mem_size),
        .address_low      (alu_result[1:0]),
        .store_value      (ex_b),
        .byte_enable      (store_be),
        .store_data       (store_data),
        .misaligned       (data_misaligned),
        .load_size        (w_mem_size),
        .load_unsigned    (w_load_unsigned),
        .load_address_low (w_addr_low),
        .read_word        (dbus_rdata),
        .load_value       (load_value)
    );

    // RV32M unit
    wire        md_busy;
    wire        md_done;
    wire [31:0] md_result;

    wire mem_access    = m_valid && (m_is_load || m_is_store);
    wire mem_wait      = mem_access && !dbus_ready;
    wire mem_bus_fault = mem_access && dbus_ready && dbus_err;

    wire md_start   = e_valid && e_is_muldiv && !e_md_started && !mem_bus_fault;
    wire md_ready   = e_md_finished || (e_md_started && md_done);
    wire md_pending = e_valid && e_is_muldiv && !md_ready;

    cpu_muldiv muldiv (
        .clk       (clk),
        .rst_n     (rst_n),
        .start     (md_start),
        .kill      (mem_bus_fault),
        .op        (e_instr[14:12]),
        .operand_a (ex_a),
        .operand_b (ex_b),
        .busy      (md_busy),
        .done      (md_done),
        .result    (md_result)
    );

    wire [31:0] md_value  = e_md_finished ? e_md_value : md_result;
    wire [31:0] ex_result = e_is_muldiv              ? md_value      :
                            (e_is_jal || e_is_jalr)  ? (e_pc + 32'd4) :
                                                       alu_result;

    // Stall and flush decisions
    wire ex_stall = mem_wait || md_pending;
    wire id_stall = ex_stall || load_use;

    wire ex_fault_now = e_valid && !ex_stall &&
                        (e_illegal || e_is_ecall || e_is_ebreak || target_misaligned ||
                         ((e_is_load || e_is_store) && data_misaligned));

    wire redirect    = e_valid && !ex_stall && !ex_fault_now && !mem_bus_fault && branch_taken;
    wire stop_now    = ex_fault_now || mem_bus_fault;
    wire fetch_issue = !cpu_halted && !stop_now && !id_stall && !redirect;

    reg [3:0] ex_fault_code;

    always @* begin
        if (e_illegal)
            ex_fault_code = G18_FAULT_ILLEGAL;
        else if (e_is_ecall)
            ex_fault_code = G18_FAULT_ECALL;
        else if (e_is_ebreak)
            ex_fault_code = G18_FAULT_EBREAK;
        else if (target_misaligned)
            ex_fault_code = G18_FAULT_TARGET_ALIGN;
        else
            ex_fault_code = G18_FAULT_DATA_ALIGN;
    end

    // =========================================================================
    // Outputs
    // =========================================================================
    assign ibus_req   = fetch_issue;
    assign ibus_addr  = pc_f;

    assign dbus_req   = mem_access;
    assign dbus_we    = m_is_store;
    assign dbus_addr  = m_addr;
    assign dbus_be    = m_be;
    assign dbus_wdata = m_wdata;

    assign cpu_retire = w_valid;
    assign cpu_stall  = !cpu_halted && id_stall;

    assign retire_pc       = w_pc;
    assign retire_instr    = w_instr;
    assign retire_rd_write = wb_writes && (w_rd != 5'd0);
    assign retire_rd       = w_rd;
    assign retire_rd_data  = wb_value;

    // =========================================================================
    // Sequential logic
    // =========================================================================
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pc_f            <= RESET_PC;
            d_valid         <= 1'b0;
            d_pc            <= 32'd0;
            d_hold_valid    <= 1'b0;
            d_hold_instr    <= 32'd0;

            e_valid         <= 1'b0;
            e_pc            <= 32'd0;
            e_instr         <= 32'd0;
            e_rd            <= 5'd0;
            e_rs1           <= 5'd0;
            e_rs2           <= 5'd0;
            e_imm           <= 32'd0;
            e_a             <= 32'd0;
            e_b             <= 32'd0;
            e_rd_write      <= 1'b0;
            e_alu_op        <= ALU_ADD;
            e_alu_src_pc    <= 1'b0;
            e_alu_src_imm   <= 1'b0;
            e_is_load       <= 1'b0;
            e_is_store      <= 1'b0;
            e_mem_size      <= SIZE_WORD;
            e_load_unsigned <= 1'b0;
            e_is_branch     <= 1'b0;
            e_is_jal        <= 1'b0;
            e_is_jalr       <= 1'b0;
            e_is_muldiv     <= 1'b0;
            e_illegal       <= 1'b0;
            e_is_ecall      <= 1'b0;
            e_is_ebreak     <= 1'b0;
            e_md_started    <= 1'b0;
            e_md_finished   <= 1'b0;
            e_md_value      <= 32'd0;

            m_valid         <= 1'b0;
            m_pc            <= 32'd0;
            m_instr         <= 32'd0;
            m_rd            <= 5'd0;
            m_rd_write      <= 1'b0;
            m_result        <= 32'd0;
            m_is_load       <= 1'b0;
            m_is_store      <= 1'b0;
            m_addr          <= 32'd0;
            m_be            <= 4'd0;
            m_wdata         <= 32'd0;
            m_mem_size      <= SIZE_WORD;
            m_load_unsigned <= 1'b0;

            w_valid         <= 1'b0;
            w_pc            <= 32'd0;
            w_instr         <= 32'd0;
            w_rd            <= 5'd0;
            w_rd_write      <= 1'b0;
            w_result        <= 32'd0;
            w_is_load       <= 1'b0;
            w_mem_size      <= SIZE_WORD;
            w_load_unsigned <= 1'b0;
            w_addr_low      <= 2'd0;

            cpu_halted      <= 1'b0;
            cpu_fault_code  <= G18_FAULT_NONE;
            cpu_fault_pc    <= 32'd0;
        end else begin
            // -----------------------------------------------------------------
            // Faults
            // -----------------------------------------------------------------
            if (mem_bus_fault) begin
                cpu_halted     <= 1'b1;
                cpu_fault_code <= G18_FAULT_BUS_ERROR;
                cpu_fault_pc   <= m_pc;
            end else if (ex_fault_now && !cpu_halted) begin
                cpu_halted     <= 1'b1;
                cpu_fault_code <= ex_fault_code;
                cpu_fault_pc   <= e_pc;
            end

            // -----------------------------------------------------------------
            // MEM -> WB (a bus-error instruction does not retire)
            // -----------------------------------------------------------------
            if (mem_wait) begin
                w_valid <= 1'b0;
            end else begin
                w_valid         <= m_valid && !mem_bus_fault;
                w_pc            <= m_pc;
                w_instr         <= m_instr;
                w_rd            <= m_rd;
                w_rd_write      <= m_rd_write;
                w_result        <= m_result;
                w_is_load       <= m_is_load;
                w_mem_size      <= m_mem_size;
                w_load_unsigned <= m_load_unsigned;
                w_addr_low      <= m_addr[1:0];
            end

            // -----------------------------------------------------------------
            // EX -> MEM
            // -----------------------------------------------------------------
            if (!mem_wait) begin
                m_valid         <= e_valid && !ex_stall && !stop_now;
                m_pc            <= e_pc;
                m_instr         <= e_instr;
                m_rd            <= e_rd;
                m_rd_write      <= e_rd_write;
                m_result        <= ex_result;
                m_is_load       <= e_is_load;
                m_is_store      <= e_is_store;
                m_addr          <= alu_result;
                m_be            <= store_be;
                m_wdata         <= store_data;
                m_mem_size      <= e_mem_size;
                m_load_unsigned <= e_load_unsigned;
            end

            // -----------------------------------------------------------------
            // RV32M bookkeeping for the instruction in EX
            // -----------------------------------------------------------------
            if (md_start)
                e_md_started <= 1'b1;
            if (e_md_started && md_done && !e_md_finished) begin
                e_md_finished <= 1'b1;
                e_md_value    <= md_result;
            end

            // -----------------------------------------------------------------
            // ID -> EX
            // -----------------------------------------------------------------
            if (stop_now || cpu_halted) begin
                e_valid <= 1'b0;
            end else if (ex_stall) begin
                // EX holds: keep the forwarded operand values.
                e_a <= ex_a;
                e_b <= ex_b;
            end else begin
                e_valid         <= d_valid && !load_use && !redirect;
                e_pc            <= d_pc;
                e_instr         <= d_instr;
                e_rd            <= dec_rd;
                e_rs1           <= dec_rs1;
                e_rs2           <= dec_rs2;
                e_imm           <= dec_imm;
                e_a             <= reg_a;
                e_b             <= reg_b;
                e_rd_write      <= dec_rd_write;
                e_alu_op        <= dec_alu_op;
                e_alu_src_pc    <= dec_alu_src_pc;
                e_alu_src_imm   <= dec_alu_src_imm;
                e_is_load       <= dec_is_load;
                e_is_store      <= dec_is_store;
                e_mem_size      <= dec_mem_size;
                e_load_unsigned <= dec_load_unsigned;
                e_is_branch     <= dec_is_branch;
                e_is_jal        <= dec_is_jal;
                e_is_jalr       <= dec_is_jalr;
                e_is_muldiv     <= dec_is_muldiv;
                e_illegal       <= dec_illegal;
                e_is_ecall      <= dec_is_ecall;
                e_is_ebreak     <= dec_is_ebreak;
                e_md_started    <= 1'b0;
                e_md_finished   <= 1'b0;
            end

            // -----------------------------------------------------------------
            // IF -> ID
            // -----------------------------------------------------------------
            if (stop_now || cpu_halted || redirect) begin
                d_valid      <= 1'b0;
                d_hold_valid <= 1'b0;
            end else if (id_stall) begin
                // Keep the instruction word: the memory output will change.
                if (d_valid && !d_hold_valid) begin
                    d_hold_valid <= 1'b1;
                    d_hold_instr <= ibus_rdata;
                end
            end else begin
                d_valid      <= fetch_issue;
                d_pc         <= pc_f;
                d_hold_valid <= 1'b0;
            end

            // -----------------------------------------------------------------
            // Program counter
            // -----------------------------------------------------------------
            if (redirect)
                pc_f <= branch_target;
            else if (fetch_issue)
                pc_f <= pc_f + 32'd4;
        end
    end

endmodule
