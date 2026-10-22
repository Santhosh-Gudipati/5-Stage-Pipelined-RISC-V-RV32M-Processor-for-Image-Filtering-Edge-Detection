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
