// Exhaustive legacy 64x64 and production 256x256 neighborhood checks.
`timescale 1ns/1ps
module tb_neighbors;
    `include "check.vh"
    reg [5:0] row64=0,col64=0;
    reg [7:0] row=0,col=0;
    reg [3:0] tap=0;
    wire border64,is_border;
    wire [11:0] addr64;
    wire [15:0] addr;
    reg [31:0] vectors[0:4096*9*5-1];
    integer i,r,c,t,rr,cc,expected;
    neighbor_addr legacy(.row(row64),.col(col64),.tap(tap),.is_border(border64),.addr(addr64));
    neighbor_addr #(.COORD_BITS(8)) dut(.row(row),.col(col),.tap(tap),.is_border(is_border),.addr(addr));
    initial begin
        $readmemh("sim/golden/neighbors.mem",vectors);
        for(i=0;i<4096*9;i=i+1)begin
            row64=vectors[i*5];col64=vectors[i*5+1];tap=vectors[i*5+2];#1;
            check("64x64 legacy neighbor",addr64,vectors[i*5+3]);
            check("64x64 legacy border",border64,vectors[i*5+4]);
        end
        // Independent integer row-major arithmetic, not RTL bit concatenation.
        // Border tap wrap is unused: the controller copies the centre pixel.
        for(r=0;r<256;r=r+1)begin
            for(c=0;c<256;c=c+1)begin
                for(t=0;t<9;t=t+1)begin
                    row=r;col=c;tap=t;#1;
                    rr=(r+t/3-1+256)%256;
                    cc=(c+t%3-1+256)%256;
                    expected=rr*256+cc;
                    check("256x256 neighbor address",addr,expected);
                    check("256x256 border",is_border,r==0 || r==255 || c==0 || c==255);
                end
            end
        end
        finish_checks;
    end
endmodule
