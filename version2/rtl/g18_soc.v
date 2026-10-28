// [INTEGRATION CHANGE] New CPU/SoC wrapper | replace the separate packages' SoC placeholders with real hardware | original: no integrated g18_soc
`timescale 1ns/1ps
module g18_soc #(
    parameter IMEM_FILE = "firmware/imem.mem",
    parameter DMEM_FILE = "firmware/dmem.mem",
    parameter IMAGE_FILE = "firmware/stored_image.mem",
    parameter UART_DIVIDER = 217
) (
    input wire clk, rst_n, uart_rx,
    output wire uart_tx,
    output wire [13:0] soc_led
);
    wire ibus_req;
    wire [31:0] ibus_addr, ibus_rdata, imem_word;
    reg instruction_in_range;
    wire dbus_req, dbus_we, dbus_ready, dbus_err;
    wire [31:0] dbus_addr, dbus_wdata, dbus_rdata;
    wire [3:0] dbus_be;
    wire cpu_halted, cpu_retire, cpu_stall;
    wire [3:0] cpu_fault_code;
    wire [31:0] cpu_fault_pc;
    rv32im_core cpu (
        .clk(clk), .rst_n(rst_n), .ibus_req(ibus_req), .ibus_addr(ibus_addr), .ibus_rdata(ibus_rdata),
        .dbus_req(dbus_req), .dbus_we(dbus_we), .dbus_addr(dbus_addr), .dbus_be(dbus_be),
        .dbus_wdata(dbus_wdata), .dbus_ready(dbus_ready), .dbus_err(dbus_err), .dbus_rdata(dbus_rdata),
        .cpu_halted(cpu_halted), .cpu_fault_code(cpu_fault_code), .cpu_fault_pc(cpu_fault_pc),
        .cpu_retire(cpu_retire), .cpu_stall(cpu_stall), .retire_pc(), .retire_instr(),
        .retire_rd_write(), .retire_rd(), .retire_rd_data()
    );
    // [INTEGRATION CHANGE] Qualify the delayed instruction response | match the standalone ROM's zero word outside 32 KiB, so invalid fetches fault instead of repeating stale data | original: direct word_ram output to ibus_rdata
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            instruction_in_range <= 1'b0;
        else if (ibus_req)
            instruction_in_range <= (ibus_addr < 32'h8000);
    end
    assign ibus_rdata = instruction_in_range ? imem_word : 32'd0;
    // Instruction RAM retains the required one-cycle synchronous latency.
    word_ram #(.WORDS(8192), .INIT_FILE(IMEM_FILE)) instruction_memory (
        .clk(clk), .s_req(ibus_req && ibus_addr < 32'h8000), .s_we(1'b0),
        .s_addr(ibus_addr[14:0]), .s_be(4'hf), .s_wdata(32'd0),
        .s_ready(), .s_rdata(imem_word)
    );
    g18_fabric #(.DMEM_FILE(DMEM_FILE), .IMAGE_FILE(IMAGE_FILE), .UART_DIVIDER(UART_DIVIDER)) fabric (
        .clk(clk), .rst_n(rst_n), .dbus_req(dbus_req), .dbus_we(dbus_we),
        .dbus_addr(dbus_addr), .dbus_be(dbus_be), .dbus_wdata(dbus_wdata),
        .dbus_ready(dbus_ready), .dbus_err(dbus_err), .dbus_rdata(dbus_rdata),
        .cpu_retire(cpu_retire), .cpu_stall(cpu_stall), .cpu_halted(cpu_halted),
        .cpu_fault_code(cpu_fault_code), .uart_rx(uart_rx), .uart_tx(uart_tx), .soc_led(soc_led)
    );
endmodule
