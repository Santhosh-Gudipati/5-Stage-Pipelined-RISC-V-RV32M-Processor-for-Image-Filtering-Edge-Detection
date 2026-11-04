// Full production-size frames. Reference is direct integer 3x3 convolution,
// independently indexed from the source image (never from DUT windows/sums).
`timescale 1ns/1ps
module tb_stream;
    `include "check.vh"
    localparam W=256,N=65536;
    reg clk=0;always #20 clk=~clk;
    reg rst_n=0,start=0;
    wire busy,done,in_en,out_en,out_we,frame_start,pixel_valid,window_valid,border,res_valid;
    wire [15:0] in_addr,out_addr,window_addr,res_addr;
    wire [7:0] out_data,pixel_data,centre,res_pixel;
    wire [71:0] window_pixels;
    reg [7:0] in_data=0;
    reg [7:0] source[0:N-1],expected[0:N-1];
    reg [1:0] mode=0;reg [4:0] shift=0;reg [15:0] threshold=128;
    reg [71:0] coeff=0;
    integer i,r,c,k,dr,dc,ix,sx,sy,value,cc,pattern,variant;
    integer writes=0,reads=0,cycles=0,first_write=0,last_write=0,active=0,frames=0;
    reg [31:0] rng=32'h18256256;
    frame_controller #(.COORD_BITS(8)) ctl(.clk(clk),.rst_n(rst_n),.acc_start(start),.acc_busy(busy),.acc_done(done),
        .in_px_en(in_en),.in_px_addr(in_addr),.in_px_rdata(in_data),.out_px_en(out_en),.out_px_we(out_we),
        .out_px_addr(out_addr),.out_px_wdata(out_data),.frame_start(frame_start),.pixel_valid(pixel_valid),
        .pixel_data(pixel_data),.res_valid(res_valid),.res_addr(res_addr),.res_pixel(res_pixel));
    stream_window win(.clk(clk),.rst_n(rst_n),.frame_start(frame_start),.pixel_valid(pixel_valid),.pixel_data(pixel_data),
        .window_valid(window_valid),.window_pixels(window_pixels),.window_border(border),.window_center(centre),.window_addr(window_addr));
    filter_datapath dp(.clk(clk),.rst_n(rst_n),.frame_start(frame_start),.cfg_mode(mode),.cfg_shift(shift),
        .cfg_threshold(threshold),.cfg_coeff(coeff),.window_valid(window_valid),.window_pixels(window_pixels),
        .window_border(border),.window_center(centre),.window_addr(window_addr),.res_valid(res_valid),
        .res_addr(res_addr),.res_pixel(res_pixel),.res_sum_x(),.res_sum_y());
    always @(posedge clk) begin
        if(in_en) in_data<=source[in_addr]; // actual synchronous BRAM timing
        if(rst_n && active) begin
            if(busy) cycles=cycles+1;
            if(in_en) begin check("each input read once in order",in_addr,reads);reads=reads+1;end
            if(out_en) begin
                if(writes>=N)begin check("extra write",1,0);finish_checks;end
                check("write enable",out_we,1);check("full-frame output address",out_addr,writes);
                $sformat(check_name,"pattern %0d variant %0d pixel %0d",pattern,variant,writes);
                check(check_name,out_data,expected[writes]);
                if(writes==0) first_write=cycles;
                else check("one write every steady clock incl row boundaries",cycles-last_write,1);
                check("DONE only final write",done,writes==N-1);
                last_write=cycles;writes=writes+1;
            end else check("no early DONE",done,0);
        end
    end
    task reference;
        begin
            for(r=0;r<W;r=r+1)for(c=0;c<W;c=c+1)begin
                ix=r*W+c;
                if(r==0 || c==0 || r==W-1 || c==W-1) expected[ix]=source[ix];
                else begin
                    sx=0;sy=0;
                    for(dr=-1;dr<=1;dr=dr+1)for(dc=-1;dc<=1;dc=dc+1)begin
                        k=(dr+1)*3+dc+1;value=source[(r+dr)*W+c+dc];cc=0;
                        case(mode)
                            0:cc=(dr==0?2:1)*(dc==0?2:1);
                            1:cc=(dr==0 && dc==0)?5:((dr==0 || dc==0)?-1:0);
                            2:begin cc=dc*(dr==0?2:1);sy=sy+value*dr*(dc==0?2:1);end
                            3:begin cc=coeff[k*8+:8];if(cc>=128)cc=cc-256;end
                        endcase
                        sx=sx+value*cc;
                    end
                    if(mode==2)begin
                        if(sx<0)sx=-sx;if(sy<0)sy=-sy;
                        expected[ix]=(sx+sy>=threshold)?255:0;
                    end else begin
                        value=sx >>> (mode==0?4:shift);
                        expected[ix]=(value<0)?0:((value>255)?255:value);
                    end
                end
            end
        end
    endtask
    task run_frame;
        begin
            reference;
            writes=0;reads=0;cycles=0;active=1;
            @(negedge clk);start=1;@(negedge clk);start=0;
            wait(!busy);@(negedge clk);active=0;
            check("65536 outputs",writes,N);check("65536 input reads",reads,N);
            check("initial fill/read/pipeline to first write",first_write,W+11);
            check("complete BUSY frame duration",cycles,N+W+10);
            repeat(12) begin @(negedge clk);check("no trailing output or DONE",out_en|done,0);end
            frames=frames+1;
            $display("STREAM pattern=%0d variant=%0d cycles=%0d first_write=%0d outputs=%0d",pattern,variant,cycles,first_write,writes);
        end
    endtask
    initial begin
        repeat(4)@(negedge clk);rst_n=1;
        for(pattern=0;pattern<7;pattern=pattern+1) begin
            for(i=0;i<N;i=i+1)begin
                rng=rng^(rng<<13);rng=rng^(rng>>17);rng=rng^(rng<<5);
                case(pattern)
                    0:source[i]=255;
                    1:source[i]=((i/W)+(i%W))&255;
                    2:source[i]=(((i/W)^(i%W))&1)?255:0;
                    3:source[i]=(i==W*127+127 || i==0 || i==N-1)?255:0;
                    4:source[i]=((i%W)>=128)?255:0;
                    5:source[i]=rng[7:0];
                    6:source[i]=0;
                endcase
            end
            for(variant=0;variant<10;variant=variant+1) begin
                mode=variant<4?variant:variant<7?2:3;
                shift=0;threshold=128;
                for(k=0;k<9;k=k+1)coeff[k*8+:8]=(k%2==0)?-128:127;
                case(variant)
                    4:threshold=0;
                    5:threshold=2040;
                    6:threshold=65535;
                    7:begin for(k=0;k<9;k=k+1)coeff[k*8+:8]=127;end
                    8:begin for(k=0;k<9;k=k+1)coeff[k*8+:8]=-128;shift=1;end
                    9:shift=31;
                endcase
                run_frame;
            end
        end
        // Reset while results are flowing; then process a complete fresh frame.
        @(negedge clk);start=1;@(negedge clk);start=0;
        wait(out_en);repeat(17)@(negedge clk);rst_n=0;
        repeat(3)@(negedge clk);rst_n=1;
        repeat(12)begin @(negedge clk);check("reset flushes frame and pipeline",busy|out_en|done,0);end
        mode=0;run_frame;
        check("all full frames",frames,71);
        finish_checks;
    end
    initial begin #300000000;check("stream global timeout",0,1);finish_checks;end
endmodule
