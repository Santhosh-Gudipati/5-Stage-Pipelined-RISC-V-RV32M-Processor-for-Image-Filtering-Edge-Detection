// =============================================================================
// nexys_a7_top.v
// Group 18 - Board support                           Owner: Ambati N Nachekketh
//
// Top level for the Digilent Nexys A7-100T (xc7a100tcsg324-1), contract
// section 9.
//
//   CLK100MHZ (E3) -> MMCME2_BASE (x10 = 1 GHz VCO, /40) -> BUFG -> clk 25 MHz
//   rst_n : low while CPU_RESETN is pressed or the MMCM is not locked;
//           released 3 clock edges later (reset_sync)
//   LED[13:0] = soc_led from the SoC
//   LED[14]   = clock locked and reset released
//   LED[15]   = heartbeat, counter bit HEARTBEAT_BIT (bit 23: about 1.5 Hz)
//
// The SoC itself (module g18_soc) is created at integration. Its ports are
// fixed by the contract: clk, rst_n, uart_rx, uart_tx, soc_led[13:0].
// UART_TXD_IN is data FROM the laptop; UART_RXD_OUT is data TO the laptop.
// =============================================================================
`timescale 1ns / 1ps

module nexys_a7_top #(
    // [INTEGRATION CHANGE] Forward memory initialization parameters | allow portable compiled firmware paths | original: parameter HEARTBEAT_BIT = 23
    parameter HEARTBEAT_BIT = 23,
    parameter IMEM_FILE = "firmware/imem.mem",
    parameter DMEM_FILE = "firmware/dmem.mem",
    parameter IMAGE_FILE = "firmware/stored_image.mem"
) (
    input  wire        CLK100MHZ,
    input  wire        CPU_RESETN,
    input  wire        UART_TXD_IN,
    output wire        UART_RXD_OUT,
    output wire [15:0] LED
);

    // ---- Clock: 100 MHz -> 25 MHz --------------------------------------------------
    wire clk_feedback;
    wire clk_25_unbuffered;
    wire clk;
    wire mmcm_locked;

    MMCME2_BASE #(
        .CLKIN1_PERIOD    (10.0),      // 100 MHz input
        .DIVCLK_DIVIDE    (1),
        .CLKFBOUT_MULT_F  (10.0),      // VCO = 1000 MHz
        .CLKOUT0_DIVIDE_F (40.0),      // 1000 / 40 = 25 MHz
        .STARTUP_WAIT     ("FALSE")
    ) clock_generator (
        .CLKIN1    (CLK100MHZ),
        .CLKFBIN   (clk_feedback),
        .CLKFBOUT  (clk_feedback),
        .CLKOUT0   (clk_25_unbuffered),
        .LOCKED    (mmcm_locked),
        .PWRDWN    (1'b0),
        .RST       (1'b0)
    );

    BUFG clock_buffer (
        .I (clk_25_unbuffered),
        .O (clk)
    );

    // ---- Reset ----------------------------------------------------------------------
    wire rst_n;

    reset_sync #(
        .STAGES (3)
    ) reset_generator (
        .clk           (clk),
        .reset_request (!CPU_RESETN || !mmcm_locked),
        .rst_n         (rst_n)
    );

    // ---- Heartbeat ------------------------------------------------------------------
    reg [HEARTBEAT_BIT:0] heartbeat;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            heartbeat <= 0;
        else
            heartbeat <= heartbeat + 1'b1;
    end

    // ---- SoC (provided at integration) ---------------------------------------------
    wire [13:0] soc_led;

    // [INTEGRATION CHANGE] Pass initialization paths to real SoC | use compiled C and stored image in all Vivado runs | original: g18_soc soc (
    g18_soc #(.IMEM_FILE(IMEM_FILE), .DMEM_FILE(DMEM_FILE), .IMAGE_FILE(IMAGE_FILE)) soc (
        .clk     (clk),
        .rst_n   (rst_n),
        .uart_rx (UART_TXD_IN),
        .uart_tx (UART_RXD_OUT),
        .soc_led (soc_led)
    );

    assign LED = {heartbeat[HEARTBEAT_BIT], rst_n, soc_led};

endmodule
