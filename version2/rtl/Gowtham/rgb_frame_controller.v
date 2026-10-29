// RGB extension: one external START, three channel passes through the original
// controller/MAC. Gray mode preserves the original 46,632 busy-cycle interval.
// RGB Sobel first constructs a synchronous 4 KiB luminance RAM on the FPGA.
`timescale 1ns/1ps
module rgb_frame_controller (
    input wire clk, rst_n,
    input wire acc_start, cfg_rgb,
    input wire [1:0] cfg_mode,
    output wire acc_busy, acc_done,
    output wire in_px_en,
    output wire [13:0] in_px_addr,
    input wire [7:0] in_px_rdata,
    output wire out_px_en, out_px_we,
    output wire [13:0] out_px_addr,
    output wire [7:0] out_px_wdata,
    output wire tap_valid,
    output wire [3:0] tap_index,
    output wire [7:0] tap_pixel,
    output wire tap_last,
    input wire res_valid,
    input wire [7:0] res_pixel
);
    localparam [2:0] IDLE=0, LAUNCH=1, RUN=2, PRE_R=3,
                     PRE_G=4, PRE_B=5, PRE_STORE=6;
    reg [2:0] state;
    reg rgb_run, sobel_run;
    reg [1:0] channel;
    reg [11:0] prep_index;
    reg [7:0] red, green;
    (* ram_style = "block" *) reg [7:0] luminance_memory [0:4095];
    reg [7:0] luminance_data;

    wire core_busy, core_done, core_in_en, core_out_en, core_out_we;
    wire [11:0] core_in_addr, core_out_addr;
    wire [7:0] core_out_data;
    wire border = (core_out_addr[11:6]==0) || (core_out_addr[11:6]==63) ||
                  (core_out_addr[5:0]==0) || (core_out_addr[5:0]==63);
    wire use_luminance = rgb_run && sobel_run && !border;
    wire preparing = (state==PRE_R) || (state==PRE_G) ||
                     (state==PRE_B) || (state==PRE_STORE);
    // At PRE_STORE the registered memory response is the blue sample.
    // Max is 77*255+150*255+29*255+128 = 65,408, within 16 bits.
    wire [15:0] luminance_sum = {8'd0,red}*16'd77 +
                               {8'd0,green}*16'd150 +
                               {8'd0,in_px_rdata}*16'd29 + 16'd128;
    wire core_start = ((state==IDLE) && acc_start && !cfg_rgb) ||
                      (state==LAUNCH);
    assign acc_busy = rgb_run ? (state!=IDLE) : core_busy;
    assign acc_done = (state==RUN) && core_done && (!rgb_run || channel==2);
    assign in_px_en = preparing ? (state!=PRE_STORE) :
                      ((state==RUN) && core_in_en && !use_luminance);
    assign in_px_addr = (state==PRE_R) ? {2'd0,prep_index} :
                        (state==PRE_G) ? {2'd1,prep_index} :
                        (state==PRE_B) ? {2'd2,prep_index} :
                        {channel,core_in_addr};
    assign out_px_en = (state==RUN) && core_out_en;
    assign out_px_we = (state==RUN) && core_out_we;
    assign out_px_addr = {channel,core_out_addr};
    assign out_px_wdata = core_out_data;

    // RAM contents are not reset. Every RGB Sobel START overwrites all entries
    // before enabling the first core read, including after an aborted frame.
    always @(posedge clk) begin
        if (state==PRE_STORE)
            luminance_memory[prep_index] <= luminance_sum[15:8];
        if ((state==RUN) && core_in_en && use_luminance)
            luminance_data <= luminance_memory[core_in_addr];
    end

    frame_controller core (
        .clk(clk), .rst_n(rst_n), .acc_start(core_start),
        .acc_busy(core_busy), .acc_done(core_done),
        .in_px_en(core_in_en), .in_px_addr(core_in_addr),
        .in_px_rdata(use_luminance ? luminance_data : in_px_rdata),
        .out_px_en(core_out_en), .out_px_we(core_out_we),
        .out_px_addr(core_out_addr), .out_px_wdata(core_out_data),
        .tap_valid(tap_valid), .tap_index(tap_index), .tap_pixel(tap_pixel),
        .tap_last(tap_last), .res_valid(res_valid), .res_pixel(res_pixel)
    );
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state<=IDLE; rgb_run<=0; sobel_run<=0; channel<=0;
            prep_index<=0; red<=0; green<=0;
        end else begin
            case(state)
                IDLE: if(acc_start) begin
                    rgb_run<=cfg_rgb; sobel_run<=(cfg_mode==2);
                    channel<=0; prep_index<=0;
                    if (!cfg_rgb) state<=RUN;
                    else if (cfg_mode==2) state<=PRE_R;
                    else state<=LAUNCH;
                end
                PRE_R: state<=PRE_G;
                PRE_G: begin red<=in_px_rdata; state<=PRE_B; end
                PRE_B: begin green<=in_px_rdata; state<=PRE_STORE; end
                PRE_STORE: begin
                    if(prep_index==4095) state<=LAUNCH;
                    else begin prep_index<=prep_index+12'd1; state<=PRE_R; end
                end
                LAUNCH: state<=RUN;
                RUN: if(core_done) begin
                    if(!rgb_run || channel==2) state<=IDLE;
                    else begin channel<=channel+2'd1; state<=LAUNCH; end
                end
                default: state<=IDLE;
            endcase
        end
    end
endmodule
