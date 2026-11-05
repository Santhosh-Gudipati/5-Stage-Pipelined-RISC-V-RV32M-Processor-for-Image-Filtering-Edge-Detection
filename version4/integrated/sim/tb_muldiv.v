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
    integer i, elapsed, expected_cycles;
    localparam integer MUL_CYCLES = 1;
    reg [31:0] held_result;
    cpu_muldiv dut (.clk(clk),.rst_n(rst_n),.start(start),.kill(kill),.op(op),
        .operand_a(operand_a),.operand_b(operand_b),.busy(busy),.done(done),.result(result));
    initial begin
        if ($test$plusargs("VCD")) begin $dumpfile("tb_muldiv.vcd"); $dumpvars(0,tb_muldiv); end
        $readmemh("sim/golden/muldiv.mem",vectors);
        repeat(4) @(negedge clk);
        rst_n = 1;
        for(i=0;i<MULDIV_COUNT;i=i+1) begin
            op=vectors[i*4]; operand_a=vectors[i*4+1];operand_b=vectors[i*4+2];start=1;
            @(negedge clk);start=0;elapsed=1;
            // Live pins may change immediately after acceptance.
            operand_a=32'hdeadbeef;operand_b=32'habcdef01;op=7;
            while(!done && elapsed<50) begin @(negedge clk);elapsed=elapsed+1;end
            $sformat(check_name,"M operation %0d vector %0d",vectors[i*4],i);
            if(!done)begin check(check_name,0,check_constants[1]);finish_checks;end
            check(check_name,result,vectors[i*4+3]);
            if(vectors[i*4]<4) expected_cycles=MUL_CYCLES;
            else if(vectors[i*4+2]==0 ||
                    ((!vectors[i*4][0]) && vectors[i*4+1]==32'h80000000 && vectors[i*4+2]==32'hffffffff))
                expected_cycles=1;
            else expected_cycles=34;
            check("exact operation latency including acceptance edge",elapsed,expected_cycles);
            check("completion is idle",busy,0);
            held_result=result;
            @(negedge clk);
            check("done clears with no request",done,0);
            check("idle result remains stable",result,held_result);
        end
        // Cancel a non-special divide, then ensure no stale completion.
        op=4;operand_a=32'h76543210;operand_b=7;start=1;
        @(negedge clk);start=0;repeat(5)@(negedge clk);kill=1;
        @(negedge clk);kill=0;
        repeat(40)begin @(negedge clk);check("killed divide has no done",done,check_constants[0]);end
        check("kill returns idle",busy,check_constants[0]);
        // Kill wins even when a new single-cycle multiply would complete.
        op=0;operand_a=7;operand_b=9;start=1;kill=1;
        @(negedge clk);start=0;kill=0;
        check("kill overrides multiply acceptance",done,0);
        check("killed multiply idle",busy,0);
        // Consecutive accepted multiplications, no idle gap.
        for(i=0;i<4;i=i+1)begin
            op=i;operand_a=32'hffffffff;operand_b=2;start=1;
            @(negedge clk);
            check("back-to-back multiply done",done,1);
            case(i)
                0:check("MUL low",result,32'hfffffffe);
                1,2:check("signed high",result,32'hffffffff);
                3:check("unsigned high",result,1);
            endcase
        end
        start=0;@(negedge clk);check("no repeated multiply completion",done,0);
        // A request while division is busy must not overwrite the divide.
        op=5;operand_a=100;operand_b=7;start=1;
        @(negedge clk);start=0;
        repeat(4)@(negedge clk);
        op=0;operand_a=3;operand_b=3;start=1;
        @(negedge clk);start=0;
        while(!done)@(negedge clk);
        check("busy start ignored",result,14);
        @(negedge clk);
        // Reset aborts an in-flight divide and permits a new multiply.
        op=4;operand_a=100;operand_b=3;start=1;
        @(negedge clk);start=0;repeat(5)@(negedge clk);rst_n=0;
        @(negedge clk);check("reset busy",busy,0);check("reset done",done,0);check("reset result",result,0);
        rst_n=1;op=0;operand_a=9;operand_b=11;start=1;
        @(negedge clk);start=0;check("multiply after reset",result,99);check("done after reset",done,1);
        repeat(40)begin @(negedge clk);check("no stale divide after reset",done,0);end
        $display("MEASURE: MUL-family cycles=%0d; normal DIV/REM cycles=34; special DIV/REM cycles=1",MUL_CYCLES);
        finish_checks;
    end
    initial begin #20000000;check("M regression timeout",0,check_constants[1]);finish_checks;end
endmodule
