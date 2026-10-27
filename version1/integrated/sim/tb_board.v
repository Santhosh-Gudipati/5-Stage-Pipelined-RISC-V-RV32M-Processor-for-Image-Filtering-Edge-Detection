// [INTEGRATION CHANGE] New complete board smoke test | check clock/reset with the real SoC hierarchy | original: fake g18_soc board model
`timescale 1ps/1ps
module tb_board;
    `include "check.vh"
    reg CLK100MHZ=0;always #5000 CLK100MHZ=~CLK100MHZ;
    reg CPU_RESETN=0;
    wire UART_RXD_OUT;
    wire [15:0] LED;
    reg [31:0] c[0:21],clock_golden[0:2];
    time first_edge,second_edge;
    integer lock_wait;
    top dut(.CLK100MHZ(CLK100MHZ),.CPU_RESETN(CPU_RESETN),.UART_TXD_IN(1'b1),
        .UART_RXD_OUT(UART_RXD_OUT),.LED(LED));
    initial begin
        if($test$plusargs("VCD"))begin $dumpfile("tb_board.vcd");$dumpvars(0,tb_board);end
        $readmemh("sim/golden/controls.mem",c);$readmemh("sim/golden/clock.mem",clock_golden);
        repeat(100)@(negedge CLK100MHZ);
        check("reset held by physical reset input",LED[14],c[0]);
        CPU_RESETN=1;lock_wait=0;
        while(LED[14]!==1'b1 && lock_wait<10000)begin
            @(negedge CLK100MHZ);lock_wait=lock_wait+1;
        end
        repeat(10)@(negedge dut.board.clk);
        check("MMCM lock and reset release",LED[14],c[1]);
        @(posedge dut.board.clk);first_edge=$time;
        @(posedge dut.board.clk);second_edge=$time;
        check("25 MHz generated clock period in ps",second_edge-first_edge,clock_golden[1]);
        CPU_RESETN=0;#1;check("asynchronous board reset assertion",LED[14],c[0]);
        repeat(5)@(negedge dut.board.clk);CPU_RESETN=1;
        repeat(10)@(negedge dut.board.clk);check("reset recovery",LED[14],c[1]);
        finish_checks;
    end
    initial begin #100000000;check("board smoke timeout",0,check_constants[1]);finish_checks;end
endmodule
