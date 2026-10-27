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
