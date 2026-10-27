# Full changed/new source

Complete source follows; unchanged implementation is listed in UNCHANGED_FILES.md.

## rtl/top.v

```verilog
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
```

## rtl/g18_soc.v

```verilog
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
```

## rtl/g18_fabric.v

```verilog
// [INTEGRATION CHANGE] New interconnect/accelerator wrapper | connect the five owners without merging their logic | original: no integration module
`timescale 1ns/1ps
module g18_fabric #(
    parameter DMEM_FILE = "firmware/dmem.mem",
    parameter IMAGE_FILE = "firmware/stored_image.mem",
    parameter UART_DIVIDER = 217
) (
    input wire clk, rst_n,
    input wire dbus_req, dbus_we,
    input wire [31:0] dbus_addr, dbus_wdata,
    input wire [3:0] dbus_be,
    output wire dbus_ready, dbus_err,
    output wire [31:0] dbus_rdata,
    input wire cpu_retire, cpu_stall, cpu_halted,
    input wire [3:0] cpu_fault_code,
    input wire uart_rx,
    output wire uart_tx,
    output wire [13:0] soc_led
);
    wire slv_we;
    wire [31:0] slv_addr, slv_wdata;
    wire [3:0] slv_be;
    wire dmem_req, dmem_ready, img_in_req, img_in_ready;
    wire img_hw_req, img_hw_ready, img_sw_req, img_sw_ready;
    wire accel_req, accel_ready, uart_req, uart_ready;
    wire counter_req, counter_ready, scratch_req, scratch_ready;
    wire [31:0] dmem_rdata, img_in_rdata, img_hw_rdata, img_sw_rdata;
    wire [31:0] accel_rdata, uart_rdata, counter_rdata, scratch_rdata;
    wire acc_start, acc_busy, acc_done, status_done, status_error;
    wire [1:0] cfg_mode;
    wire [4:0] cfg_shift;
    wire [15:0] cfg_threshold;
    wire [71:0] cfg_coeff;
    wire in_px_en, out_px_en, out_px_we;
    wire [11:0] in_px_addr, out_px_addr;
    wire [7:0] in_px_rdata, out_px_wdata;
    wire tap_valid, tap_last, res_valid;
    wire [3:0] tap_index;
    wire [7:0] tap_pixel, res_pixel;
    wire signed [31:0] res_sum_x, res_sum_y;
    wire rx_overflow, rx_frame_error, firmware_ready;

    soc_interconnect interconnect (
        .clk(clk), .rst_n(rst_n), .dbus_req(dbus_req), .dbus_we(dbus_we),
        .dbus_addr(dbus_addr), .dbus_be(dbus_be), .dbus_wdata(dbus_wdata),
        .dbus_ready(dbus_ready), .dbus_err(dbus_err), .dbus_rdata(dbus_rdata),
        .slv_we(slv_we), .slv_addr(slv_addr), .slv_be(slv_be), .slv_wdata(slv_wdata),
        .dmem_req(dmem_req), .dmem_ready(dmem_ready), .dmem_rdata(dmem_rdata),
        .img_in_req(img_in_req), .img_in_ready(img_in_ready), .img_in_rdata(img_in_rdata),
        .img_hw_req(img_hw_req), .img_hw_ready(img_hw_ready), .img_hw_rdata(img_hw_rdata),
        .img_sw_req(img_sw_req), .img_sw_ready(img_sw_ready), .img_sw_rdata(img_sw_rdata),
        .accel_req(accel_req), .accel_ready(accel_ready), .accel_rdata(accel_rdata),
        .uart_req(uart_req), .uart_ready(uart_ready), .uart_rdata(uart_rdata),
        .counter_req(counter_req), .counter_ready(counter_ready), .counter_rdata(counter_rdata),
        .scratch_req(scratch_req), .scratch_ready(scratch_ready), .scratch_rdata(scratch_rdata)
    );
    word_ram #(.WORDS(8192), .INIT_FILE(DMEM_FILE)) data_memory (
        .clk(clk), .s_req(dmem_req), .s_we(slv_we), .s_addr(slv_addr[14:0]),
        .s_be(slv_be), .s_wdata(slv_wdata), .s_ready(dmem_ready), .s_rdata(dmem_rdata)
    );
    image_buffer #(.INIT_FILE(IMAGE_FILE)) input_image (
        .clk(clk), .lock(acc_busy), .s_req(img_in_req), .s_we(slv_we),
        .s_addr(slv_addr[11:0]), .s_be(slv_be), .s_wdata(slv_wdata),
        .s_ready(img_in_ready), .s_rdata(img_in_rdata), .px_en(in_px_en),
        .px_we(1'b0), .px_addr(in_px_addr), .px_wdata(8'd0), .px_rdata(in_px_rdata)
    );
    image_buffer output_image (
        .clk(clk), .lock(acc_busy), .s_req(img_hw_req), .s_we(slv_we),
        .s_addr(slv_addr[11:0]), .s_be(slv_be), .s_wdata(slv_wdata),
        .s_ready(img_hw_ready), .s_rdata(img_hw_rdata), .px_en(out_px_en),
        .px_we(out_px_we), .px_addr(out_px_addr), .px_wdata(out_px_wdata), .px_rdata()
    );
    word_ram #(.WORDS(1024)) software_image (
        .clk(clk), .s_req(img_sw_req), .s_we(slv_we), .s_addr(slv_addr[11:0]),
        .s_be(slv_be), .s_wdata(slv_wdata), .s_ready(img_sw_ready), .s_rdata(img_sw_rdata)
    );
    accel_regs registers (
        .clk(clk), .rst_n(rst_n), .s_req(accel_req), .s_we(slv_we),
        .s_addr(slv_addr[7:0]), .s_be(slv_be), .s_wdata(slv_wdata),
        .s_ready(accel_ready), .s_rdata(accel_rdata),
        .acc_start(acc_start), .acc_busy(acc_busy), .acc_done(acc_done),
        .cfg_mode(cfg_mode), .cfg_shift(cfg_shift), .cfg_threshold(cfg_threshold),
        .cfg_coeff(cfg_coeff), .status_done(status_done), .status_error(status_error)
    );
    frame_controller controller (
        .clk(clk), .rst_n(rst_n), .acc_start(acc_start), .acc_busy(acc_busy), .acc_done(acc_done),
        .in_px_en(in_px_en), .in_px_addr(in_px_addr), .in_px_rdata(in_px_rdata),
        .out_px_en(out_px_en), .out_px_we(out_px_we), .out_px_addr(out_px_addr),
        .out_px_wdata(out_px_wdata), .tap_valid(tap_valid), .tap_index(tap_index),
        .tap_pixel(tap_pixel), .tap_last(tap_last), .res_valid(res_valid), .res_pixel(res_pixel)
    );
    filter_datapath datapath (
        .clk(clk), .rst_n(rst_n), .cfg_mode(cfg_mode), .cfg_shift(cfg_shift),
        .cfg_threshold(cfg_threshold), .cfg_coeff(cfg_coeff), .tap_valid(tap_valid),
        .tap_index(tap_index), .tap_pixel(tap_pixel), .tap_last(tap_last),
        .res_valid(res_valid), .res_pixel(res_pixel), .res_sum_x(res_sum_x), .res_sum_y(res_sum_y)
    );
    uart_periph #(.CLKS_PER_BIT(UART_DIVIDER)) uart (
        .clk(clk), .rst_n(rst_n), .s_req(uart_req), .s_we(slv_we),
        .s_addr(slv_addr[3:0]), .s_be(slv_be), .s_wdata(slv_wdata),
        .s_ready(uart_ready), .s_rdata(uart_rdata), .uart_rx(uart_rx), .uart_tx(uart_tx),
        .rx_overflow(rx_overflow), .rx_frame_error(rx_frame_error)
    );
    perf_counters counters (
        .clk(clk), .rst_n(rst_n), .cpu_retire(cpu_retire), .cpu_stall(cpu_stall),
        .s_req(counter_req), .s_we(slv_we), .s_addr(slv_addr[3:0]),
        .s_be(slv_be), .s_wdata(slv_wdata), .s_ready(counter_ready), .s_rdata(counter_rdata)
    );
    scratch_regs scratch (
        .clk(clk), .rst_n(rst_n), .s_req(scratch_req), .s_we(slv_we),
        .s_addr(slv_addr[5:0]), .s_be(slv_be), .s_wdata(slv_wdata),
        .s_ready(scratch_ready), .s_rdata(scratch_rdata), .firmware_ready(firmware_ready)
    );
    assign soc_led = {5'd0, cpu_halted, cpu_fault_code, rx_overflow,
                      firmware_ready, status_done, acc_busy};
endmodule
```

## rtl/Nachekketh/board/nexys_a7_top.v

```verilog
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
```

## firmware/tests/test_native.c

```c
/* ============================================================================
 * test_native.c - native (laptop) tests of the firmware C code
 * Owner: Tadi Lakshmi Sai Srinivas
 *
 * Built with the host compiler and -DG18_NATIVE; hardware is replaced by
 * native_platform.c. Expected values come from reference/sw_reference.py.
 * This checks the algorithms, the driver sequence and the protocol bytes.
 * It does not run on the RISC-V processor (that happens at integration).
 * Run from the package root:  build/native/test_native firmware/tests/data
 * ========================================================================== */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "platform.h"
#include "workloads.h"
#include "accel_driver.h"
#include "measure.h"
#include "protocol.h"
#include "startup.h"
#include "native_platform.h"

static int failures = 0;
static int checks = 0;
static const char *data_dir;

#define CHECK(condition, ...)                                      \
    do {                                                           \
        checks++;                                                  \
        if (!(condition)) {                                        \
            failures++;                                            \
            printf("ERROR: " __VA_ARGS__);                         \
            printf("\n");                                          \
        }                                                          \
    } while (0)

/* ---- data files ------------------------------------------------------------ */
static void load_pixels(const char *name, uint8_t *pixels)
{
    char path[512];
    snprintf(path, sizeof(path), "%s/%s.txt", data_dir, name);
    FILE *file = fopen(path, "r");
    if (file == NULL) {
        printf("FAIL native_tests: cannot open %s\n", path);
        exit(1);
    }
    for (int i = 0; i < 4096; i++) {
        // [INTEGRATION CHANGE] Read hex pixels | enforce one-hex-value-per-line golden format | original: int value; fscanf(file, "%d", &value)
        unsigned value;
        if (fscanf(file, "%x", &value) != 1) {
            printf("FAIL native_tests: %s is too short\n", path);
            exit(1);
        }
        pixels[i] = (uint8_t)value;
    }
    fclose(file);
}

typedef struct {
    char name[64];
    char image[32];
    filter_config config;
} test_case;

static int load_cases(test_case *cases, int maximum)
{
    char path[512];
    snprintf(path, sizeof(path), "%s/cases.txt", data_dir);
    FILE *file = fopen(path, "r");
    if (file == NULL) {
        printf("FAIL native_tests: cannot open %s\n", path);
        exit(1);
    }
    int count = 0;
    while (count < maximum) {
        test_case *c = &cases[count];
        int k[9];
        unsigned mode, shift, threshold;
        if (fscanf(file, "%63s %31s %u %u %u %d %d %d %d %d %d %d %d %d", c->name, c->image,
                   &mode, &shift, &threshold, &k[0], &k[1], &k[2], &k[3], &k[4], &k[5],
                   &k[6], &k[7], &k[8]) != 14) {
            break;
        }
        c->config.mode = mode;
        c->config.shift = shift;
        c->config.threshold = threshold;
        for (int i = 0; i < 9; i++) {
            c->config.coeff[i] = (int8_t)k[i];
        }
        count++;
    }
    fclose(file);
    return count;
}

static void copy_to_input(const uint8_t *pixels)
{
    volatile uint8_t *input = IMG_IN;
    for (int i = 0; i < 4096; i++) {
        input[i] = pixels[i];
    }
}

