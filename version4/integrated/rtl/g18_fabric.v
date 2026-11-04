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
    wire [15:0] in_px_addr, out_px_addr;
    wire [7:0] in_px_rdata, out_px_wdata;
    wire frame_start, pixel_valid, window_valid, window_border, res_valid;
    wire [7:0] pixel_data, window_center, res_pixel;
    wire [71:0] window_pixels;
    wire [15:0] window_addr, res_addr;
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
    image_buffer #(.ADDR_BITS(16), .INIT_FILE(IMAGE_FILE)) input_image (
        .clk(clk), .lock(acc_busy), .s_req(img_in_req), .s_we(slv_we),
        .s_addr(slv_addr[15:0]), .s_be(slv_be), .s_wdata(slv_wdata),
        .s_ready(img_in_ready), .s_rdata(img_in_rdata), .px_en(in_px_en),
        .px_we(1'b0), .px_addr(in_px_addr), .px_wdata(8'd0), .px_rdata(in_px_rdata)
    );
    image_buffer #(.ADDR_BITS(16)) output_image (
        .clk(clk), .lock(acc_busy), .s_req(img_hw_req), .s_we(slv_we),
        .s_addr(slv_addr[15:0]), .s_be(slv_be), .s_wdata(slv_wdata),
        .s_ready(img_hw_ready), .s_rdata(img_hw_rdata), .px_en(out_px_en),
        .px_we(out_px_we), .px_addr(out_px_addr), .px_wdata(out_px_wdata), .px_rdata()
    );
    word_ram #(.WORDS(16384)) software_image (
        .clk(clk), .s_req(img_sw_req), .s_we(slv_we), .s_addr(slv_addr[15:0]),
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
    frame_controller #(.COORD_BITS(8)) controller (
        .clk(clk), .rst_n(rst_n), .acc_start(acc_start), .acc_busy(acc_busy), .acc_done(acc_done),
        .in_px_en(in_px_en), .in_px_addr(in_px_addr), .in_px_rdata(in_px_rdata),
        .out_px_en(out_px_en), .out_px_we(out_px_we), .out_px_addr(out_px_addr),
        .out_px_wdata(out_px_wdata), .frame_start(frame_start),
        .pixel_valid(pixel_valid), .pixel_data(pixel_data), .res_valid(res_valid),
        .res_addr(res_addr), .res_pixel(res_pixel)
    );
    stream_window #(.COORD_BITS(8)) windows (
        .clk(clk), .rst_n(rst_n), .frame_start(frame_start),
        .pixel_valid(pixel_valid), .pixel_data(pixel_data),
        .window_valid(window_valid), .window_pixels(window_pixels),
        .window_border(window_border), .window_center(window_center), .window_addr(window_addr)
    );
    filter_datapath #(.ADDR_BITS(16)) datapath (
        .clk(clk), .rst_n(rst_n), .frame_start(frame_start),
        .cfg_mode(cfg_mode), .cfg_shift(cfg_shift),
        .cfg_threshold(cfg_threshold), .cfg_coeff(cfg_coeff),
        .window_valid(window_valid), .window_pixels(window_pixels),
        .window_border(window_border), .window_center(window_center), .window_addr(window_addr),
        .res_valid(res_valid), .res_pixel(res_pixel), .res_addr(res_addr),
        .res_sum_x(res_sum_x), .res_sum_y(res_sum_y)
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
