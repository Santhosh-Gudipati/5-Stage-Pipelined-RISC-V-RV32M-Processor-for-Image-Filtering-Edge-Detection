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
