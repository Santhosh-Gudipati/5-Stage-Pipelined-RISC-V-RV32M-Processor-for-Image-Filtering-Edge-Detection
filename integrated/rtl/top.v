// [INTEGRATION CHANGE] New submission top | retain Nachekketh's board support and expose the agreed board pins | original: separate board top with missing SoC
`timescale 1ns/1ps
module top #(
    parameter IMEM_FILE = "firmware/imem.mem",
    parameter DMEM_FILE = "firmware/dmem.mem",
    parameter IMAGE_FILE = "firmware/stored_image.mem"
) (
    input wire CLK100MHZ, CPU_RESETN, UART_TXD_IN,
    output wire UART_RXD_OUT,
    output wire [15:0] LED
);
    nexys_a7_top #(.IMEM_FILE(IMEM_FILE), .DMEM_FILE(DMEM_FILE), .IMAGE_FILE(IMAGE_FILE)) board (
        .CLK100MHZ(CLK100MHZ), .CPU_RESETN(CPU_RESETN),
        .UART_TXD_IN(UART_TXD_IN), .UART_RXD_OUT(UART_RXD_OUT), .LED(LED)
    );
endmodule