/* ---- 1. dot product and mean ---------------------------------------------------- */
static void test_scalars(void)
{
    char path[512];
    // [INTEGRATION CHANGE] Select flat hex scalar data | follow the golden format | original: snprintf(path, sizeof(path), "%s/scalars.txt", data_dir);
    snprintf(path, sizeof(path), "%s/scalars.mem", data_dir);
    FILE *file = fopen(path, "r");
    if (file == NULL) {
        printf("FAIL native_tests: cannot open %s\n", path);
        exit(1);
    }
    uint8_t stored[4096];
    load_pixels("stored_in", stored);
    copy_to_input(stored);

    const int32_t a[8] = { 3, -7, 12, -1, 25, -30, 8, -4 };
    const int32_t b[8] = { -2, 5, 9, -11, 4, 7, -6, 13 };
    // [INTEGRATION CHANGE] Read flat hex scalar goldens | same values without mixed decimal/text records | original: while (fscanf(file, "%15s %ld", word, &first) == 2)
    unsigned golden[9];
    for (int i = 0; i < 9; i++) {
        if (fscanf(file, "%x", &golden[i]) != 1) {
            printf("FAIL native_tests: truncated scalar golden file\n");
            exit(1);
        }
    }
    CHECK((uint32_t)dot_product(a, b, 8) == golden[0], "dot product mismatch");
    for (int i = 1; i < 9; i += 2) {
        int32_t mean = image_mean(IMG_IN, 4096, (int32_t)golden[i]);
        CHECK((uint32_t)mean == golden[i+1], "mean with divisor %u mismatch", golden[i]);
    }
    fclose(file);
}

/* ---- 2. software filters --------------------------------------------------------- */
static void test_filters(test_case *cases, int count)
{
    uint8_t input[4096];
    uint8_t expected[4096];
    char name[96];

    for (int i = 0; i < count; i++) {
        snprintf(name, sizeof(name), "%s_in", cases[i].image);
        load_pixels(name, input);
        snprintf(name, sizeof(name), "%s_out", cases[i].name);
        load_pixels(name, expected);
        copy_to_input(input);

        software_filter(IMG_IN, IMG_SW, &cases[i].config);
        uint32_t wrong = 0;
        for (int p = 0; p < 4096; p++) {
            if (IMG_SW[p] != expected[p]) {
                wrong++;
            }
        }
        CHECK(wrong == 0, "software filter %s: %u pixels differ", cases[i].name, wrong);
    }
    printf("COVER software_filter cases=%d (Gaussian, sharpen, Sobel, custom)\n", count);
}

/* ---- 3. accelerator driver and comparison ------------------------------------------ */
static void test_driver(test_case *cases, int count)
{
    uint8_t input[4096];
    uint8_t expected[4096];
    char name[96];
    int custom_seen = 0;

    for (int i = 0; i < count; i++) {
        snprintf(name, sizeof(name), "%s_in", cases[i].image);
        load_pixels(name, input);
        snprintf(name, sizeof(name), "%s_out", cases[i].name);
        load_pixels(name, expected);
        copy_to_input(input);

        mock_reset();
        mock.hw_result = expected;
        mock.reported_cycles = 46632;
        comparison result = compare_filter(&cases[i].config);

        uint32_t config_expected = (cases[i].config.mode == G18_MODE_CUSTOM) ? 12u : 3u;
        CHECK(result.status == ACCEL_OK, "%s: driver status %d", cases[i].name, result.status);
        CHECK(result.mismatches == 0, "%s: %u mismatches", cases[i].name, result.mismatches);
        CHECK(result.hardware_cycles == 46632, "%s: CYCLES not read back", cases[i].name);
        CHECK(result.path_cycles > 0 && result.software_cycles > 0, "%s: timers not used", cases[i].name);
        CHECK(mock.starts == 1 && mock.start_while_busy == 0, "%s: START sequence wrong", cases[i].name);
        CHECK(mock.config_at_start == config_expected,
              "%s: %u configuration writes before START, expected %u",
              cases[i].name, mock.config_at_start, config_expected);
        CHECK(mock.mode == cases[i].config.mode && mock.shift == cases[i].config.shift &&
              mock.threshold == cases[i].config.threshold, "%s: registers not programmed", cases[i].name);
        if (cases[i].config.mode == G18_MODE_CUSTOM) {
            custom_seen = 1;
            for (int k = 0; k < 9; k++) {
                uint32_t sign_extended = (uint32_t)(int32_t)cases[i].config.coeff[k];
                CHECK(mock.coeff_raw[k] == sign_extended, "%s: COEFF[%d] written as %08x",
                      cases[i].name, k, mock.coeff_raw[k]);
            }
        }
    }
    CHECK(custom_seen, "no custom-kernel case was tested");

    /* Five wrong hardware pixels must be counted. */
    load_pixels("noise_in", input);
    load_pixels("noise_gauss_out", expected);
    copy_to_input(input);
    expected[100] ^= 1u; expected[200] ^= 1u; expected[300] ^= 1u; expected[400] ^= 1u; expected[500] ^= 1u;
    mock_reset();
    mock.hw_result = expected;
    comparison result = compare_filter(&cases[3].config);
    CHECK(result.mismatches == 5, "mismatch count %u, expected 5", result.mismatches);

    /* Timeout, busy and configuration errors. */
    accel_timing timing;
    filter_config gauss = { 0, 0, 128, { 0 } };
    mock_reset();
    mock.never_finish = 1;
    CHECK(accel_run(&gauss, 1000, &timing) == ACCEL_ERR_TIMEOUT, "timeout not detected");

    mock_reset();
    mock.busy = 1;
    mock.never_finish = 1;
    CHECK(accel_configure(&gauss) == ACCEL_ERR_BUSY, "busy accelerator not detected");

    mock_reset();
    filter_config bad = { 5, 0, 128, { 0 } };
    CHECK(accel_configure(&bad) == ACCEL_ERR_CONFIG, "rejected configuration not detected");
    printf("COVER driver runs=%d timeout=1 busy=1 config_error=1 injected_mismatches=5\n", count + 1);
}

/* ---- 4. protocol ---------------------------------------------------------------------- */
static uint32_t out_u32(uint32_t position)
{
    return (uint32_t)mock.uart_out[position] | ((uint32_t)mock.uart_out[position + 1] << 8) |
           ((uint32_t)mock.uart_out[position + 2] << 16) | ((uint32_t)mock.uart_out[position + 3] << 24);
}

static void push_input(const uint8_t *bytes, uint32_t length)
{
    memcpy(&mock.uart_in[mock.uart_in_len], bytes, length);
    mock.uart_in_len += length;
}

static void test_protocol(test_case *cases, int count)
{
    uint8_t noise[4096];
    uint8_t expected_custom[4096];
    uint8_t expected_gauss[4096];
    const test_case *custom = NULL;

    for (int i = 0; i < count; i++) {
        if (strcmp(cases[i].name, "noise_custom_neg") == 0) {
            custom = &cases[i];
        }
    }
    CHECK(custom != NULL, "custom case missing");
    if (custom == NULL) {
        return;
    }
    load_pixels("noise_in", noise);
    load_pixels("noise_custom_neg_out", expected_custom);
    load_pixels("noise_gauss_out", expected_gauss);

    mock_reset();
    startup_results known = { 11u, 22u, 0u, { 1u, 2u, 3u } };
    protocol_set_startup(&known);

    /* P, T, U + image, F + coefficients */
    push_input((const uint8_t *)"PT", 2);
    push_input((const uint8_t *)"U", 1);
    push_input(noise, 4096);
    uint8_t packet[10] = { 'F' };
    for (int k = 0; k < 9; k++) {
        packet[1 + k] = (uint8_t)custom->config.coeff[k];   /* two's complement */
    }
    push_input(packet, 10);
    for (int i = 0; i < 4; i++) {
        protocol_handle_one_command();
    }

    CHECK(memcmp(mock.uart_out, "P18!", 4) == 0, "ping reply wrong");
    CHECK(memcmp(&mock.uart_out[4], "TST1", 4) == 0, "TST1 tag wrong");
    CHECK(out_u32(8) == 11u && out_u32(12) == 22u && out_u32(16) == 0u &&
          out_u32(20) == 1u && out_u32(24) == 2u && out_u32(28) == 3u, "TST1 values wrong");
    CHECK(memcmp(&mock.uart_out[32], "UOK!", 4) == 0, "upload reply wrong");
    CHECK(memcmp(&mock.uart_out[36], "FOK!", 4) == 0, "coefficient reply wrong");
    CHECK(memcmp((const void *)IMG_IN, noise, 4096) == 0, "uploaded image not in IMG_IN");

    /* R custom: mode 3, shift 3, threshold 300 (little-endian 0x012C) */
    uint32_t start = mock.uart_out_len;
    const uint8_t run_custom[5] = { 'R', 3, 3, 0x2C, 0x01 };
    push_input(run_custom, 5);
    mock.hw_result = expected_custom;
    mock.reported_cycles = 46632;
    protocol_handle_one_command();
    CHECK(mock.uart_out_len - start == 4 + 28 + 8192, "RES1 length %u", mock.uart_out_len - start);
    CHECK(memcmp(&mock.uart_out[start], "RES1", 4) == 0, "RES1 tag wrong");
    CHECK(out_u32(start + 4) == 3u && out_u32(start + 8) == 300u && out_u32(start + 12) == 3u,
          "RES1 mode/threshold/shift echo wrong");
    CHECK(out_u32(start + 20) == 46632u, "RES1 accelerator cycles wrong");
    CHECK(out_u32(start + 28) == 0u, "RES1 mismatch count %u", out_u32(start + 28));
    CHECK(memcmp(&mock.uart_out[start + 32], expected_custom, 4096) == 0, "RES1 software image wrong");
    CHECK(memcmp(&mock.uart_out[start + 32 + 4096], expected_custom, 4096) == 0, "RES1 hardware image wrong");
    for (int k = 0; k < 9; k++) {
        CHECK(mock.coeff_raw[k] == (uint32_t)(int32_t)custom->config.coeff[k], "uploaded COEFF[%d] wrong", k);
    }

    /* R Gaussian */
    start = mock.uart_out_len;
    const uint8_t run_gauss[5] = { 'R', 0, 4, 128, 0 };
    push_input(run_gauss, 5);
    mock.hw_result = expected_gauss;
    protocol_handle_one_command();
    CHECK(memcmp(&mock.uart_out[start + 32], expected_gauss, 4096) == 0, "Gaussian software image wrong");

    /* Errors: bad mode, bad shift, unknown command */
    start = mock.uart_out_len;
    const uint8_t errors_in[11] = { 'R', 7, 0, 0, 0, 'R', 0, 32, 0, 0, '?' };
    push_input(errors_in, 11);
    uint32_t starts_before = mock.starts;
    protocol_handle_one_command();
    protocol_handle_one_command();
    protocol_handle_one_command();
    CHECK(memcmp(&mock.uart_out[start], "ERR1", 4) == 0 && out_u32(start + 4) == 1u, "bad mode reply");
    CHECK(memcmp(&mock.uart_out[start + 8], "ERR1", 4) == 0 && out_u32(start + 12) == 1u, "bad shift reply");
    CHECK(memcmp(&mock.uart_out[start + 16], "ERR1", 4) == 0 && out_u32(start + 20) == 2u, "unknown reply");
    CHECK(mock.starts == starts_before, "invalid R must not start the accelerator");
    CHECK(mock.uart_in_pos == mock.uart_in_len, "protocol did not consume exactly the sent bytes");
    printf("COVER protocol commands=P,T,U,F,R(custom),R(gauss),ERR1(1),ERR1(1),ERR1(2) bytes_out=%u\n",
           mock.uart_out_len);
}

