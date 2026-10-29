// =============================================================================
// g18_contract.vh  -  Group 18 shared constants, contract G18-IF v2.0
// Include INSIDE a module body:   `include "g18_contract.vh"
// Do not edit alone: see G18_INTERFACE_CONTRACT.md and SHA256SUMS.
// =============================================================================

localparam [31:0] G18_CONTRACT_VERSION = 32'h0002_0000;   // v2.0

// ---- Memory map (byte addresses) ---------------------------------------------
localparam [31:0] G18_IMEM_BASE     = 32'h0000_0000;
localparam [31:0] G18_IMEM_SIZE     = 32'h0000_8000;
localparam [31:0] G18_DMEM_BASE     = 32'h0001_0000;
localparam [31:0] G18_DMEM_SIZE     = 32'h0000_8000;
localparam [31:0] G18_IMG_IN_BASE   = 32'h0002_0000;
localparam [31:0] G18_IMG_HW_BASE   = 32'h0002_4000;
localparam [31:0] G18_IMG_SW_BASE   = 32'h0002_8000;
localparam [31:0] G18_IMG_SIZE      = 32'h0000_3000;
localparam [31:0] G18_ACCEL_BASE    = 32'h4000_0000;
localparam [31:0] G18_ACCEL_SIZE    = 32'h0000_0100;
localparam [31:0] G18_UART_BASE     = 32'h4000_0100;
localparam [31:0] G18_UART_SIZE     = 32'h0000_0010;
localparam [31:0] G18_COUNTER_BASE  = 32'h4000_0200;
localparam [31:0] G18_COUNTER_SIZE  = 32'h0000_0010;
localparam [31:0] G18_SCRATCH_BASE  = 32'h4000_0300;
localparam [31:0] G18_SCRATCH_SIZE  = 32'h0000_0040;

// ---- Accelerator register offsets -----------------------------------------
localparam [7:0] G18_ACC_CTRL       = 8'h00;
localparam [7:0] G18_ACC_STATUS     = 8'h04;
localparam [7:0] G18_ACC_MODE       = 8'h08;
localparam [7:0] G18_ACC_SHIFT      = 8'h0C;
localparam [7:0] G18_ACC_THRESHOLD  = 8'h10;
localparam [7:0] G18_ACC_CYCLES     = 8'h14;
localparam [7:0] G18_ACC_WIDTH      = 8'h18;
localparam [7:0] G18_ACC_HEIGHT     = 8'h1C;
localparam [7:0] G18_ACC_COEFF0     = 8'h40;   // COEFF[k] at 0x40 + 4k

localparam [7:0] G18_ACC_FORMAT = 8'h20; // 0 gray, 1 planar RGB

// ---- Filter modes -----------------------------------------------------------
localparam [1:0] G18_MODE_GAUSSIAN  = 2'd0;
localparam [1:0] G18_MODE_SHARPEN   = 2'd1;
localparam [1:0] G18_MODE_SOBEL     = 2'd2;
localparam [1:0] G18_MODE_CUSTOM    = 2'd3;

// ---- Image ----------------------------------------------------------------
localparam integer G18_IMG_WIDTH    = 64;
localparam integer G18_IMG_HEIGHT   = 64;
localparam integer G18_IMG_PIXELS   = 4096;
localparam integer G18_RGB_BYTES = 12288;
localparam integer G18_GAUSS_SHIFT  = 4;

// ---- UART register offsets ------------------------------------------------
localparam [3:0] G18_UART_TXDATA    = 4'h0;
localparam [3:0] G18_UART_STATUS    = 4'h4;
localparam [3:0] G18_UART_RXDATA    = 4'h8;
localparam [3:0] G18_UART_CTRL      = 4'hC;
localparam integer G18_UART_CLKS_PER_BIT = 217;   // 25 MHz / 115200
localparam integer G18_UART_FIFO_DEPTH   = 16;

// ---- Counter offsets --------------------------------------------------------
localparam [3:0] G18_CNT_CYCLE      = 4'h0;
localparam [3:0] G18_CNT_INSTRET    = 4'h4;
localparam [3:0] G18_CNT_STALL      = 4'h8;

// ---- CPU fault codes --------------------------------------------------------
localparam [3:0] G18_FAULT_NONE           = 4'd0;
localparam [3:0] G18_FAULT_ILLEGAL        = 4'd1;
localparam [3:0] G18_FAULT_TARGET_ALIGN   = 4'd2;
localparam [3:0] G18_FAULT_DATA_ALIGN     = 4'd3;
localparam [3:0] G18_FAULT_BUS_ERROR      = 4'd4;
localparam [3:0] G18_FAULT_ECALL          = 4'd5;
localparam [3:0] G18_FAULT_EBREAK         = 4'd6;
