// =============================================================================
// soc_interconnect.v
// Group 18 - SoC interconnect                  Owner: Tadi Lakshmi Sai Srinivas
//
// Connects the CPU data bus (contract 2.2) to the eight data slaves of the
// memory map (contract 3). One request at a time, no buffering:
//
//   - Address decoding selects at most one slave.
//   - dbus_err (with dbus_ready = 1) for an unmapped address, a data access
//     to IMEM, or an MMIO access that is not a full 32-bit word.
//   - Wait states: dbus_ready is the selected slave's s_ready.
//   - A slave sees <name>_req only for a decoded, error-free request; the
//     transaction happens exactly once, on the edge where req and ready
//     are both 1.
//   - Read data: the slave registers it; this module remembers which slave
//     accepted the previous request and routes that slave's s_rdata to
//     dbus_rdata in the following cycle.
//
// Shared request signals (slv_we, slv_be, slv_wdata, slv_addr) go to every
// slave; each slave uses only the low address bits of its region.
// =============================================================================
`timescale 1ns / 1ps

module soc_interconnect (
    input  wire        clk,
    input  wire        rst_n,

    // CPU data bus
    input  wire        dbus_req,
    input  wire        dbus_we,
    input  wire [31:0] dbus_addr,
    input  wire [3:0]  dbus_be,
    input  wire [31:0] dbus_wdata,
    output wire        dbus_ready,
    output wire        dbus_err,
    output reg  [31:0] dbus_rdata,

    // Shared request lines to all slaves
    output wire        slv_we,
    output wire [31:0] slv_addr,
    output wire [3:0]  slv_be,
    output wire [31:0] slv_wdata,

    // Per-slave request, ready and read data
    output wire        dmem_req,
    input  wire        dmem_ready,
    input  wire [31:0] dmem_rdata,
    output wire        img_in_req,
    input  wire        img_in_ready,
    input  wire [31:0] img_in_rdata,
    output wire        img_hw_req,
    input  wire        img_hw_ready,
    input  wire [31:0] img_hw_rdata,
    output wire        img_sw_req,
    input  wire        img_sw_ready,
    input  wire [31:0] img_sw_rdata,
    output wire        accel_req,
    input  wire        accel_ready,
    input  wire [31:0] accel_rdata,
    output wire        uart_req,
    input  wire        uart_ready,
    input  wire [31:0] uart_rdata,
    output wire        counter_req,
    input  wire        counter_ready,
    input  wire [31:0] counter_rdata,
    output wire        scratch_req,
    input  wire        scratch_ready,
    input  wire [31:0] scratch_rdata
);

    `include "g18_contract.vh"

    // ---- Address decoding ------------------------------------------------------------
    function in_region;
        input [31:0] address;
        input [31:0] base;
        input [31:0] size;
        begin
            in_region = (address >= base) && (address - base < size);
        end
    endfunction

    wire hit_dmem    = in_region(dbus_addr, G18_DMEM_BASE,    G18_DMEM_SIZE);
    wire hit_img_in  = in_region(dbus_addr, G18_IMG_IN_BASE,  G18_IMG_SIZE);
    wire hit_img_hw  = in_region(dbus_addr, G18_IMG_HW_BASE,  G18_IMG_SIZE);
    wire hit_img_sw  = in_region(dbus_addr, G18_IMG_SW_BASE,  G18_IMG_SIZE);
    wire hit_accel   = in_region(dbus_addr, G18_ACCEL_BASE,   G18_ACCEL_SIZE);
    wire hit_uart    = in_region(dbus_addr, G18_UART_BASE,    G18_UART_SIZE);
    wire hit_counter = in_region(dbus_addr, G18_COUNTER_BASE, G18_COUNTER_SIZE);
    wire hit_scratch = in_region(dbus_addr, G18_SCRATCH_BASE, G18_SCRATCH_SIZE);

    wire hit_mmio   = hit_accel || hit_uart || hit_counter || hit_scratch;
    wire hit_slave  = hit_dmem || hit_img_in || hit_img_hw || hit_img_sw || hit_mmio;

    // IMEM is not a data slave, so a data access to it counts as unmapped
    // and gets an error like any other address outside the slave regions.
    wire bad_access = !hit_slave || (hit_mmio && (dbus_be != 4'b1111));

    assign dbus_err = dbus_req && bad_access;

    // ---- Requests to the slaves -------------------------------------------------------
    wire go = dbus_req && !bad_access;

    assign dmem_req    = go && hit_dmem;
    assign img_in_req  = go && hit_img_in;
    assign img_hw_req  = go && hit_img_hw;
    assign img_sw_req  = go && hit_img_sw;
    assign accel_req   = go && hit_accel;
    assign uart_req    = go && hit_uart;
    assign counter_req = go && hit_counter;
    assign scratch_req = go && hit_scratch;

    assign slv_we    = dbus_we;
    assign slv_addr  = dbus_addr;
    assign slv_be    = dbus_be;
    assign slv_wdata = dbus_wdata;

    // ---- Ready -------------------------------------------------------------------------
    wire selected_ready = (hit_dmem    && dmem_ready)    ||
                          (hit_img_in  && img_in_ready)  ||
                          (hit_img_hw  && img_hw_ready)  ||
                          (hit_img_sw  && img_sw_ready)  ||
                          (hit_accel   && accel_ready)   ||
                          (hit_uart    && uart_ready)    ||
                          (hit_counter && counter_ready) ||
                          (hit_scratch && scratch_ready);

    // Errors are answered immediately; otherwise the slave decides.
    assign dbus_ready = bad_access ? 1'b1 : selected_ready;

    wire accepted = dbus_req && dbus_ready;

    // ---- Response routing ---------------------------------------------------------------
    localparam [3:0] RESP_NONE    = 4'd0;
    localparam [3:0] RESP_DMEM    = 4'd1;
    localparam [3:0] RESP_IMG_IN  = 4'd2;
    localparam [3:0] RESP_IMG_HW  = 4'd3;
    localparam [3:0] RESP_IMG_SW  = 4'd4;
    localparam [3:0] RESP_ACCEL   = 4'd5;
    localparam [3:0] RESP_UART    = 4'd6;
    localparam [3:0] RESP_COUNTER = 4'd7;
    localparam [3:0] RESP_SCRATCH = 4'd8;

    reg [3:0] response_from;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            response_from <= RESP_NONE;
        end else if (accepted) begin
            if (bad_access)       response_from <= RESP_NONE;
            else if (hit_dmem)    response_from <= RESP_DMEM;
            else if (hit_img_in)  response_from <= RESP_IMG_IN;
            else if (hit_img_hw)  response_from <= RESP_IMG_HW;
            else if (hit_img_sw)  response_from <= RESP_IMG_SW;
            else if (hit_accel)   response_from <= RESP_ACCEL;
            else if (hit_uart)    response_from <= RESP_UART;
            else if (hit_counter) response_from <= RESP_COUNTER;
            else                  response_from <= RESP_SCRATCH;
        end
    end

    always @* begin
        case (response_from)
            RESP_DMEM:    dbus_rdata = dmem_rdata;
            RESP_IMG_IN:  dbus_rdata = img_in_rdata;
            RESP_IMG_HW:  dbus_rdata = img_hw_rdata;
            RESP_IMG_SW:  dbus_rdata = img_sw_rdata;
            RESP_ACCEL:   dbus_rdata = accel_rdata;
            RESP_UART:    dbus_rdata = uart_rdata;
            RESP_COUNTER: dbus_rdata = counter_rdata;
            RESP_SCRATCH: dbus_rdata = scratch_rdata;
            default:      dbus_rdata = 32'd0;
        endcase
    end

endmodule
