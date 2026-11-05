// Independent retained window/postprocessing goldens, pipelined at II=1.
`timescale 1ns/1ps
module tb_filter;
    `include "check.vh"
    `include "vector_counts.vh"
    reg clk=0; always #20 clk=~clk;
    reg rst_n=0, frame_start=0, window_valid=0, window_border=0;
    reg [1:0] cfg_mode=0;
    reg [4:0] cfg_shift=0;
    reg [15:0] cfg_threshold=0,window_addr=0;
    reg [71:0] cfg_coeff=0,window_pixels=0;
    reg [7:0] window_center=0;
    wire res_valid; wire [7:0] res_pixel; wire [15:0] res_addr;
    wire signed [31:0] res_sum_x,res_sum_y;
    reg signed [31:0] sum_x=0,sum_y=0; wire [7:0] post_pixel;
    reg [31:0] vectors [0:DATAPATH_COUNT*DATAPATH_FIELDS-1];
    reg [31:0] post [0:POSTPROC_COUNT*POSTPROC_FIELDS-1];
    integer i,k,pass,received=0,clock_count=0,monitor=0;
    integer accepted_at[0:DATAPATH_COUNT-1];
    filter_datapath dut(.clk(clk),.rst_n(rst_n),.frame_start(frame_start),
        .cfg_mode(cfg_mode),.cfg_shift(cfg_shift),.cfg_threshold(cfg_threshold),.cfg_coeff(cfg_coeff),
        .window_valid(window_valid),.window_pixels(window_pixels),.window_border(window_border),
        .window_center(window_center),.window_addr(window_addr),.res_valid(res_valid),
        .res_pixel(res_pixel),.res_addr(res_addr),.res_sum_x(res_sum_x),.res_sum_y(res_sum_y));
    filter_postproc unit_post(.cfg_mode(cfg_mode),.cfg_shift(cfg_shift),.cfg_threshold(cfg_threshold),
        .sum_x(sum_x),.sum_y(sum_y),.pixel_out(post_pixel));
    always @(posedge clk) begin
        clock_count=clock_count+1;
        if(rst_n && monitor) begin
            if(window_valid) accepted_at[window_addr]=clock_count;
            if(res_valid) begin
                check("pipeline output order",res_addr,received);
                check("six register latency to consumer",clock_count-accepted_at[res_addr],6);
                check("independent pixel golden",res_pixel,pass==1?vectors[res_addr*25+16]:vectors[res_addr*25+21]);
                check("signed sum X",res_sum_x,vectors[res_addr*25+22]);
                check("signed sum Y",res_sum_y,vectors[res_addr*25+23]);
                received=received+1;
            end
        end
    end
    initial begin
        $readmemh("sim/golden/datapath.mem",vectors);$readmemh("sim/golden/postproc.mem",post);
        repeat(4)@(negedge clk);rst_n=1;
        for(i=0;i<POSTPROC_COUNT;i=i+1) begin
            cfg_mode=post[i*6];cfg_shift=post[i*6+1];cfg_threshold=post[i*6+2];
            sum_x=post[i*6+3];sum_y=post[i*6+4];#1;
            check("postprocessing golden",post_pixel,post[i*6+5]);
        end
        // Fill, then reset before the first output; all valid tokens must vanish.
        @(negedge clk);window_valid=1;repeat(3)@(negedge clk);
        rst_n=0;window_valid=0;repeat(2)@(negedge clk);rst_n=1;
        repeat(8) begin @(negedge clk);check("reset flush",res_valid,0);end
        for(pass=0;pass<2;pass=pass+1) begin
            received=0;monitor=1;
            for(i=0;i<DATAPATH_COUNT;i=i+1) begin
                @(negedge clk);window_valid=1;window_addr=i;window_border=(pass==1);
                cfg_mode=vectors[i*25];cfg_shift=vectors[i*25+1];cfg_threshold=vectors[i*25+2];
                for(k=0;k<9;k=k+1) begin
                    cfg_coeff[k*8+:8]=vectors[i*25+3+k];window_pixels[k*8+:8]=vectors[i*25+12+k];
                end
                window_center=vectors[i*25+16];
                if(pass==1 && i%7==0) begin @(negedge clk);window_valid=0;repeat(i%3+1)@(negedge clk);end
            end
            @(negedge clk);window_valid=0;repeat(8)@(negedge clk);
            check("all pipeline tokens, no extras",received,DATAPATH_COUNT);monitor=0;
        end
        finish_checks;
    end
    initial begin #20000000;check("filter timeout",0,1);finish_checks;end
endmodule