/* ---- 5. start-up checks ----------------------------------------------------------------- */
static void test_startup(test_case *cases, int count)
{
    uint8_t stored[4096];
    uint8_t outputs[3][4096];
    const char *names[3] = { "stored_gauss_out", "stored_sharp_out", "stored_sobel_out" };
    (void)cases;
    (void)count;

    load_pixels("stored_in", stored);
    copy_to_input(stored);
    mock_reset();
    for (int m = 0; m < 3; m++) {
        load_pixels(names[m], outputs[m]);
        mock.hw_by_mode[m] = outputs[m];
    }
    startup_results results;
    run_startup_checks(&results, NULL);
    CHECK((int32_t)results.dot_product == -132, "start-up dot product %d", (int32_t)results.dot_product);
    CHECK(results.mismatches[0] == 0 && results.mismatches[1] == 0 && results.mismatches[2] == 0,
          "start-up mismatches %u %u %u", results.mismatches[0], results.mismatches[1], results.mismatches[2]);
    CHECK(mock.scratch[SCRATCH_DOT] == results.dot_product && mock.scratch[SCRATCH_MEAN] == results.image_mean,
          "scratch registers not written");
    CHECK(mock.starts == 3, "start-up should run the accelerator 3 times");
}

int main(int argc, char **argv)
{
    data_dir = (argc > 1) ? argv[1] : "firmware/tests/data";
    static test_case cases[64];
    int count = load_cases(cases, 64);
    if (count < 10) {
        printf("FAIL native_tests: only %d cases loaded\n", count);
        return 1;
    }

    mock_reset();
    test_scalars();
    test_filters(cases, count);
    test_driver(cases, count);
    test_protocol(cases, count);
    test_startup(cases, count);

    printf("COVER native checks=%d\n", checks);
    if (failures != 0) {
        printf("FAIL native_tests: %d of %d checks failed\n", failures, checks);
        return 1;
    }
    printf("PASS native_tests: %d checks (workloads, driver, protocol, start-up) on the native mock\n", checks);
    return 0;
}
```

## sim/tb_board.v

```verilog
// [INTEGRATION CHANGE] New complete board smoke test | check clock/reset with the real SoC hierarchy | original: fake g18_soc board model
`timescale 1ps/1ps
module tb_board;
    `include "check.vh"
    reg CLK100MHZ=0;always #5000 CLK100MHZ=~CLK100MHZ;
    reg CPU_RESETN=0;
    wire UART_RXD_OUT;
    wire [15:0] LED;
    reg [31:0] c[0:21],clock_golden[0:2];
    time first_edge,second_edge;
    integer lock_wait;
    top dut(.CLK100MHZ(CLK100MHZ),.CPU_RESETN(CPU_RESETN),.UART_TXD_IN(1'b1),
        .UART_RXD_OUT(UART_RXD_OUT),.LED(LED));
    initial begin
        if($test$plusargs("VCD"))begin $dumpfile("tb_board.vcd");$dumpvars(0,tb_board);end
        $readmemh("sim/golden/controls.mem",c);$readmemh("sim/golden/clock.mem",clock_golden);
        repeat(100)@(negedge CLK100MHZ);
        check("reset held by physical reset input",LED[14],c[0]);
        CPU_RESETN=1;lock_wait=0;
        while(LED[14]!==1'b1 && lock_wait<10000)begin
            @(negedge CLK100MHZ);lock_wait=lock_wait+1;
        end
        repeat(10)@(negedge dut.board.clk);
        check("MMCM lock and reset release",LED[14],c[1]);
        @(posedge dut.board.clk);first_edge=$time;
        @(posedge dut.board.clk);second_edge=$time;
        check("25 MHz generated clock period in ps",second_edge-first_edge,clock_golden[1]);
        CPU_RESETN=0;#1;check("asynchronous board reset assertion",LED[14],c[0]);
        repeat(5)@(negedge dut.board.clk);CPU_RESETN=1;
        repeat(10)@(negedge dut.board.clk);check("reset recovery",LED[14],c[1]);
        finish_checks;
    end
    initial begin #100000000;check("board smoke timeout",0,check_constants[1]);finish_checks;end
endmodule
```

## sim/tb_cpu.v

```verilog
// [INTEGRATION CHANGE] New readmemh retirement checker | reuse architectural golden traces while retaining a clearly labelled external memory environment | original: standalone text-scanned CPU bench
`timescale 1ns/1ps
module tb_cpu;
    `include "check.vh"
    reg clk=0;always #20 clk=~clk;
    reg rst_n=0;
    wire ibus_req,dbus_req,dbus_we,dbus_ready,dbus_err;
    wire [31:0] ibus_addr,ibus_rdata,dbus_addr,dbus_wdata,dbus_rdata;
    wire [3:0] dbus_be;
    wire cpu_halted,cpu_retire,cpu_stall,retire_rd_write;
    wire [3:0] cpu_fault_code;
    wire [4:0] retire_rd;
    wire [31:0] cpu_fault_pc,retire_pc,retire_instr,retire_rd_data;
    reg [8*80-1:0] program_name;
    reg [8*180-1:0] file_name;
    reg [31:0] ending[0:2];
    reg [31:0] trace_words[0:199999];
    reg [31:0] expected_memory[0:16383];
    integer retired=0,wait_clocks=0,waited=0,cycles=0,i,status;
    wire in_ram=(dbus_addr>=32'h10000 && dbus_addr<32'h20000);
    assign dbus_ready=waited>=wait_clocks;
    assign dbus_err=!in_ram;
    // Verification-only 64 KiB external environment matches the ORIGINAL CPU
    // architectural golden programs; production SoC DMEM remains 32 KiB.
    always @(posedge clk)begin
        if(!rst_n || !dbus_req || dbus_ready)waited<=0;
        else waited<=waited+1;
    end
    rv32im_core dut(.clk(clk),.rst_n(rst_n),.ibus_req(ibus_req),.ibus_addr(ibus_addr),.ibus_rdata(ibus_rdata),
        .dbus_req(dbus_req),.dbus_we(dbus_we),.dbus_addr(dbus_addr),.dbus_be(dbus_be),.dbus_wdata(dbus_wdata),
        .dbus_ready(dbus_ready),.dbus_err(dbus_err),.dbus_rdata(dbus_rdata),.cpu_halted(cpu_halted),
        .cpu_fault_code(cpu_fault_code),.cpu_fault_pc(cpu_fault_pc),.cpu_retire(cpu_retire),.cpu_stall(cpu_stall),
        .retire_pc(retire_pc),.retire_instr(retire_instr),.retire_rd_write(retire_rd_write),
        .retire_rd(retire_rd),.retire_rd_data(retire_rd_data));
    word_ram #(.WORDS(8192)) instruction_memory(.clk(clk),.s_req(ibus_req),.s_we(1'b0),
        .s_addr(ibus_addr[14:0]),.s_be(4'hf),.s_wdata(32'd0),.s_ready(),.s_rdata(ibus_rdata));
    word_ram #(.WORDS(16384)) data_memory(.clk(clk),.s_req(dbus_req && dbus_ready && in_ram),
        .s_we(dbus_we),.s_addr(dbus_addr[15:0]),.s_be(dbus_be),.s_wdata(dbus_wdata),.s_ready(),.s_rdata(dbus_rdata));
    always @(posedge clk)begin
        if(rst_n && cpu_retire)begin
            if(retired>=ending[2])begin check("unexpected extra retired instruction",1,check_constants[0]);finish_checks;end
            $sformat(check_name,"%0s trace %0d PC",program_name,retired);
            check(check_name,retire_pc,trace_words[retired*5]);
            check("retired instruction",retire_instr,trace_words[retired*5+1]);
            check("register write enable",retire_rd_write,trace_words[retired*5+2]);
            if(retire_rd_write)begin
                check("destination register",retire_rd,trace_words[retired*5+3]);
                check("architectural register value",retire_rd_data,trace_words[retired*5+4]);
            end
            retired=retired+1;
        end
    end
    initial begin
        if($test$plusargs("VCD"))begin $dumpfile("tb_cpu.vcd");$dumpvars(0,tb_cpu);end
        program_name="arith";
        status=$value$plusargs("PROG=%s",program_name);
        status=$value$plusargs("WAIT=%d",wait_clocks);
        $sformat(file_name,"sim/golden/cpu_%0s_end.mem",program_name);$readmemh(file_name,ending);
        if(ending[2]>40000)begin check("trace fits checker",0,check_constants[1]);finish_checks;end
        $sformat(file_name,"sim/golden/cpu_%0s_trace.mem",program_name);
        if(ending[2]!=0)$readmemh(file_name,trace_words,0,ending[2]*5-1);
        $sformat(file_name,"sim/golden/cpu_%0s_data.mem",program_name);$readmemh(file_name,expected_memory);
        #1;
        $sformat(file_name,"sim/golden/cpu_%0s.mem",program_name);$readmemh(file_name,instruction_memory.memory);
        repeat(4)@(negedge clk);rst_n=1;
        while(!cpu_halted && cycles<300000)begin @(negedge clk);cycles=cycles+1;end
        repeat(10)@(negedge clk);
        check("CPU halted by expected terminating fault",cpu_halted,check_constants[1]);
        check("precise fault code",cpu_fault_code,ending[0]);check("precise fault PC",cpu_fault_pc,ending[1]);
        check("retirement count",retired,ending[2]);
        for(i=0;i<16384;i=i+1)begin
            $sformat(check_name,"final external RAM word %0d",i);
            check(check_name,data_memory.memory[i],expected_memory[i]);
        end
        finish_checks;
    end
