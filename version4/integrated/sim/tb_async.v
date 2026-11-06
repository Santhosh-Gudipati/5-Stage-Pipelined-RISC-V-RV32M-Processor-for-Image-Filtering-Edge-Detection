// Real asynchronous C example on the unmodified RV32IM core and real fabric.
`timescale 1ns/1ps
module tb_async;
    `include "check.vh"
    reg clk=0;always #20 clk=~clk;
    reg rst_n=0;wire tx;wire [13:0] leds;
    reg [31:0] golden[0:65535];
    integer i,work_writes=0,retired_busy=0,outputs=0;
    g18_soc #(.IMEM_FILE("firmware/examples/async/imem.mem"),
        .DMEM_FILE("firmware/examples/async/dmem.mem")) dut(
        .clk(clk),.rst_n(rst_n),.uart_rx(1'b1),.uart_tx(tx),.soc_led(leds));
    always @(posedge clk) if(rst_n) begin
        if(dut.cpu_halted)begin check("async CPU remains running",1,0);finish_checks;end
        if(dut.fabric.acc_busy)begin
            if(dut.cpu_retire)retired_busy=retired_busy+1;
            if(dut.fabric.scratch_req && dut.fabric.slv_we && dut.fabric.slv_addr==32'h40000324)
                work_writes=work_writes+1;
            check("no active input/HW accesses",dut.fabric.img_in_req|dut.fabric.img_hw_req,0);
        end
        if(dut.fabric.out_px_en)begin
            check("async frame order",dut.fabric.out_px_addr,outputs);
            check("async frame golden",dut.fabric.out_px_wdata,golden[outputs]);outputs=outputs+1;
        end
    end
    initial begin
        $readmemh("sim/golden/stored_gauss_out.mem",golden);
        repeat(5)@(negedge clk);rst_n=1;
        wait(leds[2]);@(negedge clk);
        check("async launch success",dut.fabric.scratch.words[8],0);
        check("async collect success",dut.fabric.scratch.words[10],0);
        check("independent work completed while BUSY",work_writes>1,1);
        check("CPU retired during accelerator work",retired_busy>100,1);
        check("exact output count",outputs,65536);
        check("frame cycles",dut.fabric.scratch.words[11],65802);
        check("work checksum",dut.fabric.scratch.words[15],dut.fabric.scratch.words[9]+62);
        check("poll accounting",dut.fabric.scratch.words[14]>1,1);
        check("checking is a subset of path",dut.fabric.scratch.words[13]<dut.fabric.scratch.words[12],1);
        $display("ASYNC work_batches=%0d busy_work_writes=%0d retired_busy=%0d hardware=%0d path=%0d check=%0d polls=%0d",
          dut.fabric.scratch.words[9],work_writes,retired_busy,dut.fabric.scratch.words[11],
          dut.fabric.scratch.words[12],dut.fabric.scratch.words[13],dut.fabric.scratch.words[14]);
        for(i=0;i<65536;i=i+1)
            check("async output BRAM",(dut.fabric.output_image.memory[i/4]>>((i%4)*8))&255,golden[i]);
        finish_checks;
    end
    initial begin #10000000;check("async firmware timeout",0,1);finish_checks;end
endmodule
