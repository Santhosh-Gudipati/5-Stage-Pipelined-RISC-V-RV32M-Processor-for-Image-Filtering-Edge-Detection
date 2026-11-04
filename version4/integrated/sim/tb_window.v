// Gapped input / reset tests for the two synchronous row buffers, at W=8.
// No backpressure interface exists: the dedicated consumer is always ready.
`timescale 1ns/1ps
module tb_window;
    `include "check.vh"
    reg clk=0;always #20 clk=~clk;
    reg rst_n=0,start=0,valid=0;
    reg [7:0] pixel=0;
    wire wvalid,border;wire [71:0] pixels;wire [7:0] centre;wire [5:0] addr;
    integer t,pass,received=0,monitor=0,k,r,c,at;
    function [7:0] source;
        input integer index;
        begin source=(index*37+pass*53)&255;end
    endfunction
    stream_window #(.COORD_BITS(3)) dut(.clk(clk),.rst_n(rst_n),.frame_start(start),
        .pixel_valid(valid),.pixel_data(pixel),.window_valid(wvalid),.window_pixels(pixels),
        .window_border(border),.window_center(centre),.window_addr(addr));
    always @(posedge clk)if(rst_n && monitor && wvalid)begin
        check("gapped frame order",addr,received);
        check("gapped centre",centre,source(received));
        r=received/8;c=received%8;
        check("all borders marked",border,r==0 || r==7 || c==0 || c==7);
        if(r>0 && r<7 && c>0 && c<7)for(k=0;k<9;k=k+1)begin
            at=(r+k/3-1)*8+c+k%3-1;
            check("interior window never wraps rows",pixels[k*8+:8],source(at));
        end
        received=received+1;
    end
    initial begin
        repeat(3)@(negedge clk);rst_n=1;
        for(pass=0;pass<5;pass=pass+1)begin
            @(negedge clk);start=1;@(negedge clk);start=0;received=0;monitor=1;
            for(t=0;t<73;t=t+1)begin
                valid=1;pixel=t<64?source(t):0;@(negedge clk);valid=0;
                if(pass!=0)repeat((t+pass)%4)@(negedge clk);
            end
            repeat(5)@(negedge clk);check("gaps do not lose/duplicate output",received,64);monitor=0;
        end
        // Leave stale partial rows, reset, then restart without clearing RAM.
        start=1;@(negedge clk);start=0;
        valid=1;repeat(19)@(negedge clk);rst_n=0;valid=0;
        repeat(3)@(negedge clk);rst_n=1;
        repeat(3)begin @(negedge clk);check("reset removes pending valid",wvalid,0);end
        pass=5;start=1;@(negedge clk);start=0;received=0;monitor=1;
        for(t=0;t<73;t=t+1)begin valid=1;pixel=t<64?source(t):0;@(negedge clk);end
        valid=0;repeat(5)@(negedge clk);check("restart after partial RAM reset",received,64);
        finish_checks;
    end
    initial begin #200000;check("window timeout",0,1);finish_checks;end
endmodule