endmodule
```

## sim/tb_fabric.v

```verilog
// [INTEGRATION CHANGE] New real-peripheral integration test | test bus, memories, control, filter and serial together | original: isolated slave models
`timescale 1ns/1ps
module tb_fabric;
    `include "check.vh"
    reg clk=0;always #20 clk=~clk;
    reg rst_n=0,dbus_req=0,dbus_we=0;
    reg [31:0] dbus_addr=0,dbus_wdata=0;
    reg [3:0] dbus_be=15;
    wire dbus_ready,dbus_err;
    wire [31:0] dbus_rdata;
    reg cpu_retire=0,cpu_stall=0;
    reg override_rx=0,serial_rx=1;
    wire uart_tx;
    wire uart_rx=override_rx?serial_rx:uart_tx;
    wire [13:0] soc_led;
    reg [31:0] input_pixels[0:4095],golden[0:4095],addresses[0:4095];
    reg [31:0] coeff[0:8],uart_bytes[0:23],c[0:21];
    reg [31:0] value,first,second,packed_word;
    reg [31:0] strobe_vectors[0:383];
    integer bank,case_number;
    reg [31:0] bank_address;
    integer i,j,mode,waited,total_waits=0,writes=0,watch_frame=0;
    reg [8*120-1:0] filename;
    g18_fabric #(.DMEM_FILE(""),.IMAGE_FILE("")) dut(
        .clk(clk),.rst_n(rst_n),.dbus_req(dbus_req),.dbus_we(dbus_we),
        .dbus_addr(dbus_addr),.dbus_wdata(dbus_wdata),.dbus_be(dbus_be),
        .dbus_ready(dbus_ready),.dbus_err(dbus_err),.dbus_rdata(dbus_rdata),
        .cpu_retire(cpu_retire),.cpu_stall(cpu_stall),.cpu_halted(1'b0),.cpu_fault_code(4'd0),
        .uart_rx(uart_rx),.uart_tx(uart_tx),.soc_led(soc_led));
    task access;
        input wr;input [31:0] addr,data;input [3:0] be;input expected_error;
        output [31:0] response;
        begin
            @(negedge clk);dbus_req=1;dbus_we=wr;dbus_addr=addr;dbus_wdata=data;dbus_be=be;
            waited=0;
            @(posedge clk);
            while(!dbus_ready && waited<100000)begin
                waited=waited+1;@(posedge clk);
            end
            if(!dbus_ready)begin check("bus transaction timeout",0,check_constants[1]);finish_checks;end
            check("bus acceptance/error",dbus_err,expected_error);
            total_waits=total_waits+waited;
            #1;response=dbus_rdata;
            @(negedge clk);dbus_req=0;
        end
    endtask
    task wr;
        input [31:0] addr,data;
        begin access(1,addr,data,15,0,value);end
    endtask
    task rd;
        input [31:0] addr;
        begin access(0,addr,0,15,0,value);end
    endtask
    always @(posedge clk)begin
        if(rst_n && watch_frame && dut.out_px_en && dut.out_px_we)begin
            if(writes>=4096)begin check("no extra output write",1,check_constants[0]);finish_checks;end
            $sformat(check_name,"frame %0d write %0d address",mode,writes);
            check(check_name,dut.out_px_addr,addresses[writes]);
            check("streamed output pixel",dut.out_px_wdata,golden[writes]);
            writes=writes+1;
        end
    end
    task bad_serial_frame;
        integer bit_number;
        begin
            override_rx=1;serial_rx=1;repeat(217)@(negedge clk);
            serial_rx=0;repeat(217)@(negedge clk);
            for(bit_number=0;bit_number<8;bit_number=bit_number+1)begin
                serial_rx=uart_bytes[2][bit_number];repeat(217)@(negedge clk);
            end
            serial_rx=0;repeat(217)@(negedge clk);
            serial_rx=1;repeat(434)@(negedge clk);override_rx=0;
        end
    endtask
    initial begin
        if($test$plusargs("VCD"))begin $dumpfile("tb_fabric.vcd");$dumpvars(0,tb_fabric);end
        $readmemh("sim/golden/stored_in.mem",input_pixels);
        $readmemh("sim/golden/addresses.mem",addresses);
        $readmemh("sim/golden/custom_coefficients.mem",coeff);
        $readmemh("sim/golden/controls.mem",c);
        $readmemh("sim/golden/strobes.mem",strobe_vectors);
        $readmemh("sim/golden/uart.mem",uart_bytes);
        repeat(4)@(negedge clk);rst_n=1;
        // Endpoints and all byte lanes of real word/image storage.
        wr(32'h10000,c[12]);rd(32'h10000);check("DMEM word",value,c[12]);
        access(1,32'h10000,32'haabbccdd,5,0,value);
        rd(32'h10000);check("DMEM byte strobes",value,c[13]);
        wr(32'h17ffc,c[14]);rd(32'h17ffc);check("DMEM final word",value,c[14]);
        access(0,32'h18000,0,15,1,value);
        access(0,32'h0,0,15,1,value);
        access(0,32'h40000000,0,1,1,value);
        for(i=0;i<16;i=i+1)begin wr(32'h40000300+i*4,addresses[i]);end
        for(i=0;i<16;i=i+1)begin rd(32'h40000300+i*4);check("scratch word",value,addresses[i]);end
        for(bank=0;bank<4;bank=bank+1)begin
            case(bank)
                0:bank_address=32'h10000;
                1:bank_address=32'h20000;
                2:bank_address=32'h21000;
                3:bank_address=32'h22000;
            endcase
            for(case_number=0;case_number<96;case_number=case_number+1)begin
                wr(bank_address,strobe_vectors[case_number*4+1]);
                access(1,bank_address,strobe_vectors[case_number*4+2],strobe_vectors[case_number*4],0,value);
                rd(bank_address);check("all memory byte-enable masks",value,strobe_vectors[case_number*4+3]);
            end
        end
        for(i=0;i<1024;i=i+1)begin
            packed_word={input_pixels[i*4+3][7:0],input_pixels[i*4+2][7:0],input_pixels[i*4+1][7:0],input_pixels[i*4][7:0]};
            wr(32'h20000+i*4,packed_word);
            wr(32'h22000+i*4,packed_word);
        end
        for(i=0;i<1024;i=i+1)begin
            packed_word={input_pixels[i*4+3][7:0],input_pixels[i*4+2][7:0],input_pixels[i*4+1][7:0],input_pixels[i*4][7:0]};
            rd(32'h20000+i*4);check("input BRAM CPU word",value,packed_word);
            rd(32'h22000+i*4);check("software BRAM CPU word",value,packed_word);
        end
        rd(32'h40000018);check("width",value,c[7]);rd(32'h4000001c);check("height",value,c[7]);
        wr(32'h40000008,4);rd(32'h40000004);check("invalid mode sticky error",value,c[4]);
        wr(32'h40000000,4);rd(32'h40000004);check("error cleared",value,c[0]);
        for(mode=0;mode<4;mode=mode+1)begin
            case(mode)
                0:filename="sim/golden/stored_gauss_out.mem";
                1:filename="sim/golden/stored_sharp_out.mem";
                2:filename="sim/golden/stored_sobel_out.mem";
                3:filename="sim/golden/stored_custom_out.mem";
            endcase
            $readmemh(filename,golden);
            wr(32'h40000000,6);wr(32'h40000008,mode);wr(32'h4000000c,mode==3?3:0);
            wr(32'h40000010,128);
            for(j=0;j<9;j=j+1)begin
                wr(32'h40000040+j*4,coeff[j]);rd(32'h40000040+j*4);check("signed coefficient",value,coeff[j]);
            end
            writes=0;watch_frame=1;wr(32'h40000000,1);
            wr(32'h40000008,0);rd(32'h40000004);check("busy configuration lock",value,c[5]);
            wr(32'h40000000,1);rd(32'h40000004);check("busy START rejected",value,c[5]);
            // A CPU access to an image really stalls until the frame completes.
            rd(32'h20000);check("CPU image access waited",waited!=0,c[1]);
            check("read after buffer unlock",value,{input_pixels[3][7:0],input_pixels[2][7:0],input_pixels[1][7:0],input_pixels[0][7:0]});
            watch_frame=0;
            check("full frame write count",writes,c[17]);
            rd(32'h40000004);check("DONE/error sticky, busy low",value,c[6]);
            for(i=0;i<1024;i=i+1)begin
                rd(32'h21000+i*4);
                for(j=0;j<4;j=j+1)begin
                    $sformat(check_name,"mode %0d output pixel %0d",mode,i*4+j);
                    check(check_name,(value>>(j*8))&255,golden[i*4+j]);
                end
            end
        end
        // Counter snapshot delta and event inputs through the real interconnect.
        rd(32'h40000200);first=value;repeat(100)@(negedge clk);
        rd(32'h40000200);second=value;check("cycle counter delta",second-first,c[16]);
        cpu_retire=1;cpu_stall=1;repeat(17)@(negedge clk);cpu_retire=0;cpu_stall=0;
        rd(32'h40000204);check("retirement counter",value,c[19]);
        rd(32'h40000208);check("stall counter",value,c[19]);
        // Nominal 217-clock divider, physical TX->RX loopback.
        for(i=0;i<8;i=i+1)begin
            wr(32'h40000100,uart_bytes[i]);rd(32'h40000108);check("UART loopback byte",value,uart_bytes[i]);
        end
        for(i=0;i<17;i=i+1)wr(32'h40000100,uart_bytes[i]);
        repeat(2500)@(negedge clk);
        rd(32'h40000104);check("FIFO overflow sticky",(value>>2)&1,c[1]);
        for(i=0;i<16;i=i+1)begin rd(32'h40000108);check("FIFO ordering",value,uart_bytes[i]);end
        wr(32'h4000010c,3);rd(32'h40000104);check("UART clear/recovery",value,c[1]);
        bad_serial_frame;rd(32'h40000104);check("framing error latched",(value>>3)&1,c[1]);
        wr(32'h4000010c,3);wr(32'h40000100,uart_bytes[3]);rd(32'h40000108);check("UART recovery byte",value,uart_bytes[3]);
        // Reset during accelerator activity and UART transmission, then recover.
        wr(32'h40000100,uart_bytes[1]);
        wr(32'h40000000,6);wr(32'h40000000,1);
        wait(dut.tap_valid);
        rst_n=0;repeat(4)@(negedge clk);rst_n=1;
        check("reset aborts frame",dut.acc_busy,c[0]);
        rd(32'h40000004);check("reset clears sticky flags",value,c[0]);
        rd(32'h40000010);check("reset restores threshold",value,c[8]);
        wr(32'h4000010c,3);wr(32'h40000100,uart_bytes[2]);rd(32'h40000108);
        check("UART recovery after reset",value,uart_bytes[2]);
        finish_checks;
    end
    initial begin #30000000;check("fabric timeout",0,check_constants[1]);finish_checks;end
endmodule
```

## sim/tb_filter.v

```verilog
// [INTEGRATION CHANGE] New golden-only datapath tests | recheck all arithmetic after connection | original: no common integration bench
`timescale 1ns/1ps
module tb_filter;
    `include "check.vh"
    `include "vector_counts.vh"
    reg clk=0;always #20 clk=~clk;
    reg rst_n=0;
    reg [1:0] cfg_mode=0;
    reg [4:0] cfg_shift=0;
    reg [15:0] cfg_threshold=0;
    reg [71:0] cfg_coeff=0;
    reg tap_valid=0,tap_last=0;
    reg [3:0] tap_index=0;
    reg [7:0] tap_pixel=0;
    wire res_valid;
    wire [7:0] res_pixel;
    wire signed [31:0] res_sum_x,res_sum_y;
    reg signed [31:0] sum_x=0,sum_y=0;
    wire [7:0] post_pixel;
    reg [31:0] vectors [0:DATAPATH_COUNT*DATAPATH_FIELDS-1];
    reg [31:0] post [0:POSTPROC_COUNT*POSTPROC_FIELDS-1];
    integer i,k,g;
    filter_datapath dut(.clk(clk),.rst_n(rst_n),.cfg_mode(cfg_mode),.cfg_shift(cfg_shift),
        .cfg_threshold(cfg_threshold),.cfg_coeff(cfg_coeff),.tap_valid(tap_valid),
        .tap_index(tap_index),.tap_pixel(tap_pixel),.tap_last(tap_last),.res_valid(res_valid),
        .res_pixel(res_pixel),.res_sum_x(res_sum_x),.res_sum_y(res_sum_y));
    filter_postproc unit_post(.cfg_mode(cfg_mode),.cfg_shift(cfg_shift),.cfg_threshold(cfg_threshold),
        .sum_x(sum_x),.sum_y(sum_y),.pixel_out(post_pixel));
    initial begin
        if($test$plusargs("VCD"))begin $dumpfile("tb_filter.vcd");$dumpvars(0,tb_filter);end
        $readmemh("sim/golden/datapath.mem",vectors);
        $readmemh("sim/golden/postproc.mem",post);
        repeat(4)@(negedge clk);rst_n=1;
        for(i=0;i<POSTPROC_COUNT;i=i+1)begin
            cfg_mode=post[i*6];cfg_shift=post[i*6+1];cfg_threshold=post[i*6+2];
            sum_x=post[i*6+3];sum_y=post[i*6+4];#1;
            $sformat(check_name,"post-processing vector %0d",i);check(check_name,post_pixel,post[i*6+5]);
        end
        @(negedge clk);
        for(i=0;i<DATAPATH_COUNT;i=i+1)begin
            cfg_mode=vectors[i*25];cfg_shift=vectors[i*25+1];cfg_threshold=vectors[i*25+2];
            for(k=0;k<9;k=k+1)cfg_coeff[k*8+:8]=vectors[i*25+3+k];
            for(k=0;k<9;k=k+1)begin
                tap_valid=1;tap_index=k;tap_pixel=vectors[i*25+12+k];tap_last=(k==8);
                @(negedge clk);
                tap_valid=0;tap_last=0;
                if(k!=8)begin
                    for(g=0;g<((i+k)%3);g=g+1)@(negedge clk);
                end
            end
            check("result not early",res_valid,check_constants[0]);
            @(negedge clk);
            check("result valid at specified latency",res_valid,check_constants[1]);
            $sformat(check_name,"filter output %0d",i);check(check_name,res_pixel,vectors[i*25+21]);
            check("signed MAC X",{32'd0,res_sum_x},vectors[i*25+22]);
            check("signed MAC Y",{32'd0,res_sum_y},vectors[i*25+23]);
            @(negedge clk);check("result valid is one pulse",res_valid,check_constants[0]);
        end
        finish_checks;
    end
    initial begin #20000000;check("filter timeout",0,check_constants[1]);finish_checks;end
endmodule
```

## sim/tb_muldiv.v

```verilog
// [INTEGRATION CHANGE] New readmemh regression | reuse Santhosh's independent expected arithmetic | original: no integrated regression
`timescale 1ns/1ps
module tb_muldiv;
    `include "check.vh"
    `include "vector_counts.vh"
    reg clk = 0;
    always #20 clk = ~clk;
    reg rst_n = 0, start = 0, kill = 0;
    reg [2:0] op = 0;
    reg [31:0] operand_a = 0, operand_b = 0;
    wire busy, done;
    wire [31:0] result;
    reg [31:0] vectors [0:MULDIV_COUNT*4-1];
    integer i, elapsed;
    cpu_muldiv dut (.clk(clk),.rst_n(rst_n),.start(start),.kill(kill),.op(op),
        .operand_a(operand_a),.operand_b(operand_b),.busy(busy),.done(done),.result(result));
    initial begin
        if ($test$plusargs("VCD")) begin $dumpfile("tb_muldiv.vcd"); $dumpvars(0,tb_muldiv); end
        $readmemh("sim/golden/muldiv.mem",vectors);
        repeat(4) @(negedge clk);
        rst_n = 1;
        for(i=0;i<MULDIV_COUNT;i=i+1) begin
            op=vectors[i*4]; operand_a=vectors[i*4+1];operand_b=vectors[i*4+2];start=1;
            @(negedge clk);start=0;elapsed=0;
            while(!done && elapsed<50) begin @(negedge clk);elapsed=elapsed+1;end
            $sformat(check_name,"M operation %0d vector %0d",op,i);
            if(!done)begin check(check_name,0,check_constants[1]);finish_checks;end
            check(check_name,result,vectors[i*4+3]);
            @(negedge clk);
        end
        // Cancel a non-special divide, then ensure no stale completion.
        op=4;operand_a=32'h76543210;operand_b=7;start=1;
        @(negedge clk);start=0;repeat(5)@(negedge clk);kill=1;
        @(negedge clk);kill=0;
        repeat(40)begin @(negedge clk);check("killed divide has no done",done,check_constants[0]);end
        check("kill returns idle",busy,check_constants[0]);
        finish_checks;
    end
    initial begin #20000000;check("M regression timeout",0,check_constants[1]);finish_checks;end
endmodule
```

## sim/tb_neighbors.v

```verilog
// [INTEGRATION CHANGE] New exhaustive address test | reuse every-coordinate expected data via readmemh | original: separate text-scanned test
`timescale 1ns/1ps
module tb_neighbors;
    `include "check.vh"
    reg [5:0] row=0,col=0;
    reg [3:0] tap=0;
    wire is_border;
    wire [11:0] addr;
    reg [31:0] vectors[0:4096*9*5-1];
    integer i;
    neighbor_addr dut(.row(row),.col(col),.tap(tap),.is_border(is_border),.addr(addr));
    initial begin
        if($test$plusargs("VCD"))begin $dumpfile("tb_neighbors.vcd");$dumpvars(0,tb_neighbors);end
        $readmemh("sim/golden/neighbors.mem",vectors);
        for(i=0;i<4096*9;i=i+1)begin
            row=vectors[i*5];col=vectors[i*5+1];tap=vectors[i*5+2];#1;
            $sformat(check_name,"neighbor address case %0d",i);check(check_name,addr,vectors[i*5+3]);
            check("border flag",is_border,vectors[i*5+4]);
        end
        finish_checks;
    end
endmodule
```

## sim/tb_soc_fault.v

```verilog
// [INTEGRATION CHANGE] New integrated boundary-fault checks | verify actual CPU/ROM/32 KiB fabric fault behavior | original: standalone CPU model used a different data RAM size
`timescale 1ns/1ps
module tb_soc_fault;
    `include "check.vh"
    reg clk=0;always #20 clk=~clk;
    reg rst_n=0;
    wire uart_tx;
    wire [13:0] soc_led;
    reg [8*20-1:0] case_name;
    reg [8*100-1:0] filename;
    reg [31:0] expected[0:3];
    integer status,elapsed=0,retired=0;
    g18_soc #(.IMEM_FILE(""),.DMEM_FILE(""),.IMAGE_FILE("")) dut(
        .clk(clk),.rst_n(rst_n),.uart_rx(1'b1),.uart_tx(uart_tx),.soc_led(soc_led));
    always @(posedge clk)if(rst_n && dut.cpu_retire)retired=retired+1;
    initial begin
        if($test$plusargs("VCD"))begin $dumpfile("tb_soc_fault.vcd");$dumpvars(0,tb_soc_fault);end
        case_name="fetch";status=$value$plusargs("CASE=%s",case_name);
        $sformat(filename,"sim/golden/soc_%0s_end.mem",case_name);$readmemh(filename,expected);
        #1;$sformat(filename,"sim/golden/soc_%0s.mem",case_name);$readmemh(filename,dut.instruction_memory.memory,0,2);
        repeat(4)@(negedge clk);rst_n=1;
        while(!dut.cpu_halted && elapsed<200)begin @(negedge clk);elapsed=elapsed+1;end
        repeat(10)@(negedge clk);
        check("integrated CPU halts on invalid memory",dut.cpu_halted,check_constants[1]);
        check("integrated fault code",dut.cpu_fault_code,expected[0]);
        check("integrated precise fault PC",dut.cpu_fault_pc,expected[1]);
        check("older instructions retire",retired,expected[2]);
        check("fault does not mark firmware ready",soc_led[2],expected[3]);
        finish_checks;
    end
endmodule
```

## sim/tb_system.v

```verilog
// [INTEGRATION CHANGE] New complete C-on-CPU end-to-end test | exercise actual pipeline, bus, BRAM, filters and UART protocol | original: no integrated execution test
`timescale 1ns/1ps
module tb_system;
    `include "check.vh"
    reg clk=0;always #20 clk=~clk;
    reg rst_n=0,uart_rx=1;
    wire uart_tx;
    wire [13:0] soc_led;
    reg [31:0] c[0:21],boot[0:3],ping[0:3],startup[0:5],startup_bytes[0:23];
    reg [31:0] test_tag[0:3],run_tag[0:3],upload_tag[0:3],coeff_tag[0:3];
    reg [31:0] error_tag[0:3],error_unknown[0:3],error_config[0:3];
    reg [31:0] source[0:4095],coeff[0:8],frame_cycles[0:0];
    reg [31:0] stored_g[0:4095],stored_s[0:4095],stored_e[0:4095];
    reg [31:0] noise_custom[0:4095];
    reg [7:0] received;
    reg [31:0] word_value,frame_golden;
    reg [31:0] result_words[0:6];
    integer i,j,k,frame_writes=0,frame_count=0,active_mode=0;
    integer clocks=0;
    g18_soc dut(.clk(clk),.rst_n(rst_n),.uart_rx(uart_rx),.uart_tx(uart_tx),.soc_led(soc_led));
    task send_byte;
        input [7:0] data;
        integer bit_index;
        begin
            @(negedge clk);uart_rx=0;repeat(217)@(negedge clk);
            for(bit_index=0;bit_index<8;bit_index=bit_index+1)begin
                uart_rx=data[bit_index];repeat(217)@(negedge clk);
            end
            uart_rx=1;repeat(217)@(negedge clk);
        end
    endtask
    task receive_byte;
        output [7:0] data;
        integer bit_index,elapsed;
        begin
            elapsed=0;
            while(uart_tx!==1'b0 && elapsed<30000000)begin @(negedge clk);elapsed=elapsed+1;end
            if(elapsed==30000000)begin check("serial response timeout",0,check_constants[1]);finish_checks;end
            repeat(108)@(negedge clk);
            check("UART response start bit",uart_tx,c[0]);
            for(bit_index=0;bit_index<8;bit_index=bit_index+1)begin
                repeat(217)@(negedge clk);data[bit_index]=uart_tx;
            end
            repeat(217)@(negedge clk);check("UART response stop bit",uart_tx,c[1]);
            repeat(109)@(negedge clk);
        end
    endtask
    always @(posedge clk)begin
        if(rst_n)begin
            clocks=clocks+1;
            if(dut.cpu_halted)begin
                $display("CPU fault=%0d PC=%h instruction=%h",dut.cpu_fault_code,dut.cpu_fault_pc,dut.cpu.e_instr);
                check("CPU remains running",dut.cpu_halted,c[0]);finish_checks;
            end
            if(dut.fabric.acc_start)begin frame_writes=0;active_mode=dut.fabric.cfg_mode;end
            if(dut.fabric.out_px_en && dut.fabric.out_px_we)begin
                case(active_mode)
                    0:frame_golden=stored_g[frame_writes];
                    1:frame_golden=stored_s[frame_writes];
                    2:frame_golden=stored_e[frame_writes];
                    default:frame_golden=noise_custom[frame_writes];
                endcase
                $sformat(check_name,"C-started frame %0d pixel %0d",frame_count,frame_writes);
                check(check_name,dut.fabric.out_px_wdata,frame_golden);
                frame_writes=frame_writes+1;
            end
            if(dut.fabric.acc_done)begin
                check("C-started full-frame write count",frame_writes,c[17]);
                frame_count=frame_count+1;
            end
        end
    end
    initial begin
        if($test$plusargs("VCD"))begin $dumpfile("tb_system.vcd");$dumpvars(0,tb_system);end
        $readmemh("sim/golden/controls.mem",c);
        $readmemh("sim/golden/boot.mem",boot);$readmemh("sim/golden/ping.mem",ping);
        $readmemh("sim/golden/startup.mem",startup);$readmemh("sim/golden/startup_bytes.mem",startup_bytes);
        $readmemh("sim/golden/tag_tests.mem",test_tag);$readmemh("sim/golden/tag_result.mem",run_tag);
        $readmemh("sim/golden/tag_upload.mem",upload_tag);$readmemh("sim/golden/tag_coeff.mem",coeff_tag);
        $readmemh("sim/golden/tag_error.mem",error_tag);$readmemh("sim/golden/error_unknown.mem",error_unknown);
        $readmemh("sim/golden/error_config.mem",error_config);
        $readmemh("sim/golden/stored_gauss_out.mem",stored_g);
        $readmemh("sim/golden/stored_sharp_out.mem",stored_s);
        $readmemh("sim/golden/stored_sobel_out.mem",stored_e);
        $readmemh("sim/golden/noise_in.mem",source);
        $readmemh("sim/golden/noise_custom_out.mem",noise_custom);
        $readmemh("sim/golden/custom_coefficients.mem",coeff);
        $readmemh("sim/golden/frame_cycles.mem",frame_cycles);
        repeat(5)@(negedge clk);rst_n=1;
        for(i=0;i<4;i=i+1)begin receive_byte(received);check("boot banner",received,boot[i]);end
        $display("MEASURE: boot completed after %0d system clocks at 25 MHz",clocks);
        check("firmware ready LED",soc_led[2],c[1]);check("three startup frames completed",frame_count,c[3]);
        for(i=0;i<6;i=i+1)check("startup scratch result",dut.fabric.scratch.words[i+1],startup[i]);
        for(i=0;i<4096;i=i+1)begin
            check("startup C Sobel image",(dut.fabric.software_image.memory[i/4]>>((i%4)*8))&255,stored_e[i]);
            check("startup hardware Sobel image",(dut.fabric.output_image.memory[i/4]>>((i%4)*8))&255,stored_e[i]);
        end
        send_byte("P");for(i=0;i<4;i=i+1)begin receive_byte(received);check("ping reply",received,ping[i]);end
        send_byte("T");for(i=0;i<4;i=i+1)begin receive_byte(received);check("TST1 tag",received,test_tag[i]);end
        for(i=0;i<24;i=i+1)begin receive_byte(received);check("C workload and M results",received,startup_bytes[i]);end
        send_byte("?");for(i=0;i<4;i=i+1)begin receive_byte(received);check("unknown command tag",received,error_tag[i]);end
        for(i=0;i<4;i=i+1)begin receive_byte(received);check("unknown command code",received,error_unknown[i]);end
        send_byte("R");send_byte(4);send_byte(0);send_byte(0);send_byte(0);
        for(i=0;i<4;i=i+1)begin receive_byte(received);check("invalid config tag",received,error_tag[i]);end
        for(i=0;i<4;i=i+1)begin receive_byte(received);check("invalid config code",received,error_config[i]);end
        // Upload a different supplied input through actual UART and C stores.
        send_byte("U");for(i=0;i<4096;i=i+1)send_byte(source[i]);
        for(i=0;i<4;i=i+1)begin receive_byte(received);check("upload acknowledgement",received,upload_tag[i]);end
        for(i=0;i<4096;i=i+1)check("uploaded image BRAM byte",(dut.fabric.input_image.memory[i/4]>>((i%4)*8))&255,source[i]);
        send_byte("F");for(i=0;i<9;i=i+1)send_byte(coeff[i]);
        for(i=0;i<4;i=i+1)begin receive_byte(received);check("signed kernel acknowledgement",received,coeff_tag[i]);end
        send_byte("R");send_byte(3);send_byte(3);send_byte(128);send_byte(0);
        for(i=0;i<4;i=i+1)begin receive_byte(received);check("result header tag",received,run_tag[i]);end
        for(i=0;i<7;i=i+1)begin
            word_value=0;
            for(j=0;j<4;j=j+1)begin receive_byte(received);word_value=word_value|({24'd0,received}<<(8*j));end
            result_words[i]=word_value;
            case(i)
                0:check("result mode",word_value,c[3]);
                1:check("result threshold",word_value,c[8]);
                2:check("result shift",word_value,c[3]);
                3:check("software cycle measurement nonzero",word_value!=0,c[1]);
                4:check("accelerator exact frame cycles",word_value,frame_cycles[0]);
                5:check("path cycle measurement nonzero",word_value!=0,c[1]);
                6:check("software/hardware mismatch count",word_value,c[0]);
            endcase
        end
        $display("MEASURE: custom software=%0d cycles, accelerator=%0d cycles, accelerator path=%0d cycles, mismatches=%0d", result_words[3],result_words[4],result_words[5],result_words[6]);
        for(k=0;k<2;k=k+1)begin
            for(i=0;i<4096;i=i+1)begin
                receive_byte(received);$sformat(check_name,"download image %0d pixel %0d",k,i);
                check(check_name,received,noise_custom[i]);
            end
        end
        check("four real CPU-started frames",frame_count,c[4]);
        check("no receive overflow",soc_led[3],c[0]);
        finish_checks;
    end
    initial begin #5000000000;check("system global timeout",0,check_constants[1]);finish_checks;end
endmodule
```

## sim/check.vh

```verilog
// [INTEGRATION CHANGE] New common checker | one consistent self-checking report format | original: no common checker
reg [31:0] check_constants [0:21];
initial $readmemh("sim/golden/controls.mem",check_constants);
integer passed = 0;
integer failed = 0;
reg [8*160-1:0] check_name;
task check;
    input [8*160-1:0] name;
    input [31:0] actual;
    input [31:0] expected;
    begin
        if ((^actual !== 1'bx) && (^expected !== 1'bx) && (actual === expected)) begin
            passed = passed + 1;
            $display("PASS: %0s", name);
        end else begin
            failed = failed + 1;
            $display("FAIL: %0s (got %h, expected %h)", name, actual, expected);
        end
    end
endtask
task finish_checks;
    begin
        $display("Total tests: %0d, Passed: %0d, Failed: %0d", passed+failed, passed, failed);
        $finish;
    end
endtask
```

## sim/vector_counts.vh

```verilog
// [INTEGRATION CHANGE] Vector lengths | define supplied readmemh dataset sizes | original: no integrated length header
localparam integer MULDIV_COUNT = 4768;
localparam integer DATAPATH_COUNT = 4623;
localparam integer POSTPROC_COUNT = 14636;
localparam integer DATAPATH_FIELDS = 25;
localparam integer POSTPROC_FIELDS = 6;
```

## scripts/audit_sources.py

```python
#!/usr/bin/env python3
# [INTEGRATION CHANGE] New integration build/verification tooling | reproduce this combined project | original: no corresponding integrated script
"""Static source/pin/clock audit. This is explicitly NOT a timing analysis."""
from pathlib import Path
import hashlib,json,re
R=Path(__file__).resolve().parents[1]
manifest=json.loads((R/'docs/original_sources.json').read_text())
changed=[];unchanged=[]
for path,entry in manifest.items():
    p=R/path
    if hashlib.sha256(p.read_bytes()).hexdigest()==entry['sha256']:unchanged.append(path)
    else:changed.append(path)
if changed!=['rtl/Nachekketh/board/nexys_a7_top.v']:raise SystemExit('Unexpected owned RTL changes: '+str(changed))
for p in [*(R/'rtl').rglob('*'),*(R/'sim').rglob('*')]:
    if p.suffix in ['.sv','.svh']:raise SystemExit('SystemVerilog file found: '+str(p))
    if p.suffix not in ['.v','.vh']:continue
    s=p.read_text();s=re.sub(r'/\*.*?\*/|//[^\n]*|"(?:\\.|[^"\\])*"','',s,flags=re.S)
    if re.search(r'\b(logic|always_ff|always_comb|always_latch|interface|endinterface|package|endpackage|typedef|enum|class|endclass|int|bit|string)\b',s):
        raise SystemExit('Forbidden SystemVerilog token in '+str(p))
for p in (R/'sim/golden').glob('*.mem'):
    if not all(re.fullmatch('[0-9a-fA-F]{1,8}',x) for x in p.read_text().splitlines()):raise SystemExit('Bad golden format: '+str(p))
board=(R/'rtl/Nachekketh/board/nexys_a7_top.v').read_text()
for fragment in ['CLKIN1_PERIOD    (10.0)','CLKFBOUT_MULT_F  (10.0)','CLKOUT0_DIVIDE_F (40.0)']:
    if fragment not in board:raise SystemExit('Unexpected board clock setup')
xdc=(R/'constraints/nexys_a7_100t.xdc').read_text()
for pin,port in [('E3','CLK100MHZ'),('C12','CPU_RESETN'),('C4','UART_TXD_IN'),('D4','UART_RXD_OUT')]:
    if not re.search('PACKAGE_PIN '+pin+r'\s+IOSTANDARD LVCMOS33.*get_ports \{ '+port+r' \}',xdc):raise SystemExit('Pin mismatch: '+port)
report={'unchanged_owned_rtl':unchanged,'changed_owned_rtl':changed,
        'oscillator_hz':100000000,'system_clock_hz':25000000,'uart_divider':217,
        'actual_baud':25000000/217,'baud_error_percent':(25000000/217/115200-1)*100,
        'STA_status':'NOT RUN: Vivado is unavailable. Static consistency only.'}
(R/'reports/source_clock_audit.json').write_text(json.dumps(report,indent=2))
print(f'PASS: source/clock audit ({len(unchanged)} owned RTL files byte-identical; board parameters only; Verilog-2005; 100 MHz -> 25 MHz; UART 217 clocks/bit)')
print('NOT RUN: placement/routing/static timing analysis/physical FPGA observation')
```

## scripts/build_firmware.py

```python
#!/usr/bin/env python3
# [INTEGRATION CHANGE] New integration build/verification tooling | reproduce this combined project | original: no corresponding integrated script
"""Compile the unchanged C firmware and serialize ELF32 load segments to memory.
GCC is preferred; --zig permits the actual alternative compiler used here.
"""
from pathlib import Path
import argparse, hashlib, json, os, shutil, struct, subprocess, sys
R = Path(__file__).resolve().parents[1]
p = argparse.ArgumentParser()
p.add_argument('--zig', action='store_true')
a = p.parse_args()
os.chdir(R)
sources = ['firmware/start.S'] + ['firmware/src/'+n+'.c' for n in
    ['main','startup','protocol','measure','accel_driver','workloads','uart','m_check']]
flags = ['-mabi=ilp32','-O2','-ffreestanding','-fno-builtin','-nostdlib',
         '-msmall-data-limit=0','-mno-relax','-std=c11','-Wall','-Wextra','-Werror',
         '-Ifirmware/include','-Icontracts']
if a.zig:
    command = [sys.executable,'-m','ziglang','cc','-target','riscv32-freestanding-none',
               '-mcpu=generic_rv32+m',*flags,'-Wl,-T,firmware/link.ld',*sources,
               '-o','firmware/firmware.elf']
else:
    compiler = os.environ.get('RISCV_GCC') or shutil.which('riscv64-unknown-elf-gcc') or shutil.which('riscv32-unknown-elf-gcc')
    if not compiler: raise SystemExit('ERROR: RISC-V GCC missing. Install it or explicitly use --zig. No fake output generated.')
    command = [compiler,'-march=rv32im',*flags,'-fno-tree-loop-distribute-patterns',
               '-nostartfiles','-Tfirmware/link.ld',*sources,'-o','firmware/firmware.elf']
result = subprocess.run(command, text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
(R/'reports/firmware_build.log').write_text('COMMAND: '+ ' '.join(command)+'\n'+result.stdout)
print(result.stdout,end='')
if result.returncode:raise SystemExit(result.returncode)
b = (R/'firmware/firmware.elf').read_bytes()
assert b[:6] == b'\x7fELF\x01\x01', 'Expected ELF32 little-endian'
h = struct.unpack_from('<HHIIIIIHHHHHH',b,16)
assert h[1] == 243 and h[3] == 0
imem=bytearray(32768);dmem=bytearray(32768);text_end=0
for i in range(h[9]):
    typ,off,va,pa,fs,ms,fl,al=struct.unpack_from('<IIIIIIII',b,h[4]+i*h[8])
    if typ!=1:continue
    if va<32768:
        assert va+ms<=32768
        imem[va:va+fs]=b[off:off+fs];text_end=max(text_end,va+fs)
    else:
        assert 0x10000<=va and va+ms<=0x18000
        dmem[va-0x10000:va-0x10000+fs]=b[off:off+fs]
words=[int.from_bytes(imem[i:i+4],'little') for i in range(0,text_end,4)]
assert all(w&3==3 for w in words),'Non-RV32 32-bit instruction found'
mops={((w>>12)&7) for w in words if (w&0x7f)==0x33 and w>>25==1}
assert mops==set(range(8)),mops
for name,data in [('imem',imem),('dmem',dmem)]:
    (R/'firmware'/f'{name}.mem').write_text(''.join(f'{int.from_bytes(data[i:i+4],"little"):08x}\n' for i in range(0,len(data),4)))
(R/'reports/firmware_provenance.json').write_text(json.dumps({'command':command,'compiler':'Zig 0.13.0 Clang' if a.zig else command[0],
    'elf_sha256':hashlib.sha256(b).hexdigest(),'text_bytes':text_end,'m_operations':sorted(mops),'entry':h[3]},indent=2))
print(f'PASS: firmware build, {text_end} text bytes, RV32IM, eight M encodings, ELF32 entry zero')
```

## scripts/build_fpga.tcl

```tcl
# [INTEGRATION CHANGE] New integration build/verification tooling | reproduce this combined project | original: no corresponding integrated script
# Run only after regression success. This script checks actual routed timing.
source [file join [file dirname [info script]] project.tcl]
file mkdir [file join $root reports vivado]
# Stage relative readmemh paths in the actual synthesis working directory.
# Vivado does not reliably permit overrides of string parameters via -generic.
set synth_dir [get_property DIRECTORY [get_runs synth_1]]
file mkdir [file join $synth_dir firmware]
foreach name {imem.mem dmem.mem stored_image.mem} {
    if {![file exists [file join $root firmware $name]]} {error "Missing firmware/$name"}
    file copy -force [file join $root firmware $name] [file join $synth_dir firmware $name]
}
launch_runs synth_1 -jobs 2
wait_on_run synth_1
if {![string match "*Complete*" [get_property STATUS [get_runs synth_1]]]} {error "Synthesis failed"}
open_run synth_1
report_utilization -hierarchical -file [file join $root reports vivado synthesis_utilization.rpt]
report_clock_interaction -file [file join $root reports vivado clock_interaction.rpt]
close_design
launch_runs impl_1 -to_step route_design -jobs 2
wait_on_run impl_1
if {![string match "*Complete*" [get_property STATUS [get_runs impl_1]]]} {error "Implementation failed"}
open_run impl_1
report_timing_summary -report_unconstrained -file [file join $root reports vivado routed_timing.rpt]
report_utilization -hierarchical -file [file join $root reports vivado routed_utilization.rpt]
report_drc -file [file join $root reports vivado drc.rpt]
report_clock_networks -file [file join $root reports vivado clock_networks.rpt]
report_cdc -file [file join $root reports vivado cdc.rpt]
check_timing -verbose -file [file join $root reports vivado check_timing.rpt]
report_pulse_width -all_violators -file [file join $root reports vivado pulse_width.rpt]
foreach type {max min} {
    set paths [get_timing_paths -delay_type $type -max_paths 1]
    if {[llength $paths] == 0} {error "No $type timing paths; inspect clocks and constraints"}
    if {[get_property SLACK [lindex $paths 0]] < 0} {error "Routed $type timing violation; bitstream stopped"}
}
set fp [open [file join $root reports vivado routed_timing.rpt] r]
set timing_text [read $fp]
close $fp
if {![string match "*All user specified timing constraints are met*" $timing_text]} {
    error "Timing report does not confirm all specified timing checks. Inspect report."
}
foreach check_name {no_clock unconstrained_internal_endpoints loops latch_loops} {
    set expression [format {checking %s \(([1-9][0-9]*)\)} $check_name]
    if {[regexp $expression $timing_text]} {
        error "Unconstrained/invalid functional timing category $check_name. Inspect report."
    }
}
set errors [get_drc_violations -quiet -filter {SEVERITY == Error}]
if {[llength $errors] > 0} {error "DRC errors; inspect reports/vivado/drc.rpt"}
close_design
launch_runs impl_1 -to_step write_bitstream -jobs 2
wait_on_run impl_1
set bit_file [file join [get_property DIRECTORY [get_runs impl_1]] top.bit]
if {![file exists $bit_file]} {error "Bitstream was not generated"}
puts "BITSTREAM READY: $bit_file"
puts "Review CDC/check_timing reports and confirm no unconstrained functional path before programming."
```

## scripts/prepare_golden.py

```python
#!/usr/bin/env python3
# [INTEGRATION CHANGE] New integration build/verification tooling | reproduce this combined project | original: no corresponding integrated script
"""Formatting adapter for supplied independent golden data, never RTL outputs.
Run once during assembly with ../originals available. Delivered golden files do
not need regeneration to test. New frame goldens use direct 2D convolution.
"""
from pathlib import Path
import json, shutil
R=Path(__file__).resolve().parents[1];O=R.parent/'originals';G=R/'sim/golden'
def write(name,values):
    (G/name).write_text(''.join(f'{int(v)&0xffffffff:08x}\n' for v in values))
def original(person,package):return O/person/package
S=original('Santhosh','Santhosh_CPU');A=original('Abhishek','Abhishek_Filter_Datapath')
F=original('Srinivas','Srinivas_MMIO_Firmware')
counts={}
for dest,src in [('muldiv',S/'sim/vectors/muldiv_vectors.txt'),('datapath',A/'sim/vectors/datapath_vectors.txt'),('postproc',A/'sim/vectors/postproc_vectors.txt')]:
    rows=[l.split() for l in src.read_text().splitlines() if l.strip() and not l.startswith('#')]
    if dest=='muldiv':vals=[int(v,10 if i==0 else 16) for row in rows for i,v in enumerate(row)]
    else:vals=[int(v) for row in rows for v in row]
    write(dest+'.mem',vals);counts[dest]=len(rows);counts[dest+'_fields']=len(rows[0])
# Preserve provided decimal pixel values exactly, formatting them as hex for readmemh.
for f in (F/'firmware/tests/data').glob('*.txt'):
    if f.name in ['cases.txt','scalars.txt']:continue
    tokens=f.read_text().split()
    assert len(tokens)==4096 and all(0<=int(t)<=255 for t in tokens)
    write(f.stem+'.mem',[int(t) for t in tokens])
image=[int(x,16) for x in (G/'stored_in.mem').read_text().split()]
(R/'firmware/stored_image.mem').write_text(''.join(f'{sum(image[i+j]<<(8*j) for j in range(4)):08x}\n' for i in range(0,4096,4)))
# Reuse CPU architectural reference output; convert row fields to one word/line.
programs=[]
for f in sorted((S/'sim/programs').glob('*_end.txt')):
    n=f.stem[:-4];programs.append(n)
    shutil.copy2(S/'sim/programs'/f'{n}.hex',G/f'cpu_{n}.mem')
    row=f.read_text().split();end=[int(row[0]),int(row[1],16),int(row[2])]
    write(f'cpu_{n}_end.mem',end)
    trace=[]
    for l in (S/'sim/programs'/f'{n}_trace.txt').read_text().splitlines():
        t=l.split();trace.extend([int(t[0],16),int(t[1],16),int(t[2]),int(t[3]),int(t[4],16)])
    write(f'cpu_{n}_trace.mem',trace)
    mem=[0]*16384
    for l in (S/'sim/programs'/f'{n}_mem.txt').read_text().splitlines():
        t=l.split();mem[int(t[0])]=int(t[1],16)
    write(f'cpu_{n}_data.mem',mem)
counts['programs']=programs
write('addresses.mem',range(4096))
write('coefficients.mem',[1,2,1,2,4,2,1,2,1])
write('uart.mem',[0,255,0x55,0xaa,1,0x80,0x18,0x7e]+list(range(16)))
# Static register/memory/control expected values used by the bus-master checks.
write('controls.mem',[0,1,2,3,4,5,6,64,128,255,0xffffffff,0xffffff80,0x11223344,0x11bb33dd,0x12345678,0xa5a5a5a5,102,4096,16,17,8,217])
write('boot.mem',[ord(c) for c in 'OK18'])
write('ping.mem',[ord(c) for c in 'P18!'])
write('startup.mem',[(-132)&0xffffffff,sum(image)//4096,0,0,0,0])
write('startup_bytes.mem',[x for w in [(-132)&0xffffffff,sum(image)//4096,0,0,0,0] for x in w.to_bytes(4,'little')])
write('tag_tests.mem',b'TST1');write('tag_result.mem',b'RES1');write('tag_upload.mem',b'UOK!');write('tag_coeff.mem',b'FOK!');write('tag_error.mem',b'ERR1')
# Explicit expected error responses in the firmware protocol.
write('error_unknown.mem',[2,0,0,0]);write('error_config.mem',[1,0,0,0])
# New custom frame: direct independent 2D implementation, including copied border.
k=[-1,2,-1,2,5,2,-1,2,-1];out=image.copy()
for row in range(1,63):
    for col in range(1,63):
        v=sum(image[(row+dr)*64+col+dc]*k[(dr+1)*3+dc+1] for dr in [-1,0,1] for dc in [-1,0,1])
        out[row*64+col]=min(255,max(0,v>>3))
write('stored_custom_out.mem',out);write('custom_coefficients.mem',k)
(R/'sim/cases.json').write_text(json.dumps(counts,indent=2))
(R/'sim/vector_counts.vh').write_text(''.join('localparam integer '+n.upper()+'_COUNT = '+str(counts[n])+';\n' for n in ['muldiv','datapath','postproc'])+ 'localparam integer DATAPATH_FIELDS = '+str(counts['datapath_fields'])+';\n'+ 'localparam integer POSTPROC_FIELDS = '+str(counts['postproc_fields'])+';\n')
print(counts)
```

## scripts/program.tcl

```tcl
# [INTEGRATION CHANGE] New integration build/verification tooling | reproduce this combined project | original: no corresponding integrated script
set root [file normalize [file join [file dirname [info script]] ..]]
set bit_file [file join $root build vivado RV32IM_Image_System.runs impl_1 top.bit]
if {![file exists $bit_file]} {error "First run scripts/build_fpga.tcl successfully"}
open_hw_manager
if {[llength [get_hw_servers -quiet]] == 0} {connect_hw_server}
if {[llength [get_hw_devices -quiet]] == 0} {open_hw_target}
set devices [get_hw_devices -quiet -filter {PART =~ xc7a100t*}]
if {[llength $devices] != 1} {error "Expected one connected xc7a100t"}
set device [lindex $devices 0]
current_hw_device $device
set_property PROGRAM.FILE $bit_file $device
set_property PROBES.FILE {} $device
set_property FULL_PROBES.FILE {} $device
program_hw_devices $device
puts "Programmed. Wait for firmware-ready LD2; then use the laptop utility."
```

## scripts/project.tcl

```tcl
# [INTEGRATION CHANGE] New integration build/verification tooling | reproduce this combined project | original: no corresponding integrated script
# New integration tooling. No simulation model is added to synthesis.
set root [file normalize [file join [file dirname [info script]] ..]]
cd $root
set project_dir [file join $root build vivado]
if {[llength [get_projects -quiet]] > 0} {
    if {[get_property NAME [current_project]] ne "RV32IM_Image_System"} {
        error "Close your current project before running this script."
    }
} elseif {[file exists [file join $project_dir RV32IM_Image_System.xpr]]} {
    open_project [file join $project_dir RV32IM_Image_System.xpr]
} else {
    create_project RV32IM_Image_System $project_dir -part xc7a100tcsg324-1
    set fp [open [file join $root scripts rtl_files.txt] r]
    set sources [split [string trim [read $fp]] "\n"]
    close $fp
    foreach f $sources {add_files -fileset sources_1 -norecurse [file join $root $f]}
    set_property file_type Verilog [get_files -of_objects [get_filesets sources_1]]
    add_files -fileset sources_1 -norecurse [file join $root contracts g18_contract.vh]
    add_files -fileset sources_1 -norecurse [file join $root rtl Santhosh cpu_defs.vh]
    set_property include_dirs [list [file join $root contracts] [file join $root rtl Santhosh]] [get_filesets sources_1]
    add_files -fileset constrs_1 -norecurse [file join $root constraints nexys_a7_100t.xdc]
    set_property top top [get_filesets sources_1]
    set_property target_language Verilog [current_project]
    set_property target_simulator XSim [current_project]
    foreach name {imem.mem dmem.mem stored_image.mem} {
        add_files -fileset sources_1 -norecurse [file join $root firmware $name]
    }
    set_property STEPS.SYNTH_DESIGN.TCL.PRE [file join $root scripts stage_memory.tcl] [get_runs synth_1]
}
update_compile_order -fileset sources_1
puts "PROJECT: [file join $project_dir RV32IM_Image_System.xpr]"
```

## scripts/run_all.py

```python
#!/usr/bin/env python3
# [INTEGRATION CHANGE] New integration build/verification tooling | reproduce this combined project | original: no corresponding integrated script
"""Execute HDL, native C, host, and independent golden reproduction tests."""
from pathlib import Path
import json,re,subprocess,sys
R=Path(__file__).resolve().parents[1]
commands=[('hdl',['scripts/run_tests.py'],'all_tests_actual.log'),
          ('native',['scripts/native_tests.py'],'native_actual.log'),
          ('host',['host/tests/run_host_tests.py'],'host_actual.log'),
          ('golden',['scripts/verify_goldens.py'],'golden_reproduction_actual.log')]
runs=0;good=0;bad=0
for name,arguments,log in commands:
    with (R/'reports'/log).open('w') as out:
        result=subprocess.run([sys.executable,*arguments],cwd=R,stdout=out,stderr=subprocess.STDOUT)
    text=(R/'reports'/log).read_text()
    if name=='hdl':
        m=re.findall(r'Total tests: (\d+), Passed: (\d+), Failed: (\d+)',text)
        if not m:raise SystemExit('FAIL: HDL summary missing; inspect '+log)
        a,b,c=map(int,m[-1]);runs+=a;good+=b;bad+=c
    else:runs+=1;good+=int(result.returncode==0);bad+=int(result.returncode!=0)
    print(('PASS: ' if result.returncode==0 else 'FAIL: ')+name+'; '+log,flush=True)
    if result.returncode:raise SystemExit('Verification failed; inspect reports/'+log)
subprocess.run([sys.executable,'scripts/audit_sources.py'],cwd=R,check=True)
summary=f'Total tests: {runs}, Passed: {good}, Failed: {bad}'
(R/'reports/FINAL_RESULTS.txt').write_text(summary+'\n')
print(summary)
```

## scripts/run_tests.py

```python
#!/usr/bin/env python3
# [INTEGRATION CHANGE] New integration build/verification tooling | reproduce this combined project | original: no corresponding integrated script
"""Execute Verilog-2005 regressions; every error, missing PASS, or timeout fails."""
from pathlib import Path
import argparse,json,os,re,subprocess,sys,time
R=Path(__file__).resolve().parents[1];os.chdir(R)
p=argparse.ArgumentParser();p.add_argument('tests',nargs='*');p.add_argument('--vcd',action='store_true');a=p.parse_args()
# Missing, truncated or malformed input/golden files must fail before simulation.
for line in (R/'scripts/memory_files.tsv').read_text().splitlines():
    name, size = line.split()
    words=(R/name).read_text().split()
    if len(words)!=int(size) or not all(re.fullmatch(r'[0-9a-fA-F]{1,8}',w) for w in words):
        raise SystemExit('Bad memory file: '+name)
counts=json.loads((R/'sim/cases.json').read_text())
rtl=sorted(str(x.relative_to(R)) for x in (R/'rtl').rglob('*.v'))
incs=['-Irtl/Santhosh','-Icontracts','-Isim']
tests=['muldiv','filter','cpu','neighbors','fabric','system','board','soc_fault']
selected=a.tests or tests
if set(selected)-set(tests):raise SystemExit('Unknown test name')
(R/'build').mkdir(exist_ok=True);(R/'reports/executed').mkdir(exist_ok=True)
results=[]
for name in selected:
    command=[sys.executable,'-m','verilator','--binary','--timing','--language','1364-2005',
        '-MAKEFLAGS','CFG_CXXFLAGS_PCH_I=-include','--top-module','tb_'+name,'--Mdir','build/'+name,'-j','2','-Wno-fatal',*incs]
    if a.vcd:command+=['--trace']
    command+=rtl+['sim/tb_'+name+'.v']
    if name=='board':command+=['sim/models/MMCME2_BASE.v','sim/models/BUFG.v']
    out=R/'reports/executed'/('compile_'+name+'.log')
    with out.open('w') as f:build=subprocess.run(command,stdout=f,stderr=subprocess.STDOUT,timeout=300)
    if build.returncode:raise SystemExit('Compilation failed: '+str(out))
    runs=[[]]
    if name=='cpu':runs=[[f'+PROG={n}',f'+WAIT={w}'] for n in counts['programs'] for w in [0,3]]
    if name=='soc_fault':runs=[['+CASE=fetch'],['+CASE=data']]
    for plusargs in runs:
        label=name+('_'+'_'.join(x[1:].replace('=','_') for x in plusargs) if plusargs else '')
        cmd=[str(R/'build'/name/('Vtb_'+name)),*plusargs]+(['+VCD'] if a.vcd else [])
        begin=time.monotonic()
        with (R/'reports/executed'/(label+'.log')).open('w') as f:
            try:result=subprocess.run(cmd,stdout=f,stderr=subprocess.STDOUT,timeout=600)
            except subprocess.TimeoutExpired:raise SystemExit('Timeout: '+label)
        text=(R/'reports/executed'/(label+'.log')).read_text()
        m=re.findall(r'Total tests: (\d+), Passed: (\d+), Failed: (\d+)',text)
        ok=result.returncode==0 and bool(m) and int(m[-1][2])==0 and int(m[-1][0])>0 and 'FAIL:' not in text
        total,passed,failed=map(int,m[-1]) if m else (0,0,1)
        row={'name':label,'passed':ok,'total_checks':total,'passed_checks':passed,'failed_checks':failed,'seconds':round(time.monotonic()-begin,3)}
        results.append(row)
        print(('PASS' if ok else 'FAIL')+': '+label+f' ({passed}/{total} checks)',flush=True)
        (R/'reports/executed/results.json').write_text(json.dumps(results,indent=2))
        if not ok:raise SystemExit('Failure: inspect reports/executed/'+label+'.log')
print('Total tests: %d, Passed: %d, Failed: %d'%(len(results),sum(x['passed'] for x in results),sum(not x['passed'] for x in results)))
print('Individual checks: %d'%sum(x['total_checks'] for x in results))
```

## scripts/run_xsim.tcl

```tcl
# [INTEGRATION CHANGE] New integration build/verification tooling | reproduce this combined project | original: no corresponding integrated script
# Usage in Vivado Tcl Console: source C:/FPGA/RV32IM_Image_System/scripts/run_xsim.tcl
# Optional: set selected_tests {fabric system}; then source this file.
set root [file normalize [file join [file dirname [info script]] ..]]
cd $root
file mkdir reports/xsim
# Validate every expected file before a simulator can accept unknown/zero data.
set fp [open scripts/memory_files.tsv r]
set memory_specs [split [string trim [read $fp]] "\n"]
close $fp
foreach specification $memory_specs {
    lassign [split $specification "\t"] filename count
    if {![file exists $filename]} {error "Missing memory/golden file: $filename"}
    set fp [open $filename r];set content [read $fp];close $fp
    set words [regexp -all -inline {\S+} $content]
    if {[llength $words] != $count} {error "Truncated/incorrect length: $filename"}
    foreach word $words {
        if {![regexp {^[0-9a-fA-F]{1,8}$} $word]} {error "Non-hex memory value in $filename"}
    }
}
proc executable {name} {
    if {$::tcl_platform(platform) eq "windows"} {set name "$name.bat"}
    if {![info exists ::env(XILINX_VIVADO)]} {
        error "XILINX_VIVADO is unset. Run from a Vivado command prompt or set it to your Vivado installation folder."
    }
    set candidate [file join $::env(XILINX_VIVADO) bin $name]
    if {![file exists $candidate]} {error "Vivado executable not found: $candidate"}
    return $candidate
}
proc run_logged {command path} {
    puts "RUN: $command"
    if {[catch {exec {*}$command >$path 2>@1} reason]} {
        error "Command failed: $reason. Inspect $path"
    }
}
set fp [open scripts/rtl_files.txt r]
set sources [split [string trim [read $fp]] "\n"]
close $fp
if {![info exists selected_tests]} {set selected_tests {muldiv filter cpu neighbors fabric system board soc_fault}}
set suite_total 0
set suite_passed 0
set check_total 0
foreach test $selected_tests {
    if {[lsearch -exact {muldiv filter cpu neighbors fabric system board soc_fault} $test] < 0} {error "Unknown test: $test"}
    set bench "tb_$test"
    run_logged [concat [list [executable xvlog] -i contracts -i rtl/Santhosh -i sim] $sources [list "sim/$bench.v"]] "reports/xsim/compile_$test.log"
    # Use actual UNISIM clock primitives for the board bench, never the portable models.
    run_logged [list [executable xelab] $bench -L unisims_ver -debug typical -s "snapshot_$test"] "reports/xsim/elaborate_$test.log"
    set configurations [list [list]]
    if {$test eq "cpu"} {
        set configurations {}
        set programs [glob -tails -directory sim/golden cpu_*_end.mem]
        foreach f [lsort $programs] {
            set name [string range $f 4 end-8]
            foreach wait_cycles {0 3} {
                lappend configurations [list -testplusarg "PROG=$name" -testplusarg "WAIT=$wait_cycles"]
            }
        }
    }
    if {$test eq "soc_fault"} {
        set configurations [list [list -testplusarg CASE=fetch] [list -testplusarg CASE=data]]
    }
    set run_number 0
    foreach options $configurations {
        set logfile "reports/xsim/${test}_${run_number}.log"
        run_logged [concat [list [executable xsim] "snapshot_$test" -tclbatch scripts/xsim_run.tcl -log "reports/xsim/${test}_${run_number}_simulator.log"] $options] $logfile
        set fp [open $logfile r];set text [read $fp];close $fp
        if {![regexp {Total tests: ([0-9]+), Passed: ([0-9]+), Failed: ([0-9]+)} $text all count good bad] || $count == 0 || $bad != 0 || [string first "FAIL:" $text] >= 0} {
            error "FAIL $test run $run_number. Inspect $logfile"
        }
        incr suite_total
        incr suite_passed
        incr check_total $count
        puts "PASS: $test $options ($good/$count checks)"
        incr run_number
    }
}
puts "Total tests: $suite_total, Passed: $suite_passed, Failed: [expr {$suite_total-$suite_passed}]"
puts "Individual checks: $check_total"
```

## scripts/stage_memory.tcl

```tcl
# [INTEGRATION CHANGE] New integration build/verification tooling | reproduce this combined project | original: no corresponding integrated script
# Synthesis pre-hook: executed in the actual synth process working directory.
set init_root [file normalize [file join [file dirname [info script]] ..]]
file mkdir firmware
foreach name {imem.mem dmem.mem stored_image.mem} {
    file copy -force [file join $init_root firmware $name] [file join [pwd] firmware $name]
}
puts "Staged real instruction/data/image initialization in [pwd]/firmware"
```

## scripts/verify_goldens.py

```python
#!/usr/bin/env python3
# [INTEGRATION CHANGE] New integration build/verification tooling | reproduce this combined project | original: no corresponding integrated script
"""Recompute supplied golden data with the included independent ISA/math models.
Never reads simulation output. Cases file describes INPUT configurations only.
"""
from pathlib import Path
import json,sys
R=Path(__file__).resolve().parents[1];sys.path.insert(0,str(R/'reference'))
from rv32im_iss import Machine,rv32m
from filter_oracle import window_result,postprocess,filter_frame
G=R/'sim/golden'
def words(name):return [int(x,16) for x in (G/name).read_text().split()]
def signed(x):return x-(1<<32) if x&(1<<31) else x
def require(ok,what):
    if not ok:raise SystemExit('FAIL golden reproduction: '+what)
checks=0
v=words('muldiv.mem')
for i in range(0,len(v),4):require(rv32m(*v[i:i+3])==v[i+3],f'M vector {i//4}')
checks+=len(v)//4
v=words('datapath.mem')
for i in range(0,len(v),25):
    out=window_result(*v[i:i+3],[signed(x) for x in v[i+3:i+12]],v[i+12:i+21])
    require(tuple(x&0xffffffff for x in out)==tuple(v[i+21:i+24]),f'datapath {i//25}')
checks+=len(v)//25
v=words('postproc.mem')
for i in range(0,len(v),6):require(postprocess(*v[i:i+3],signed(v[i+3]),signed(v[i+4]))==v[i+5],f'postproc {i//6}')
checks+=len(v)//6
for l in (R/'sim/frame_cases.txt').read_text().splitlines():
    name,image,*params=l.split();mode,shift,threshold,*coeff=map(int,params)
    out=filter_frame(words(image+'_in.mem'),mode,shift,threshold,coeff)
    require(list(out)==words(name+'_out.mem'),name);checks+=4096
for image in ['stored','noise']:
    out=filter_frame(words(image+'_in.mem'),3,3,128,[-1,2,-1,2,5,2,-1,2,-1])
    require(list(out)==words(image+'_custom_out.mem'),image+' custom');checks+=4096
for name in json.loads((R/'sim/cases.json').read_text())['programs']:
    m=Machine(words('cpu_'+name+'.mem'));fault=m.run()
    require([*fault,len(m.trace)]==words('cpu_'+name+'_end.mem'),name+' stop')
    require([x for row in m.trace for x in row]==words('cpu_'+name+'_trace.mem'),name+' trace')
    require([int.from_bytes(m.ram[i:i+4],'little') for i in range(0,len(m.ram),4)]==words('cpu_'+name+'_data.mem'),name+' final RAM')
    checks+=len(m.trace)+len(m.ram)//4
for name in ['fetch','data']:
    m=Machine(words('soc_'+name+'.mem'));m.RAM_SIZE=32768;m.ram=bytearray(32768)
    fault=m.run()
    require([*fault,len(m.trace),0]==words('soc_'+name+'_end.mem'),'SoC '+name+' boundary fault')
    checks+=4
print(f'PASS: golden reproduction ({checks} values/records checked, no RTL output used)')
```

## scripts/xsim_run.tcl

```tcl
# [INTEGRATION CHANGE] New integration build/verification tooling | reproduce this combined project | original: no corresponding integrated script
# Used inside the child XSim process, not the Vivado design project.
run all
quit
```

