// [INTEGRATION CHANGE] New integrated boundary-fault checks | verify actual CPU/ROM/32 KiB fabric fault behavior | original: standalone CPU model used a different data RAM size
`timescale 1ns/1ps
module tb_soc_fault;
    `include "check.vh"
    reg clk=0;always #20 clk=~clk;
    reg rst_n=0;
    wire uart_tx;
    wire [13:0] soc_led;
    reg [8*20-1:0] case_name;
    reg [8*100-1:0] filename;
    reg [31:0] expected[0:3];
    integer status,elapsed=0,retired=0;
    g18_soc #(.IMEM_FILE(""),.DMEM_FILE(""),.IMAGE_FILE("")) dut(
        .clk(clk),.rst_n(rst_n),.uart_rx(1'b1),.uart_tx(uart_tx),.soc_led(soc_led));
    always @(posedge clk)if(rst_n && dut.cpu_retire)retired=retired+1;
    initial begin
        if($test$plusargs("VCD"))begin $dumpfile("tb_soc_fault.vcd");$dumpvars(0,tb_soc_fault);end
        case_name="fetch";status=$value$plusargs("CASE=%s",case_name);
        $sformat(filename,"sim/golden/soc_%0s_end.mem",case_name);$readmemh(filename,expected);
        #1;$sformat(filename,"sim/golden/soc_%0s.mem",case_name);$readmemh(filename,dut.instruction_memory.memory,0,2);
        repeat(4)@(negedge clk);rst_n=1;
        while(!dut.cpu_halted && elapsed<200)begin @(negedge clk);elapsed=elapsed+1;end
        repeat(10)@(negedge clk);
        check("integrated CPU halts on invalid memory",dut.cpu_halted,check_constants[1]);
        check("integrated fault code",dut.cpu_fault_code,expected[0]);
        check("integrated precise fault PC",dut.cpu_fault_pc,expected[1]);
        check("older instructions retire",retired,expected[2]);
        check("fault does not mark firmware ready",soc_led[2],expected[3]);
        finish_checks;
    end
endmodule
